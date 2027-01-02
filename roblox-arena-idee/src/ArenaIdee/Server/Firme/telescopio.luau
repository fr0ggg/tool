-- TELESCOPIO (stella I, beam): il raggio di luce stellare resta. Al primo colpo e poi ogni tre, sopra di te
-- si apre a fiore il grande specchio del telescopio spaziale: sei petali d'oro che si spiegano uno per uno.
-- Ogni petalo rimbalza un filo di luce a terra e attorno al nemico si accende un esagono di puntini: i sei
-- raggi bruciano in giro, poi si piegano tutti sul centro, "SPECCHI ALLINEATI!", e lo lanciano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 70)
	local DARK = Color3.fromRGB(40, 40, 60)
	local STAR = Color3.fromRGB(255, 245, 200)

	local function bloom(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 70)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or STAR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u)
		end
		local M = u.root.Position - d * 2 + UP * 7
		local base = CFrame.lookAt(M, P)
		local hub = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = DARK, mat = "Metal", life = 2.6, cf = base })
		local petals, spots, tips = {}, {}, {}
		local R = 5
		for i = 1, 6 do
			petals[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.9, 1.9), color = GOLD, mat = "Foil", life = 2.6, cf = base })
			local a = i * math.pi / 3
			spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * R)
		end
		-- i petali si spiegano uno per uno
		for i = 1, 6 do
			tips[i] = M
			G.after(i * 0.05, function()
				S.anim(0.25, function(a)
					local p = petals[i]
					if p.Parent then
						local r = 1.9 * S.ease.back(a)
						local cf = base * CFrame.Angles(0, 0, i * math.pi / 3) * CFrame.new(r, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
						p.CFrame = cf
						tips[i] = cf.Position
					end
				end)
			end, "telescopio")
		end
		S.say(hub, "SPECCHIO APERTO!", GOLD, 0.8)
		S.warn(P, R + 1.5, 1.1, c)
		G.after(0.4, function()
			for i = 1, 6 do
				S.fx("line", { c = c, from = tips[i] or M, to = spots[i] + UP * 0.2, w = 0.15 })
			end
		end, "telescopio")
		-- i sei puntini bruciano in giro
		for i = 1, 6 do
			G.after(1.1 + i * 0.06, function()
				if not u.alive then
					return
				end
				S.fx("line", { big = true, c = c, from = tips[i] or M, to = spots[i] + UP * 0.2, w = 0.4 })
				S.fx("beamhit", { c = c, pos = spots[i] })
				S.hit(u, spots[i], 2.4, 2 * k, { knock = 6, fx = item.fx, bag = w })
			end, "telescopio")
		end
		G.after(1.15, function()
			S.warn(P, 3.5, 0.6, GOLD)
		end, "telescopio")
		-- SPECCHI ALLINEATI: tutto sul centro
		G.after(1.8, function()
			if not u.alive then
				return
			end
			for i = 1, 6 do
				S.fx("line", { big = true, c = GOLD, from = tips[i] or M, to = P + UP * 0.5, w = 0.5 })
			end
			S.show("label", P + UP * 6, { tx = "SPECCHI ALLINEATI!", c = GOLD, size = 1.2 })
			S.show("spot", P, { c = STAR, r = 3.5 })
			S.fx("nova", { c = c, pos = P, r = 4 })
			S.hit(u, P, 3.5, 8 * k, { knock = 12, up = 30, fx = item.fx, bag = w })
			for i = 1, 6 do
				S.fade(petals[i], 0.5)
			end
			S.fade(hub, 0.5)
		end, "telescopio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.bloomBusy or 0) then
				return
			end
			w.bloomBusy = G.now() + 2.4
			bloom(ps, item, w)
		end,
	}
end
