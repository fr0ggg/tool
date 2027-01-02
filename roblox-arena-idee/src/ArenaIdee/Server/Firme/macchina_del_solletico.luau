-- MACCHINA DEL SOLLETICO (stella M, beam): il raggio del solletico resta. Al primo colpo e poi ogni due,
-- dietro al nemico sale da terra un braccio meccanico con in cima un RULLO DI PIUME che gira come quello
-- dell'autolavaggio: "BIP BIP! SOLLETICO!". Gli passa addosso (cerchio = avviso) e la barra delle RISATE si
-- riempie a ogni grattino. A barra piena "TROPPO SOLLETICO!": lui scoppia a ridere cosi' forte che la
-- risata diventa un'onda, "AHAHAHA!", che sbalza via lui e chi gli sta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local YEL = Color3.fromRGB(255, 225, 80)
	local METAL = Color3.fromRGB(170, 175, 185)
	local NF = 8

	local function bar(p, a, b, w)
		p.Size = Vector3.new(w, w, math.max(0.1, (b - a).Magnitude))
		p.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
	end

	local function tickle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = S.ground(P + d * 5)
		local L = 3.4
		local base = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = METAL, mat = "Metal", life = L })
		local arm1 = S.part({ size = Vector3.new(0.8, 0.8, 1), color = cY, life = L })
		local arm2 = S.part({ size = Vector3.new(0.7, 0.7, 1), color = cY, life = L })
		local elbow = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = METAL, mat = "Metal", life = L })
		local roller = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1, 1), color = cY, life = L })
		local fe = {}
		for i = 1, NF do
			fe[i] = S.part({ size = Vector3.new(0.25, 1.9, 0.7), color = (i % 2 == 0) and cP or Color3.new(1, 1, 1), mat = "Fabric", life = L })
		end
		local st = { rise = 0, lean = 0, spin = 0, rate = 4 }
		local side = Vector3.new(-d.Z, 0, d.X)
		S.loop(function(dt, t)
			if not base.Parent then
				return false
			end
			st.spin = st.spin + dt * st.rate
			base.CFrame = CFrame.new(B + UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
			local top = B + UP * (1 + 6 * st.rise)
			local tip = top:Lerp(P + UP * 2.4, st.lean) + UP * (1 - st.lean) * 2 + side * math.sin(t * 7) * 0.6 * st.lean
			bar(arm1, B + UP * 0.8, top, 0.8)
			elbow.CFrame = CFrame.new(top)
			bar(arm2, top, tip, 0.7)
			local rc = CFrame.lookAt(tip, tip + side) * CFrame.Angles(0, math.pi / 2, 0)
			roller.CFrame = rc
			for i = 1, NF do
				local ang = st.spin + i * (math.pi * 2 / NF)
				fe[i].CFrame = rc * CFrame.new((i % 2 == 0) and 0.8 or -0.8, 0, 0) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 1.3, 0)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(elbow, "BIP BIP! SOLLETICO!", c, 0.8)
		local function scratch(n)
			if not u.alive then
				return
			end
			S.show("glyphs", P + UP * 3, { tx = "HA", c = cY, n = 3 + n })
			S.hit(u, P, 4, 3 * k, { knock = 2, stun = 0.3, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.4, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 4, 1.5, c)
				st.rate = 18
				S.anim(0.4, function(a)
					st.lean = S.ease.out(a)
				end)
			end },
			{ 0.95, function()
				S.show("meter", base, { tx = "RISATE", c = cP, c2 = cY, dur = 1.1 })
				scratch(1)
			end },
			{ 1.4, function()
				S.say(P + UP * 5, "HI HI HI!", cY, 0.5)
				scratch(2)
			end },
			{ 1.85, function()
				scratch(3)
			end },
			{ 2.05, function()
				S.say(P + UP * 6, "TROPPO SOLLETICO!", cP, 0.8)
				S.warn(P, 6, 0.6, cY)
				st.rate = 40
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "AHAHAHA!", c = cY, size = 1.4 })
				S.show("ring", P + UP, { c = cP, r = 7 })
				S.show("glyphs", P + UP * 4, { tx = "HA", c = cP, n = 12 })
				local _, list = S.hit(u, P, 6, 8 * k, { knock = 22, up = 6, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2)
				end
			end },
			{ 2.9, function()
				st.rate = 2
				S.anim(0.4, function(a)
					st.lean = 1 - a
					st.rise = 1 - a
				end)
				for _, p in ipairs({ base, arm1, arm2, elbow, roller }) do
					S.fade(p, 0.45)
				end
				for i = 1, NF do
					S.fade(fe[i], 0.45)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() - (w.tickleT or -10) < 4 then
				return
			end
			w.tickleT = G.now()
			tickle(ps, item, w)
		end,
	}
end
