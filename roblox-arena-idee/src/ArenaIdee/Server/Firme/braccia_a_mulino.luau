-- BRACCIA A MULINO (stella O, melee): il mulinello di pugni attorno a te resta. Al primo colpo e poi ogni
-- quarto mulini cosi' forte che due braccia a spaghetto coi guantoni ti scappano via, "NON SI FERMANO
-- PIU'!", e partono da sole come una trottola, a zig zag fino al nemico (il cerchio e' l'avviso). Li' gli
-- girano attorno: "PAF!", "PAF!", "PAF!", poi gli viene il capogiro, barcollano e si scontrano: "TONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local SKIN = Color3.fromRGB(255, 205, 160)

	local function runaway(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.millT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or RED
		local cC = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local L = 3.2
		local hub = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cC, life = L })
		local arms, gloves, cuffs = {}, {}, {}
		for i = 1, 2 do
			arms[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.45, 0.45), color = SKIN, life = L })
			gloves[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.3, 1.5), color = cG, life = L })
			cuffs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = cC, life = L })
		end
		local st = { pos = G.pos(u) + UP * 2, spin = 0, speed = 10, tilt = 0, wob = 0, reach = 3 }
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			st.spin = st.spin + (dt or 0.03) * st.speed
			local base = CFrame.new(st.pos) * CFrame.Angles(math.sin(t * 7) * st.wob, 0, math.cos(t * 7) * st.wob + st.tilt) * CFrame.Angles(0, st.spin, 0)
			hub.CFrame = base
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local r = st.reach
				arms[i].Size = Vector3.new(r, 0.45, 0.45)
				arms[i].CFrame = base * CFrame.new(s * r / 2, math.sin(st.spin * 2 + i) * 0.3, 0)
				cuffs[i].CFrame = base * CFrame.new(s * (r + 0.1), 0, 0)
				gloves[i].CFrame = base * CFrame.new(s * (r + 0.8), 0, 0)
			end
			return true
		end, L)
		S.say(u.model, "NON SI FERMANO PIU'!", cG, 0.8)
		-- girano sopra di te sempre piu' veloci, poi scappano
		S.anim(0.45, function(a)
			if u.alive then
				st.pos = G.pos(u) + UP * (2 + a * 1.5)
			end
			st.speed = 10 + 20 * a
		end)
		local P
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				e = (e and e.alive) and e or S.enemy(u, 40)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				S.warn(P, 4.2, 1.95, c)
				local from = st.pos
				local d = G.flatDir(from, P)
				local side = Vector3.new(-d.Z, 0, d.X)
				S.anim(0.9, function(a)
					st.pos = from:Lerp(P + UP * 2.2, a) + side * math.sin(a * 3 * math.pi) * 2.5
					st.wob = 0.25
				end)
			end },
			{ 1.4, function()
				S.anim(1.0, function(a)
					st.pos = P + UP * 2.2 + Vector3.new(math.cos(a * 9) * 1.5, 0, math.sin(a * 9) * 1.5)
				end)
			end },
		})
		-- tre pugni in fila
		for i = 1, 3 do
			S.seq({ { 1.4 + (i - 1) * 0.4, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * (5 + i * 0.5), { tx = "PAF!", c = cG, size = 0.7 + 0.15 * i })
				S.show("props", P + UP * 2, { mode = "ball", c = cG, c2 = cC, n = 3 })
				S.hit(u, P, 4.2, 3 * k, { knock = 4, fx = item.fx, bag = bag })
			end } })
		end
		S.seq({
			{ 2.2, function()
				if not P then
					return
				end
				-- capogiro: barcollano e si scontrano
				S.say(P + UP * 6, "GIRA LA TESTA...", cC, 0.6)
				S.warn(P, 5, 0.6, c)
				S.anim(0.6, function(a)
					st.speed = 30 * (1 - a) + 2
					st.wob = 0.25 + 0.5 * a
					st.reach = 3 - 2.4 * a
				end)
			end },
			{ 2.8, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONK!", c = cC, size = 1.3 })
				S.show("glyphs", P + UP * 4, { tx = "★", c = Color3.fromRGB(255, 230, 90), n = 5 })
				S.shake(P, 0.5)
				S.hit(u, P, 5, 6 * k, { knock = 18, up = 6, stun = 0.5, fx = item.fx, bag = bag })
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from:Lerp(S.ground(P) + UP * 0.6, a * a)
					st.tilt = a * 1.4
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.millT or 0) then
				return
			end
			runaway(ps, item, w)
		end,
	}
end
