-- FERMO IMMAGINE (stella P, aura): click! l'immagine si blocca e chi ti sta vicino resta congelato, come
-- sempre. Poi parte l'ANALISI DEL FOTOGRAMMA, come alla moviola in tv: un pennarellone giallo vola sul
-- nemico, gli disegna un cerchio attorno ("VEDIAMO BENE...") e una freccia che punta lontano. "E... PLAY!":
-- il disegno prende vita, il cerchio scivola lungo la freccia e se lo porta via. Dove atterra il pennarello
-- segna una X e ci pianta sopra il punto finale: "PUNTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(255, 225, 40)
	local PEN = Color3.fromRGB(30, 30, 35)
	local N = 12

	local function act(ps, item)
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
		local cI = (item.fx and G.fxColor(item.fx, INK)) or INK
		local cP = item.colors[1] or PEN
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local R = 3
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.5, 0.1, 2 * math.pi * R / N + 0.15), color = cI, neon = true, transp = 1, life = L })
		end
		local shaft = S.part({ size = Vector3.new(0.5, 0.1, 0.1), color = cI, neon = true, transp = 1, life = L })
		local head = S.part({ shape = "Wedge", size = Vector3.new(0.12, 1.6, 1.6), color = cI, neon = true, transp = 1, life = L })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 0.9, 0.9), color = cP, life = L })
		local tip = S.part({ size = Vector3.new(0.5, 0.6, 0.5), color = cI, life = L })
		local st = { pen = P + UP * 8, shift = 0, arrow = 0, shown = 0, lift = 1.5 }
		S.loop(function()
			if not body.Parent then
				return false
			end
			local off = d * st.shift
			for i = 1, N do
				local a = (i - 0.5) / N * math.pi * 2
				local p = P + off + Vector3.new(math.cos(a) * R, 0.12, math.sin(a) * R)
				local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
				segs[i].CFrame = CFrame.lookAt(p, p + tan)
				segs[i].Transparency = (i <= st.shown) and 0.1 or 1
			end
			local len = 7 * st.arrow
			if len > 0.1 then
				shaft.Transparency = 0.1
				shaft.Size = Vector3.new(0.5, 0.1, len)
				shaft.CFrame = S.face(P + off + d * (R + len / 2) + UP * 0.12, d)
				head.Transparency = 0.1
				head.CFrame = S.face(P + off + d * (R + len + 0.6) + UP * 0.12, d) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			-- il pennarello: in verticale, punta in giu'
			tip.CFrame = CFrame.new(st.pen + UP * (0.3 + st.lift))
			body.CFrame = CFrame.new(st.pen + UP * (2.2 + st.lift)) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.show("label", P + UP * 8, { tx = "ANALISI DEL FOTOGRAMMA", c = cI, size = 0.8 })
		S.say(G.pos(u) + UP * 4, "VEDIAMO BENE...", cI, 0.8)
		S.warn(P, R + 0.5, 0.9, cI)
		-- il cerchio
		S.anim(0.5, function(a)
			st.lift = 0
			st.shown = math.floor(a * N + 0.5)
			local ang = a * math.pi * 2
			st.pen = P + Vector3.new(math.cos(ang) * R, 0, math.sin(ang) * R)
		end, function()
			-- la freccia
			S.anim(0.3, function(a)
				st.arrow = a
				st.pen = P + d * (R + 7 * a)
			end, function()
				st.lift = 1.5
			end)
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "E... PLAY!", c = cI, size = 1.2 })
				S.show("glyphs", P + UP * 2, { tx = ">", c = cI, n = 6, mode = "burst" })
				S.hit(u, P - d * 1, R + 0.5, 6 * k, { knock = 32, up = 4, fx = item.fx, bag = bag })
				S.anim(0.35, function(a)
					st.shift = 8 * S.ease.out(a)
				end)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				-- la X dove atterra, poi il punto finale
				local Q = P + d * 9
				S.warn(Q, 3, 0.65, cI)
				S.say(Q + UP * 5, "E QUI...", cI, 0.6)
				S.anim(0.3, function(a)
					st.pen = st.pen:Lerp(Q, a)
					st.lift = 4 * a
				end)
			end },
			{ 2, function()
				if not u.alive then
					return
				end
				local Q = P + d * 9
				S.anim(0.08, function(a)
					st.lift = 4 * (1 - a)
				end)
				S.show("label", Q + UP * 6, { tx = "PUNTO!", c = cI, size = 1.3 })
				S.fx("thud", { pos = Q, r = 2.5 })
				S.hit(u, Q, 3, 4 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				for i = 1, N do
					S.fade(segs[i], 0.3)
				end
				S.fade(shaft, 0.3)
				S.fade(head, 0.3)
				S.fade(body, 0.3)
				S.fade(tip, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				act(ps, item)
			end, "fermo_immagine")
		end,
	}
end
