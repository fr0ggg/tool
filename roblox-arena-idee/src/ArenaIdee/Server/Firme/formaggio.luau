-- FORMAGGIO (stella D): i topi normali arrivano, e con loro una forma di formaggio coi buchi.
-- La forma scivola verso il nemico crescendo (cerchio giallo: l'avviso) e gli si posa addosso: chi
-- c'e' sotto resta incastrato in un buco con la testa fuori ("AIUTO!"). Poi la forma si alza sul
-- bordo e rotola via portandoselo dietro, finche' si schianta e si spacca: "SPLAT!". I topi la inseguono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHEESE = Color3.fromRGB(250, 205, 70)
	local HOLE = Color3.fromRGB(200, 150, 40)

	local function wheel(rec, u, spot)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CHEESE)
		local e = S.enemy(u, 70)
		local P = e and S.ground(G.pos(e)) or S.ground(spot + S.dir(u) * 12)
		local start = S.ground(spot)
		local dir = G.flatDir(start, P)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.6)
		local TH = 2.4
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(TH, 2, 2), color = c, mat = "SmoothPlastic", life = 5 })
		local holes = {}
		local offs = { Vector3.new(0, 0.4, 0.3), Vector3.new(0, -0.5, 0.4), Vector3.new(0, 0.1, -0.55), Vector3.new(0, -0.3, -0.1) }
		for i = 1, #offs do
			holes[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = HOLE, life = 5 })
		end
		-- pos = centro a terra, tilt = pi/2 sdraiata .. 0 in piedi, roll = giro sull'asse
		local state = { pos = start, r = 1, tilt = math.pi / 2, roll = 0 }
		local frame = CFrame.fromMatrix(Vector3.new(), side, UP)
		local function place()
			if not disc.Parent then
				return
			end
			local up = 0.5 * TH + (state.r - 0.5 * TH) * (1 - state.tilt / (math.pi / 2))
			local cf = CFrame.new(state.pos + UP * up) * frame * CFrame.Angles(0, 0, state.tilt) * CFrame.Angles(state.roll, 0, 0)
			disc.Size = Vector3.new(TH, state.r * 2, state.r * 2)
			disc.CFrame = cf
			for i = 1, #holes do
				local o = offs[i]
				local s = state.r * 0.45
				holes[i].Size = Vector3.new(s, s, s)
				holes[i].CFrame = cf * CFrame.new(TH * 0.42, o.Y * state.r * 1.4, o.Z * state.r * 1.4)
			end
		end
		S.warn(P, R, 0.9, c)
		S.say(P + UP * 5, "CHE PROFUMO...", c, 0.9)
		S.anim(0.9, function(a)
			state.pos = start:Lerp(P, S.ease.out(a))
			state.r = 1 + (R - 1) * a
			place()
		end, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.fx("thud", { pos = P, r = R })
			local _, list = S.hit(u, P, R, 5 * k, { knock = 0, fx = item.fx, bag = rec })
			local stuck = {}
			for i = 1, #list do
				local v = list[i].u
				stuck[#stuck + 1] = v
				S.status(v, "glue", 1.4, 1, u)
				S.say(v.model, "AIUTO!", Color3.new(1, 1, 1), 1)
			end
			-- si alza sul bordo e rotola via
			local roll0 = P
			local roll1 = S.ground(P + dir * 20)
			S.warn(roll1, R, 1.7, HOLE)
			S.anim(0.5, function(a)
				state.tilt = (math.pi / 2) * (1 - S.ease.out(a))
				place()
			end, function()
				for i = 1, #stuck do
					S.ride(stuck[i], disc, 1.2)
				end
				S.anim(1.2, function(a)
					state.pos = S.ground(roll0:Lerp(roll1, a))
					state.roll = -a * 20 / R
					place()
				end, function()
					for i = 1, #stuck do
						S.unride(stuck[i])
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("blast", { pos = roll1, r = R, c = c })
					S.show("props", roll1 + UP * 2, { c = c, n = 12, mode = "wedge", size = 1 })
					S.show("label", roll1 + UP * 5, { tx = "SPLAT!", c = c })
					S.hit(u, roll1, R, 7 * k, { knock = 50, fx = item.fx, bag = rec })
					S.fade(disc, 0.3)
					for i = 1, #holes do
						S.fade(holes[i], 0.3)
					end
					for i = 1, #rec.units do
						local m = rec.units[i]
						if m.alive then
							m.goal = roll1
						end
					end
				end)
			end)
		end)
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local spot = rec.pos or S.front(u, 6)
			G.after(0.3, function()
				if S.alive(rec) and u.alive then
					wheel(rec, u, spot)
				end
			end, "formaggio")
		end,
	}
end
