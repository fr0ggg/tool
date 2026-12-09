-- GLADIATORE (stella C): entra in arena alzando il tridente ("IN ARENA!") tra scintille dorate.
-- In battaglia fa roteare la rete sopra la testa ("OCCHIO ALLA RETE!"): a terra si accende il cerchio
-- dove cadra'. La rete vola aprendosi e si stende sul nemico: chi e' sotto resta impigliato
-- (rallentato, "PRESO!"). Poi il gladiatore prende la rincorsa, salta e cala il tridente proprio li'
-- (secondo cerchio, 0,7 s): tre punte nel terreno, "AFFONDO!", e il pubblico invisibile fa "OOOOH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(200, 175, 120)
	local BRONZE = Color3.fromRGB(205, 140, 70)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function hand(me)
		local h = math.clamp(me.height or 5, 3, 10)
		return me.pos + UP * h * 0.55 + me.facing * 1.2
	end

	local function netAndTrident(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BRONZE)
		local h = math.clamp(me.height or 5, 3, 10)
		local NR = 4.5 * math.clamp(item.size or 1, 0.8, 1.6)
		S.hold(me, 3.2)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local land = S.ground(G.pos(t))

		-- la rete: quattro bordi + due corde in croce (6 parti)
		local bars = {}
		for i = 1, 6 do
			local long = i <= 4 and 1 or 1.41
			bars[i] = S.part({ size = Vector3.new(0.18, 0.18, long), color = ROPE, mat = "Fabric", life = 3.3 })
		end
		local net = { pos = hand(me) + UP * 2, size = 1, spin = 0, flat = 0 }
		local function placeNet()
			local s = net.size * 2
			local cf = CFrame.new(net.pos) * CFrame.Angles(0, net.spin, 0)
			local edges = {
				CFrame.new(0, 0, -s / 2) * CFrame.Angles(0, math.rad(90), 0),
				CFrame.new(0, 0, s / 2) * CFrame.Angles(0, math.rad(90), 0),
				CFrame.new(-s / 2, 0, 0),
				CFrame.new(s / 2, 0, 0),
				CFrame.Angles(0, math.rad(45), 0),
				CFrame.Angles(0, math.rad(-45), 0),
			}
			for i = 1, 6 do
				if bars[i].Parent then
					local long = i <= 4 and s or s * 1.41
					bars[i].Size = Vector3.new(0.18, 0.18, long)
					local sag = (i <= 4) and 0 or (-0.4 * (1 - net.flat))
					bars[i].CFrame = cf * CFrame.new(0, sag, 0) * edges[i]
				end
			end
		end
		S.pose(model, "ArmL", CFrame.Angles(math.rad(165), 0, 0), 0.25)
		S.say(model, "OCCHIO ALLA RETE!", GOLD, 1)
		-- il bersaglio si aggancia a meta' rotazione (0,35 s): da li' il cerchio resta fermo 0,7 s
		G.after(0.35, function()
			if t.alive and me.alive and S.alive(rec) then
				land = S.ground(G.pos(t))
				me.facing = G.flatDir(me.pos, land)
				S.warn(land, NR, 0.7, c)
			end
		end, "gladiatore mira")
		-- 1) la rete gira sopra la testa
		S.anim(0.7, function(a, dt)
			if me.alive then
				net.spin = net.spin + dt * 14
				net.pos = me.pos + UP * (h + 1.2)
				placeNet()
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				for i = 1, 6 do
					S.remove(bars[i])
				end
				return
			end
			-- 2) lancio: vola aprendosi
			S.pose(model, "ArmL", CFrame.Angles(math.rad(70), 0, 0), 0.12)
			local from = net.pos
			S.anim(0.35, function(a, dt)
				net.spin = net.spin + dt * 6
				net.size = 1 + (NR * 0.9 - 1) * a
				net.pos = from:Lerp(land + UP * 0.4, a) + UP * (3 * 4 * a * (1 - a))
				placeNet()
			end, function()
				net.flat = 1
				placeNet()
				if not S.alive(rec) then
					return
				end
				S.fx("poof", { pos = land, r = NR, c = ROPE })
				local n, list = S.hit(me, land, NR, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				if n > 0 then
					S.show("label", land + UP * 3, { tx = "PRESO!", c = GOLD })
					for i = 1, math.min(#list, 3) do
						S.show("tint", list[i].u, { c = ROPE, dur = 1.5 })
					end
				end
			end)
		end)

		-- 3) salto e affondo col tridente
		local fork = {
			S.part({ size = Vector3.new(0.25, 0.25, 4), color = Color3.fromRGB(110, 75, 45), mat = "Wood", life = 3.3 }),
			S.part({ size = Vector3.new(0.18, 0.18, 1), color = BRONZE, mat = "Metal", life = 3.3 }),
			S.part({ size = Vector3.new(0.18, 0.18, 1.3), color = BRONZE, mat = "Metal", life = 3.3 }),
			S.part({ size = Vector3.new(0.18, 0.18, 1), color = BRONZE, mat = "Metal", life = 3.3 }),
		}
		local tri = { down = 0 }
		S.loop(function()
			if not (fork[1].Parent and me.alive) then
				for i = 1, #fork do
					S.remove(fork[i])
				end
				return false
			end
			local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
			local p = me.pos + UP * h * 0.5 + side * 1.2
			local base = S.face(p, me.facing) * CFrame.Angles(math.rad(25 - 75 * tri.down), 0, 0)
			fork[1].CFrame = base * CFrame.new(0, 0, -1)
			fork[2].CFrame = base * CFrame.new(-0.4, 0, -3.3)
			fork[3].CFrame = base * CFrame.new(0, 0, -3.4)
			fork[4].CFrame = base * CFrame.new(0.4, 0, -3.3)
			return true
		end, 3.3)

		S.seq({
			{ 1.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "HA!", GOLD, 0.7)
				-- chi e' nella rete cammina piano: il tridente cala dove si trova adesso
				if t.alive and (G.pos(t) - land).Magnitude < 12 then
					land = S.ground(G.pos(t))
				end
				me.facing = G.flatDir(me.pos, land)
				S.warn(land, 3.5, 0.75, c)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.3)
				-- salto fino al bordo della rete
				local p0 = me.pos
				local goal = S.ground(land - me.facing * 3)
				S.anim(0.6, function(a)
					if me.alive then
						me.pos = S.ground(p0:Lerp(goal, S.ease.inOut(a))) + UP * (4 * 4 * a * (1 - a))
					end
				end, function()
					if me.alive then
						me.pos = S.ground(me.pos)
					end
				end)
			end },
			{ 2.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.1, function(a)
					tri.down = a
				end)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(20), 0, 0), 0.1)
				S.fx("spikes", { pos = land, r = 3, c = BRONZE })
				S.shake(land, 1.2)
				local n = S.hit(me, land, 3.5, 11 * k, { knock = 35, up = 20, fx = item.fx, bag = rec })
				S.show("label", land + UP * 4, { tx = n > 0 and "AFFONDO!" or "MANCATO!", c = GOLD })
				if n > 0 then
					S.say(land + UP * 8, "OOOOH!", Color3.new(1, 1, 1), 1.2)
				end
			end },
			{ 2.9, function()
				for i = 1, 6 do
					if bars[i].Parent then
						S.fade(bars[i], 0.3)
					end
				end
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
					S.pose(model, "ArmL", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.say(me.model, "IN ARENA!", GOLD, 1.3)
					S.show("sparkle", me.model, { c = GOLD, n = 10 })
					S.pose(me.model, "ArmR", CFrame.Angles(math.rad(170), 0, 0), 0.3)
					G.after(1, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "ArmR", CFrame.new(), 0.3)
						end
					end, "gladiatore entrata")
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 3,
				next = G.now() + 1.2,
				fn = function(me, t)
					return netAndTrident(me, t, rec)
				end,
			}
		end,
	}
end
