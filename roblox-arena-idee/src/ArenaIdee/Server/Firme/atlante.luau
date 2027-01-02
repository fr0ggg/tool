-- ATLANTE (stella K, strike): il gorgo dell'oceano che risucchia i nemici al centro resta. In piu' sotto
-- il nemico si stende la pagina delle MONTAGNE, con le curve di livello colorate (il cerchio e'
-- l'avviso): "CURVE DI LIVELLO!". Gli anelli salgono uno sopra l'altro come gradini e la cima lo spara in
-- aria: "VETTA!", con tanto di bandierina piantata in punta. Poi tutto torna piatto di colpo, "PIANURA!",
-- e l'onda d'urto spinge via chi e' rimasto vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	-- i colori delle carte fisiche: dal verde della pianura al bianco della neve
	local RINGS = {
		Color3.fromRGB(110, 180, 90), Color3.fromRGB(230, 210, 110), Color3.fromRGB(200, 140, 70),
		Color3.fromRGB(140, 90, 55), Color3.fromRGB(250, 250, 255),
	}
	local RADII = { 5.2, 4.1, 3.0, 2.0, 1.1 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or Color3.fromRGB(60, 120, 220)
			local c = G.fxColor(item.fx, Color3.fromRGB(230, 170, 70))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.3
				local sea = S.part({ size = Vector3.new(12, 0.15, 12), color = cS, cf = CFrame.new(P + UP * 0.08), transp = 0.2, life = L })
				local rings = {}
				local st = { h = {}, flag = 0 }
				for i = 1, #RADII do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, RADII[i] * 2, RADII[i] * 2), color = RINGS[i], mat = "Ground", life = L })
					st.h[i] = 0.2
				end
				local pole = S.part({ size = Vector3.new(0.2, 2.2, 0.2), color = Color3.fromRGB(90, 70, 50), transp = 1, life = L })
				local flag = S.part({ size = Vector3.new(0.1, 0.8, 1.2), color = Color3.fromRGB(230, 50, 50), transp = 1, life = L })
				S.loop(function(dt, t)
					if not sea.Parent then
						return false
					end
					local y = 0.1
					for i = 1, #rings do
						-- ogni gradino poggia sul precedente
						rings[i].Size = Vector3.new(st.h[i], RADII[i] * 2, RADII[i] * 2)
						rings[i].CFrame = CFrame.new(P + UP * (y + st.h[i] / 2)) * FLAT
						y = y + st.h[i]
					end
					pole.CFrame = CFrame.new(P + UP * (y + 1.1 * st.flag))
					flag.CFrame = CFrame.new(P + UP * (y + 1.7 * st.flag) + Vector3.new(0, 0, 0.6)) * CFrame.Angles(0, math.sin(t * 8) * 0.3, 0)
					return S.alive(rec)
				end, L)
				S.warn(P, 5, 1.2, c)
				S.show("label", P + UP * 5, { tx = "CURVE DI LIVELLO!", c = c, size = 0.9 })
				for i = 1, #RADII do
					G.after(0.2 + (i - 1) * 0.18, function()
						S.anim(0.18, function(a)
							st.h[i] = 0.2 + 1 * S.ease.back(a)
						end)
					end, "atlante gradino")
				end
				S.seq({
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- la cima scatta in su
						S.anim(0.12, function(a)
							st.h[5] = 1.2 + 2.2 * a
						end)
						pole.Transparency = 0
						flag.Transparency = 0
						S.anim(0.25, function(a)
							st.flag = a
						end)
						S.show("label", P + UP * 9, { tx = "VETTA!", c = Color3.fromRGB(250, 250, 255), size = 1.2 })
						S.hit(u, P, 3.2, 7 * k, { knock = 6, up = 32, fx = item.fx, bag = rec })
						S.warn(P, 5.5, 0.65, c)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- tutto torna piatto
						local h0 = {}
						for i = 1, #RADII do
							h0[i] = st.h[i]
						end
						S.anim(0.12, function(a)
							for i = 1, #RADII do
								st.h[i] = h0[i] + (0.2 - h0[i]) * a
							end
						end)
						S.show("label", P + UP * 6, { tx = "PIANURA!", c = RINGS[1], size = 1.1 })
						S.fx("quake", { pos = P, r = 6 })
						S.show("ring", P, { c = RINGS[1], r = 6 })
						S.hit(u, P, 5.5, 4 * k, { knock = 24, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.fade(sea, 0.5)
						S.fade(pole, 0.3)
						S.fade(flag, 0.3)
						for i = 1, #rings do
							S.fade(rings[i], 0.5)
						end
					end },
				})
			end, "atlante")
		end,
	}
end
