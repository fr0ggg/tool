-- BASTONCINO DI ZUCCHERO (stella H, move): ti agganci e voli come sempre. Poi il bastoncino diventa
-- gigante e si pianta accanto al nemico come un palo da barbiere: la riga rossa si stacca e gli gira
-- attorno a spirale, sempre piu' stretta ("GIRA LA RIGA!"), finche' lo lega. Alla fine il bastoncino
-- trema "CRIC..." e si spezza "CRAC!": i pezzi di zucchero schizzano tutto attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 40)
	local WHITE = Color3.fromRGB(250, 248, 245)
	local NR = 10

	local function cane(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cR = G.fxColor(item.fx, item.colors[2] or RED)
		local H = 9 * math.clamp(item.size or 1, 0.8, 1.4)
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = P + side * 3.5
		-- il bastoncino: fusto bianco, anelli rossi inclinati, uncino in cima
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(H, 1.2, 1.2), color = cW, mat = "Glass", life = 3 })
		local rings, hook, rib = {}, {}, {}
		for i = 1, 5 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.3, 1.3), color = cR, life = 3 })
			hook[i] = S.part({ shape = "Ball", size = Vector3.new(1.25, 1.25, 1.25), color = (i % 2 == 0) and cR or cW, mat = "Glass", life = 3 })
		end
		for i = 1, NR do
			rib[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cR, neon = true, transp = 1, life = 2.4 })
		end
		local st = { y = 22, shake = 0, r = 6, spin = 0, rib = false }
		S.loop(function(dt, t)
			if not shaft.Parent then
				return false
			end
			local base = C + UP * st.y + side * math.sin(t * 60) * st.shake
			shaft.CFrame = CFrame.new(base + UP * H / 2) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 5 do
				local y = H * (i - 0.5) / 5
				rings[i].CFrame = CFrame.new(base + UP * y) * CFrame.Angles(0, t * 4 + i, 0) * CFrame.Angles(0, 0, math.pi / 2 + 0.5)
				local a = math.pi * (i - 1) / 4
				hook[i].CFrame = CFrame.new(base + UP * (H + math.sin(a) * 1.4) - side * (1.4 - math.cos(a) * 1.4))
			end
			if st.rib then
				st.spin = st.spin + dt * 9
				for i = 1, NR do
					local a = st.spin + i * 0.9
					rib[i].Transparency = 0
					rib[i].CFrame = CFrame.new(P + UP * (0.6 + i * 0.4) + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r)
				end
			end
			return true
		end, 3)
		S.seq({
			{ 0, function()
				S.anim(0.3, function(a)
					st.y = 22 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = C, r = 3 })
					S.say(hook[3], "GIRA LA RIGA!", cR, 1)
				end)
				S.warn(P, 5, 1.1, cR)
			end },
			-- la riga si stacca e gira stringendosi
			{ 0.35, function()
				st.rib = true
				S.anim(0.95, function(a)
					st.r = 6 - 4.6 * S.ease.inOut(a)
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "LEGATO!", c = cR, size = 1 })
				local n, list = S.hit(u, P, 3.5, 8 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2, 1, u)
				end
				S.warn(C, 7, 0.75, cR)
				S.say(shaft, "CRIC... CRIC...", WHITE, 0.7)
				st.shake = 0.25
			end },
			{ 2.1, function()
				st.rib = false
				for i = 1, NR do
					S.remove(rib[i])
				end
				S.remove(shaft)
				for i = 1, 5 do
					S.remove(rings[i])
					S.fly(hook[i], hook[i].Position, C + Vector3.new(math.cos(i * 1.3) * 6, 0.5, math.sin(i * 1.3) * 6), 0.45, 4, nil, 2)
					S.fade(hook[i], 0.6)
				end
				if not u.alive then
					return
				end
				S.show("label", C + UP * 7, { tx = "CRAC!", c = WHITE, size = 1.3 })
				S.show("props", C + UP * 4, { mode = "cyl", c = cR, c2 = cW, n = 12, size = 0.5 })
				S.hit(u, C, 7, 6 * k, { knock = 28, up = 10, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				cane(ps, item)
			end, "bastoncino")
		end,
	}
end
