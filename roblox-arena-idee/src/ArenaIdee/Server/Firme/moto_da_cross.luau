-- MOTO DA CROSS (stella J, mount): la moto corre e alza fango come sempre. Ogni tanto inchioda, si gira
-- di sedere verso il nemico e tiene il freno davanti: "BRAAAP! BRAAAP!". La ruota dietro gira a vuoto e
-- per terra si accende un ventaglio di tre strisce marroni (l'avviso). Poi la SGOMMATA: tre ondate di
-- fango e sassi partono a ventaglio sul nemico, che resta "INFANGATO!" e lento. Infine un'impennata e via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 45)
	local STONE = Color3.fromRGB(130, 125, 120)
	local RANGE = 17

	local function roost(me, t, rec)
		local model = me.model
		if me.sgommata or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MUD)
		local cO = item.colors[1] or Color3.fromRGB(255, 140, 30)
		me.sgommata = true
		me.dash = nil
		S.hold(me, 2.4)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = -d
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), color = Color3.fromRGB(30, 30, 30), life = 2.4 })
		local st = { spin = 0 }
		S.loop(function(dt, tt)
			if not (wheel.Parent and me.alive) or tt > 2.3 then
				return false
			end
			st.spin = st.spin + dt * 40
			local g = S.ground(me.pos)
			wheel.CFrame = CFrame.lookAt(g + d * 1.8 + UP * 1.1, g + d * 3 + UP * 1.1) * CFrame.Angles(-st.spin, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 2.4)
		S.say(model, "BRAAAP! BRAAAP!", cO, 0.8)
		-- il ventaglio d'avviso
		local dirs = {}
		for i = -1, 1 do
			local a = i * math.rad(22)
			local v = Vector3.new(d.X * math.cos(a) - d.Z * math.sin(a), 0, d.X * math.sin(a) + d.Z * math.cos(a))
			dirs[#dirs + 1] = v
			S.part({ size = Vector3.new(1.6, 0.1, RANGE), cf = S.face(O + v * (RANGE / 2 + 1) + UP * 0.08, v), color = c, neon = true, transp = 0.5, life = 1.5 })
		end
		S.show("smoke", O + d * 2, { c = MUD, n = 4 })
		local function wave(n)
			if not (me.alive and S.alive(rec) and wheel.Parent) then
				return
			end
			local from = wheel.Position
			for i = 1, 3 do
				local blob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (n == 3 and 1.3 or 0.9), color = (n == 3) and STONE or c, mat = (n == 3) and "Slate" or "Mud", life = 1 })
				local to = S.ground(O + dirs[i] * (RANGE - 2 + math.random() * 3)) + UP * 0.5
				S.fly(blob, from, to, 0.35, 3, function()
					S.remove(blob)
				end)
			end
			S.show("props", from, { mode = "ball", c = c, n = 4, size = 0.4 })
			S.cone(me, O, d, RANGE + 1, 60, (n == 3 and 5 or 3) * k, { knock = (n == 3) and 26 or 10, slow = 2, stun = (n == 3) and 0.5 or nil, fx = item.fx, bag = rec })
		end
		S.seq({
			{ 0.8, function()
				S.say(model, "SGOMMATA!", c, 0.6)
				wave(1)
			end },
			{ 1.05, function()
				wave(2)
			end },
			{ 1.3, function()
				wave(3)
				if me.alive and S.alive(rec) then
					S.show("label", P + UP * 5, { tx = "INFANGATO!", c = c, size = 1.1 })
				end
			end },
			{ 1.8, function()
				S.fade(wheel, 0.3)
				if not me.alive then
					return
				end
				me.facing = d
				S.say(model, "CI VEDIAMO AL TRAGUARDO!", cO, 0.6)
				S.fx("dash", { c = c, model = model })
			end },
			{ 2.4, function()
				me.sgommata = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 18, pause = 2.2, next = G.now() + 0.4, fn = function(me, t)
				return roost(me, t, rec)
			end }
		end,
	}
end
