-- CALCOLATRICE (stella L, buff): i tuoi colpi fanno di piu' come sempre. In piu' sopra il nemico compare
-- una calcolatrice gigante che "calcola il punto debole": i tasti si schiacciano da soli, "0... 7... 7...
-- 3... 4", poi "=": la calcolatrice fa una giravolta e si mette a testa in giu', cosi' sul display si legge
-- "hELLO!" (il vecchio scherzo). E per salutare gli cade addosso col display: "RISULTATO: BERNOCCOLO!", numeri ovunque.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(60, 62, 70)
	local SCREEN = Color3.fromRGB(170, 230, 150)
	local KEY = Color3.fromRGB(225, 225, 230)
	local DIGITS = { "0.", "0.7", "0.77", "0.773", "0.7734" }

	local function calc(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BODY
		local cS = item.colors[2] or SCREEN
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local body = S.part({ size = Vector3.new(4, 6, 0.6), color = cB, life = L })
		local screen = S.part({ size = Vector3.new(3.2, 1.3, 0.2), color = cS, neon = true, life = L })
		local keys = {}
		for i = 1, 6 do
			keys[i] = S.part({ size = Vector3.new(0.8, 0.8, 0.3), color = (i == 6) and Color3.fromRGB(255, 140, 50) or KEY, life = L })
		end
		local st = { pos = P + UP * 22, flip = 0, press = 0, key = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos - d) * CFrame.Angles(0, 0, st.flip)
			body.CFrame = cf
			screen.CFrame = cf * CFrame.new(0, 1.8, -0.35)
			for i = 1, 6 do
				local x = ((i - 1) % 3 - 1) * 1.1
				local y = (i <= 3) and -0.2 or -1.5
				local push = (st.key == i) and st.press * 0.2 or 0
				keys[i].CFrame = cf * CFrame.new(x, y, -0.4 + push)
			end
			return t < L
		end, L)
		local H = P + UP * 9
		S.anim(0.4, function(a)
			st.pos = (P + UP * 22):Lerp(H, S.ease.back(a))
		end)
		S.say(H + UP * 4, "CALCOLO IL PUNTO DEBOLE...", c, 0.9)
		S.warn(P, 4.5, 1.1, c)
		local function tap(i, txt)
			st.key = i
			S.anim(0.12, function(a)
				st.press = math.sin(a * math.pi)
			end)
			S.say(screen, txt, Color3.fromRGB(30, 60, 30), 0.3)
		end
		local steps = {}
		for i = 1, 5 do
			steps[#steps + 1] = { 0.3 + i * 0.13, function()
				tap((i % 5) + 1, DIGITS[i])
			end }
		end
		steps[#steps + 1] = { 1.05, function()
			tap(6, "=")
			S.anim(0.35, function(a)
				st.flip = math.pi * S.ease.back(a)
			end)
			S.warn(P, 4.5, 0.75, c)
		end }
		steps[#steps + 1] = { 1.4, function()
			S.say(H + UP * 4, "hELLO!", c, 0.7)
			S.show("label", H + UP * 2, { tx = "0.7734 = hELLO", c = cS, size = 0.8 })
		end }
		steps[#steps + 1] = { 1.55, function()
			local from = st.pos
			S.anim(0.25, function(a)
				st.pos = from:Lerp(P + UP * 3, a * a)
			end)
		end }
		steps[#steps + 1] = { 1.8, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "RISULTATO: BERNOCCOLO!", c = c, size = 1.3 })
			S.show("glyphs", P + UP * 3, { tx = "1+2=3", c = cS, n = 8 })
			S.fx("thud", { pos = P, r = 4.5 })
			S.shake(P, 0.4)
			S.hit(u, P, 4.5, 9 * k, { knock = 15, stun = 0.6, fx = item.fx, bag = bag })
			local from = st.pos
			S.anim(0.4, function(a)
				st.pos = from + UP * (4 * 4 * a * (1 - a)) + d * 3 * a
			end)
		end }
		steps[#steps + 1] = { 2.3, function()
			S.fade(body, 0.4)
			S.fade(screen, 0.4)
			for i = 1, 6 do
				S.fade(keys[i], 0.4)
			end
		end }
		S.seq(steps)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			calc(ps, item)
		end,
	}
end
