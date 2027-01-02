-- MAGNETITE (stella I, forza): il sasso tira a te i nemici come sempre. Al primo colpo e poi uno si' e uno
-- no, ai lati del nemico spuntano due poli, uno ROSSO (N) e uno BLU (S), e fra loro la limatura di ferro
-- disegna in aria gli archi del campo magnetico (l'avviso): "ZZZMMM...". Il nemico viene tirato nel mezzo,
-- poi la limatura precipita e si rizza di colpo in SPINE nere sotto di lui: "SPINE DI FERRO!", stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local BLUE = Color3.fromRGB(50, 90, 220)
	local IRON = Color3.fromRGB(35, 35, 40)

	local function field(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 150, 170))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local poles = {
			S.part({ size = Vector3.new(1.6, 3, 1.6), color = RED, life = 2.6, cf = CFrame.new(P + side * 5 + UP * 1.5) }),
			S.part({ size = Vector3.new(1.6, 3, 1.6), color = BLUE, life = 2.6, cf = CFrame.new(P - side * 5 + UP * 1.5) }),
		}
		S.say(poles[1], "N", RED, 1.2)
		S.say(poles[2], "S", BLUE, 1.2)
		S.say(P + UP * 9, "ZZZMMM...", c, 0.9)
		S.warn(P, 4, 1.1, c)
		-- la limatura disegna tre archi di campo fra i due poli
		local dots = {}
		for arc = 1, 3 do
			for j = 1, 5 do
				G.after(0.1 + (arc - 1) * 0.15 + j * 0.04, function()
					if not u.alive then
						return
					end
					local a = j / 6 * math.pi
					local r = 5
					local p = P + side * (math.cos(a) * r) + UP * (1.5 + math.sin(a) * (1.5 + arc * 1.3)) + d * ((arc - 2) * 1.2)
					dots[#dots + 1] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = IRON, mat = "Metal", life = 2, cf = CFrame.new(p) })
				end, "magnetite")
			end
		end
		-- attrazione verso il centro
		S.loop(function(dt, t)
			if not u.alive then
				return false
			end
			local list = S.targets(u.team, P, 8)
			for i = 1, #list do
				local to = G.flatDir(G.pos(list[i].u), P)
				if to.Magnitude > 0.5 then
					G.pull(list[i].u, to * 7 * dt)
				end
			end
			return t < 0.9
		end, 1)
		S.seq({
			-- la limatura precipita nel centro
			{ 0.95, function()
				for i = 1, #dots do
					local m = dots[i]
					if m.Parent then
						S.fly(m, m.Position, P + UP * 0.3, 0.2, 0)
						S.remove(m, 0.25)
					end
				end
			end },
			-- SPINE DI FERRO
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPINE DI FERRO!", c = c, size = 1.2 })
				S.fx("spikes", { c = IRON, pos = P, r = 4 })
				for i = 1, 6 do
					local a = i * math.pi / 3
					local o = Vector3.new(math.cos(a), 0, math.sin(a)) * (0.8 + (i % 2) * 1.6)
					local sp = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.2, 0.6), color = IRON, mat = "Metal", life = 1 })
					S.anim(0.12, function(t)
						if sp.Parent then
							local h = 0.2 + 2.6 * t
							sp.Size = Vector3.new(0.5, h, 0.6)
							sp.CFrame = S.face(P + o + UP * (h / 2), o)
						end
					end, function()
						S.fade(sp, 0.7)
					end)
				end
				S.shake(P, 0.8)
				S.hit(u, P, 4, 9 * k, { knock = 10, up = 14, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, 2 do
					S.fade(poles[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			field(ps, item)
		end,
	}
end
