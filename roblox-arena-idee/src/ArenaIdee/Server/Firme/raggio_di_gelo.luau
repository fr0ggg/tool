-- RAGGIO DI GELO (stella H, beam): il raggio azzurro rallenta come sempre. In piu' una scheggia del raggio
-- sale in cielo e sopra il nemico congela una nuvoletta: sotto spuntano quattro ghiaccioli appuntiti e uno
-- enorme in mezzo, che gocciolano (cerchio azzurro: l'avviso). "CRIC... CRIC...": i piccoli cadono uno dopo
-- l'altro tutt'attorno a lui, poi il grosso gli piomba in testa: "CRASH!" e chi c'e' sotto resta congelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(150, 220, 255)
	local SNOW = Color3.fromRGB(240, 250, 255)

	local function icicle(size, len, pos)
		return S.part({ shape = "Cylinder", size = Vector3.new(len, size, size), color = ICE, mat = "Ice", transp = 0.15, life = 2.4,
			cf = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)) })
	end

	local function storm(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		local P = S.ground(G.pos(e))
		local H = 11
		local sky = P + UP * H
		S.fx("line", { c = c, from = u.root.Position + UP, to = sky, w = 0.3 })
		-- la nuvoletta gelata
		local cloud = {}
		for i = 1, 3 do
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(4, 3, 4) * (1 - (i - 2) * (i - 2) * 0.25), color = SNOW, mat = "Glass",
				transp = 0.3, life = 2.4, cf = CFrame.new(sky + Vector3.new((i - 2) * 2.4, 0.6, 0)) })
		end
		-- quattro ghiaccioli in cerchio e uno grosso in mezzo
		local spots, ices = {}, {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + 0.4
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3
			ices[i] = icicle(0.7, 2.6, spots[i] + UP * (H - 2))
		end
		spots[5] = P
		ices[5] = icicle(1.6, 4.5, P + UP * (H - 2.8))
		S.warn(P, 5, 1.4, c)
		S.say(sky + UP * 2.5, "CRIC... CRIC...", c, 0.9)
		S.show("sparkle", sky - UP * 2, { c = SNOW, n = 8 })
		for i = 1, 5 do
			local t = (i < 5) and (0.65 + (i - 1) * 0.15) or 1.35
			G.after(t, function()
				local ic = ices[i]
				if not (u.alive and ic.Parent) then
					return
				end
				local from = ic.Position
				local to = spots[i] + UP * ((i < 5) and 1.3 or 2.2)
				S.anim(0.12, function(a)
					if ic.Parent then
						ic.CFrame = CFrame.new(from:Lerp(to, a * a)) * CFrame.Angles(0, 0, math.rad(90))
					end
				end, function()
					if not u.alive then
						return
					end
					if i < 5 then
						S.fx("pop", { c = SNOW, pos = spots[i] + UP, r = 1.5 })
						S.hit(u, spots[i], 3, 3 * k, { knock = 4, fx = item.fx, bag = w })
					else
						S.show("label", P + UP * 6, { tx = "CRASH!", c = c, size = 1.3 })
						S.show("props", P + UP * 2, { c = ICE, n = 10, mode = "wedge" })
						S.fx("nova", { c = c, pos = P, r = 5 })
						S.shake(P, 0.6)
						S.hit(u, P, 4, 9 * k, { knock = 10, freeze = 0.8, fx = item.fx, bag = w })
					end
					S.fade(ic, 0.5)
				end)
			end, "raggio di gelo")
		end
		G.after(1.7, function()
			for i = 1, 3 do
				if cloud[i].Parent then
					S.fade(cloud[i], 0.5)
				end
			end
		end, "raggio di gelo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			storm(ps, item, w)
		end,
	}
end
