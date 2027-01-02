-- INSETTO STECCO (stella N, melee): lo impugni come un bastone e lui non si offende, come sempre. Al primo
-- colpo e poi ogni quinto propone: "GIOCHIAMO AI BASTONCINI?". Sul nemico piove dall'alto un mucchio di
-- bastoncini colorati (il cerchio e' l'avviso), "TIC TAC TOC!", e lui resta incastrato sotto. Ma uno dei
-- bastoncini ha due occhietti... e' l'insetto stecco travestito! Si muove: "OPS, MI SONO MOSSO!", e il
-- mucchio salta tutto in aria (secondo cerchio) sbalzando via il nemico. Poi il bastoncino furbo fa ciao.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOODS = {
		Color3.fromRGB(150, 105, 60),
		Color3.fromRGB(230, 70, 70),
		Color3.fromRGB(70, 140, 230),
		Color3.fromRGB(250, 210, 70),
		Color3.fromRGB(90, 190, 90),
	}
	local NS = 7

	local function heap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or WOODS[1]
		local c = G.fxColor(item.fx, Color3.fromRGB(250, 210, 70))
		local L = 2.9
		local P = S.ground(G.pos(e))
		S.say(u.model, "GIOCHIAMO AI BASTONCINI?", c1, 0.7)
		S.warn(P, 3.6, 0.75, c)
		local sticks = {}
		local rest = {}
		for i = 1, NS do
			local col = (i == 1) and c1 or WOODS[(i % #WOODS) + 1]
			sticks[i] = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.22, 0.22), color = col, mat = "Wood", life = L })
			local a = i * 2.4
			local tilt = (i % 2 == 0) and 0.35 or -0.3
			rest[i] = CFrame.new(P + UP * (0.4 + i * 0.25) + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.6) * CFrame.Angles(0, a, tilt)
		end
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.new(1, 1, 1), life = L, transp = 1 })
		end
		-- fall = caduta (0..1), wig = il bastoncino vero si muove, pop = mucchio in aria (0..1)
		local st = { fall = 0, wig = 0, pop = 0 }
		S.loop(function(dt, t)
			if not sticks[1].Parent then
				return false
			end
			for i = 1, NS do
				local f = math.clamp(st.fall * 1.6 - (i - 1) * 0.1, 0, 1)
				local cf = rest[i] + UP * (1 - f) * 18
				if st.pop > 0 then
					local a = i * 2.4
					cf = cf + Vector3.new(math.cos(a), 0, math.sin(a)) * st.pop * 5 + UP * math.sin(st.pop * math.pi) * 5
					cf = cf * CFrame.Angles(st.pop * i, 0, st.pop * 3)
				end
				if i == 1 then
					cf = cf * CFrame.Angles(0, 0, math.sin(t * 30) * 0.12 * st.wig)
					eyes[1].CFrame = cf * CFrame.new(2.9, 0.2, -0.15)
					eyes[2].CFrame = cf * CFrame.new(2.9, 0.2, 0.15)
				end
				sticks[i].CFrame = cf
			end
			return u.alive
		end, L)
		S.anim(0.6, function(a)
			st.fall = a
		end, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = "TIC TAC TOC!", c = c, size = 1 })
			S.fx("thud", { pos = P, r = 2.5 })
			S.hit(u, P, 3.6, 6 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
		end)
		-- il bastoncino vero apre gli occhi e si muove
		G.after(1.1, function()
			if not u.alive then
				return
			end
			eyes[1].Transparency = 0
			eyes[2].Transparency = 0
			st.wig = 1
			S.say(P + UP * 4, "OPS, MI SONO MOSSO!", c1, 0.7)
			S.warn(P, 4, 0.65, c)
		end, "stecco si muove")
		G.after(1.8, function()
			if not u.alive then
				return
			end
			st.wig = 0
			S.fx("pop", { c = c, pos = P + UP, r = 3 })
			S.show("props", P + UP, { c = c1, n = 6, mode = "cyl" })
			S.hit(u, P, 4, 7 * k, { knock = 40, up = 12, fx = item.fx, bag = w })
			S.anim(0.6, function(a)
				st.pop = a
			end, function()
				S.say(sticks[1], "TORNO A FARE IL RAMETTO!", c1, 0.5)
				for i = 1, NS do
					S.fade(sticks[i], 0.4)
				end
				S.fade(eyes[1], 0.4)
				S.fade(eyes[2], 0.4)
			end)
		end, "stecco salta")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			heap(ps, item, w)
		end,
	}
end
