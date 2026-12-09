-- TEMPURA (stella S, shoot): i gamberoni croccanti a coppie restano. Al primo tiro e poi ogni cinque, sopra
-- il nemico compare un GAMBERONE gigante ancora senza crosta, tutto rosa. Una nuvola di pastella lo avvolge, "PASTELLA!",
-- e la crosta si gonfia, dorata e bitorzoluta, sempre piu' grossa (il cerchio e' l'avviso). Poi si tuffa di
-- testa: "CRUNCH!", la crosta va in mille briciole croccanti che schizzano tutto attorno, e il gamberone,
-- di nuovo senza crosta, scappa via imbarazzato: "LA MIA PANATURA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 150, 130)
	local GOLD = Color3.fromRGB(240, 200, 100)
	local TAIL = Color3.fromRGB(240, 90, 50)
	local BATTER = Color3.fromRGB(255, 245, 215)

	-- niente cose bollenti: si tolgono solo le bruciature, gli altri effetti contano ancora
	local function cool(fx)
		local o = {}
		for name, v in pairs(fx or {}) do
			if name ~= "fire" then
				o[name] = v
			end
		end
		return o
	end

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.tempuraT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local fx = cool(item.fx)
		local cG = item.colors[1] or GOLD
		local cT = item.colors[2] or TAIL
		local c = G.fxColor(fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.1
		local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 4.4), color = PINK, mat = "SmoothPlastic", life = L })
		local tailA = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 1.4), color = cT, life = L })
		local tailB = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 1.4), color = cT, life = L })
		local cloud = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = BATTER, transp = 1, life = L })
		local bumps = {}
		for i = 1, 5 do
			bumps[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cG, transp = 1, life = L })
		end
		-- pos = centro, tip = 0 in orizzontale / 1 di testa in giu', coat = crosta (0 nuda, 1 enorme)
		local st = { pos = P + UP * 9, tip = 0, coat = 0, wig = 1 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(-st.tip * math.pi / 2, math.sin(t * 9) * 0.15 * st.wig, 0)
			local g = 1 + st.coat * 0.9
			body.Size = Vector3.new(1.6 * g, 1.6 * g, 4.4 * (1 + st.coat * 0.3))
			body.Color = PINK:Lerp(cG, st.coat)
			body.CFrame = cf
			local back = 2.2 * (1 + st.coat * 0.3)
			tailA.CFrame = cf * CFrame.new(0, 0.3, back) * CFrame.Angles(0.5, 0.5, 0)
			tailB.CFrame = cf * CFrame.new(0, 0.3, back) * CFrame.Angles(0.5, -0.5, 0)
			for i = 1, (st.free and 0 or 5) do
				local a = i * 1.25
				bumps[i].Transparency = st.coat > 0.3 and 0 or 1
				bumps[i].Size = Vector3.new(0.9, 0.9, 0.9) * st.coat
				bumps[i].CFrame = cf * CFrame.new(math.cos(a) * 0.85 * g, math.sin(a) * 0.85 * g, (i - 3) * 0.9)
			end
			return u.alive
		end, L)
		S.say(body, "PASTELLA!", BATTER, 0.7)
		cloud.CFrame = CFrame.new(st.pos)
		cloud.Transparency = 0.3
		S.anim(0.35, function(a)
			cloud.Size = Vector3.new(6, 6, 6) * S.ease.out(a)
		end, function()
			S.fade(cloud, 0.35)
		end)
		S.warn(P, 4.5, 1.25, c)
		S.anim(0.9, function(a)
			st.coat = S.ease.back(a)
		end)
		S.seq({
			{ 0.7, function()
				S.say(body, "CROCCANTE...", cG, 0.5)
			end },
			{ 1.0, function()
				st.wig = 0
				local from = st.pos
				S.anim(0.25, function(a)
					st.tip = a
					st.pos = from:Lerp(P + UP * 3, a * a)
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				st.coat = 0
				st.free = true
				S.show("label", P + UP * 6, { tx = "CRUNCH!", c = cG, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "cube", c = cG, n = 12, size = 0.5 })
				S.shake(P, 0.5)
				S.hit(u, P, 4.5, 10 * k, { knock = 10, stun = 0.4, fx = fx, bag = bag })
				for i = 1, 5 do
					local a = i * math.pi * 2 / 5
					bumps[i].Transparency = 0
					bumps[i].Size = Vector3.new(0.9, 0.9, 0.9)
					S.fly(bumps[i], bumps[i].Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6) + UP * 0.3, 0.45, 3)
				end
			end },
			{ 1.55, function()
				st.tip = 0
				st.wig = 2
				S.say(body, "LA MIA PANATURA!", PINK, 0.8)
				local from = st.pos
				S.anim(0.9, function(a)
					st.pos = from + d * 8 * a + UP * math.abs(math.sin(a * math.pi * 3)) * 1.5
				end)
			end },
			{ 2.5, function()
				for _, p in ipairs({ body, tailA, tailB }) do
					S.fade(p, 0.3)
				end
				for i = 1, 5 do
					S.fade(bumps[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.tempuraT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
