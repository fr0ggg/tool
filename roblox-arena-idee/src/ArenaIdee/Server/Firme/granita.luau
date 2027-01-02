-- GRANITA (stella F, potere): l'aura gelata normale resta. Ma l'hai bevuta troppo in fretta: "AHIA! MAL
-- DI TESTA!" e ti spunta in testa una corona di ghiaccioli che trema. Il freddo scende nei piedi e a terra
-- si disegnano sei crepe azzurre a stella, una dritta verso il nemico piu' vicino (l'avviso). Poi "CRACK!":
-- lungo le crepe schizzano su punte di ghiaccio color sciroppo che congelano chi ci sta sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local LEN = 16

	local function freeze(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local ice = G.fxColor(item.fx, item.colors[1] or ICE)
		local syrup = item.colors[2] or Color3.fromRGB(255, 240, 120)
		local L = LEN * math.clamp(item.size or 1, 0.8, 1.3)
		-- la corona di ghiaccioli sulla testa (segue il giocatore e trema)
		local crown = {}
		for i = 1, 6 do
			crown[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.1, 0.5), color = ice, mat = "Ice", transp = 0.2, life = 2.4 })
		end
		local grow = 0
		S.anim(2.2, function(a)
			grow = math.min(1, a * 3)
			for i = 1, 6 do
				if crown[i].Parent and u.root then
					local ang = i / 6 * math.pi * 2
					local j = math.sin(a * 80 + i) * 0.08
					crown[i].Size = Vector3.new(0.3, 0.2 + 1.1 * grow, 0.5)
					crown[i].CFrame = u.root.CFrame * CFrame.new(math.cos(ang) * 0.7 + j, 2.6 + 0.55 * grow, math.sin(ang) * 0.7) * CFrame.Angles(0, -ang + math.pi / 2, 0)
				end
			end
		end, function()
			for i = 1, 6 do
				S.remove(crown[i])
			end
		end)
		S.say(u.model, "AHIA! MAL DI TESTA!", ice, 1.1)
		S.show("tint", u, { c = ice, dur = 1.5 })
		-- 0,3 s: le crepe a stella, una verso il nemico (centro e direzioni bloccati)
		G.after(0.3, function()
			if not (u.alive and u.root) then
				return
			end
			local center = S.ground(G.pos(u))
			local e = S.enemy(u, 40)
			local d0 = e and G.flatDir(center, G.pos(e)) or S.dir(u, ps.aim)
			local base = math.atan2(d0.Z, d0.X)
			local ends, cracks = {}, {}
			for i = 1, 6 do
				local ang = base + (i - 1) * math.pi / 3
				local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
				ends[i] = { center + dir * 1.5, center + dir * L, dir }
				local cr = S.part({ size = Vector3.new(0.5, 0.06, 0.1), color = ice, neon = true, transp = 0.3, life = 1.7 })
				cracks[i] = cr
				S.anim(0.5, function(a)
					if cr.Parent then
						local len = math.max(0.1, (L - 1.5) * a)
						cr.Size = Vector3.new(0.5, 0.06, len)
						cr.CFrame = CFrame.lookAt(center + dir * (1.5 + len / 2) + UP * 0.08, center + dir * L + UP * 0.08)
					end
				end)
				S.warn(center + dir * (L * 0.6), 2.2, 0.75, ice)
			end
			S.warn(center, 3, 0.75, ice)
			S.say(center + UP * 2, "CRRR...", ice, 0.7)
			G.after(0.75, function()
				if not u.alive then
					return
				end
				S.show("label", center + UP * 5, { tx = "CRACK!", c = ice, size = 1.4 })
				S.shake(center, 1)
				local seen = {}
				for i = 1, 6 do
					local a, b, dir = ends[i][1], ends[i][2], ends[i][3]
					-- due punte per crepa, color sciroppo in cima
					for j = 1, 2 do
						local p = center + dir * (L * (0.35 + j * 0.27))
						local sp = S.part({ shape = "Wedge", size = Vector3.new(1.2, 0.2, 1.6), cf = S.face(p, dir), color = (j == 2) and syrup or ice, mat = "Ice", transp = 0.15, life = 1.4 })
						S.anim(0.15, function(t)
							if sp.Parent then
								sp.Size = Vector3.new(1.2, 0.2 + 3.2 * t, 1.6)
								sp.CFrame = S.face(p + UP * (sp.Size.Y / 2), dir)
							end
						end)
						G.after(1, function()
							if sp.Parent then
								S.fade(sp, 0.35)
							end
						end)
					end
					S.sweep(u, a + UP * 1.5, b + UP * 1.5, 2.2, 8 * k, { knock = 20, up = 8, freeze = 1, fx = item.fx, bag = bag }, seen)
				end
				S.show("sparkle", center + UP * 2, { c = ice, n = 14, r = L * 0.5 })
			end, "granita crack")
		end, "granita crepe")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			freeze(ps, item)
		end,
	}
end
