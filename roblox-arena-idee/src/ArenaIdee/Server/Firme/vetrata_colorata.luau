-- VETRATA COLORATA (stella P, shield): la vetrata che spezza i colpi in mille colori resta. In piu' davanti
-- a te si alza una finestra di nove vetri colorati (con un'arancia e un rombo disegnati) e dietro sorge un
-- sole di cartone: "CHE LUCE!". La luce passa dai vetri e per terra si stende un TAPPETO DI QUADRETTI colorati
-- che scivola fino al nemico (l'avviso). I quadretti si accendono a serpentina, "TIN! TIN! TIN!" (quello
-- al centro pizzica), e alla fine tutti insieme: "ARCOBALENO!", un lampo di colori che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAD = Color3.fromRGB(40, 35, 45)
	local SUN = Color3.fromRGB(255, 215, 80)
	local PANES = {
		Color3.fromRGB(230, 60, 150), Color3.fromRGB(60, 110, 230), Color3.fromRGB(245, 190, 50),
		Color3.fromRGB(70, 200, 110), Color3.fromRGB(255, 140, 40), Color3.fromRGB(150, 80, 220),
		Color3.fromRGB(60, 200, 220), Color3.fromRGB(230, 60, 60), Color3.fromRGB(245, 240, 120),
	}
	-- ordine a serpentina: riga per riga, avanti e indietro
	local SNAKE = { 1, 2, 3, 6, 5, 4, 7, 8, 9 }

	local function glass(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			S.say(u.model, "CHE BELLA LUCE!", SUN, 0.6)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = {}
		for i = 1, 9 do
			cols[i] = PANES[i]
		end
		cols[1] = item.colors[1] or cols[1]
		cols[2] = item.colors[2] or cols[2]
		cols[3] = item.colors[3] or cols[3]
		local c = G.fxColor(item.fx, cols[3])
		local L = 3.4
		local P = S.ground(G.pos(e))
		local me = S.ground(G.pos(u))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W = me + d * 3.5 + UP * 5
		local win = CFrame.lookAt(W, W + d)
		local cell = 1.6
		local frame = S.part({ size = Vector3.new(3 * cell + 0.4, 3 * cell + 0.4, 0.12), color = LEAD, cf = win * CFrame.new(0, 0, 0.12), life = L })
		local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SUN, neon = true, life = L })
		local shaft = S.part({ size = Vector3.new(4, 0.1, 1), color = SUN, neon = true, transp = 0.85, life = L })
		local panes, tiles = {}, {}
		for i = 1, 9 do
			local r = math.floor((i - 1) / 3)
			local q = (i - 1) % 3
			panes[i] = S.part({ size = Vector3.new(cell - 0.16, cell - 0.16, 0.16), color = cols[i], mat = "Glass", transp = 0.3, cf = win * CFrame.new((q - 1) * cell, (1 - r) * cell, 0), life = L })
			tiles[i] = S.part({ size = Vector3.new(2.6, 0.12, 2.6), color = cols[i], neon = true, transp = 1, life = L })
		end
		-- l'arancia e il rombo dipinti su due vetri
		S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.2), color = Color3.fromRGB(255, 150, 30), cf = win * CFrame.new(0, 0, -0.12), life = L })
		S.part({ size = Vector3.new(0.7, 0.7, 0.2), color = Color3.new(1, 1, 1), cf = win * CFrame.new(-cell, -cell, -0.12) * CFrame.Angles(0, 0, math.pi / 4), life = L })
		local st = { sun = -4, at = me + d * 6, show = 0 }
		S.loop(function()
			if not sun.Parent then
				return false
			end
			local sp = W - d * 4 + UP * st.sun
			sun.CFrame = CFrame.new(sp)
			local mid = (W + st.at) / 2
			local len = (st.at - W).Magnitude
			shaft.Size = Vector3.new(4 * st.show + 0.1, 0.1, len)
			shaft.CFrame = CFrame.lookAt(mid, st.at)
			for i = 1, 9 do
				local r = math.floor((i - 1) / 3)
				local q = (i - 1) % 3
				local p = st.at + d * ((r - 1) * -2.8) + side * ((q - 1) * 2.8) + UP * 0.08
				tiles[i].CFrame = S.face(p, d)
			end
			return u.alive
		end, L)
		S.say(sun, "CHE LUCE!", SUN, 0.7)
		S.anim(0.4, function(a)
			st.sun = -4 + 6.5 * S.ease.out(a)
		end)
		S.seq({
			{ 0.35, function()
				for i = 1, 9 do
					tiles[i].Transparency = 0.6
				end
				local from = st.at
				S.anim(0.45, function(a)
					st.show = a
					st.at = from:Lerp(P, S.ease.inOut(a))
				end)
			end },
			{ 0.8, function()
				S.warn(P, 4.5, 1.6, c)
			end },
		})
		for n = 1, 9 do
			local i = SNAKE[n]
			G.after(0.9 + (n - 1) * 0.13, function()
				if not tiles[i].Parent then
					return
				end
				tiles[i].Transparency = 0.05
				panes[i].Material = Enum.Material.Neon
				if n % 3 == 1 then
					S.show("label", tiles[i].Position + UP * 4, { tx = "TIN!", c = cols[i], size = 0.7 })
				end
				if i == 5 and u.alive then
					S.hit(u, P, 2.4, 4 * k, { knock = 4, fx = item.fx, bag = bag })
				end
			end, "vetrata tin")
		end
		G.after(2.4, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "ARCOBALENO!", c = c, size = 1.3 })
			S.show("rainbow", P, { c = cols[1], c2 = cols[2] })
			S.show("confetti", P + UP * 2, { c = cols[3], c2 = cols[2], n = 16 })
			S.flash(P, Color3.new(1, 1, 1), 8)
			S.hit(u, P, 4.6, 9 * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
		end, "vetrata finale")
		G.after(2.8, function()
			for i = 1, 9 do
				S.fade(tiles[i], 0.3)
				S.fade(panes[i], 0.4)
			end
			S.fade(frame, 0.4)
			S.fade(sun, 0.4)
			S.fade(shaft, 0.3)
		end, "vetrata via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				glass(ps, item)
			end, "vetrata_colorata")
		end,
	}
end
