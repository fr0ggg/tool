-- LEVA DI ARCHIMEDE (stella O, uproot): sollevi il mondo e lo tiri come sempre. In piu' sotto il nemico il
-- pavimento diventa una grossa piastrella e accanto spunta una leva sul suo fulcro: "DATEMI UNA LEVA...".
-- La leva si allunga, si allunga, "PIU' LUNGA!", poi sulla punta si posa una piumetta: "BASTA UNA PIUMA!".
-- La piastrella si alza di colpo e lancia il nemico in aria (il cerchio e' l'avviso). Mentre vola, sotto di
-- lui sale una vasca piena d'acqua, "UN BAGNO?": ci ricade dentro, "SPLAAASH!", e l'acqua trabocca tutta
-- intorno in un'onda che spinge via. E dalla leva, felice: "EUREKA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 115, 65)
	local DARK = Color3.fromRGB(70, 70, 80)
	local STONE = Color3.fromRGB(150, 150, 160)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local WATER = Color3.fromRGB(90, 180, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local cT = item.colors[2] or STONE
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local F = P + d * 3.5 -- cerniera della piastrella (lato lontano)
				local Fu = P - d * 5.5 -- fulcro
				local Ft = Fu + UP * 1.3
				local tile = S.part({ size = Vector3.new(7, 0.6, 7), color = cT, mat = "Slate", life = L })
				local w1 = S.part({ shape = "Wedge", size = Vector3.new(2, 1.3, 0.9), color = DARK, cf = CFrame.lookAt(Fu + d * 0.45 + UP * 0.65, Fu + d * 2 + UP * 0.65), life = L })
				local w2 = S.part({ shape = "Wedge", size = Vector3.new(2, 1.3, 0.9), color = DARK, cf = CFrame.lookAt(Fu - d * 0.45 + UP * 0.65, Fu - d * 2 + UP * 0.65), life = L })
				local lever = S.part({ size = Vector3.new(1, 0.4, 4), color = WOOD, mat = "Wood", life = L })
				local feather = S.part({ size = Vector3.new(0.12, 0.35, 1.6), color = WHITE, life = L })
				local tub = S.part({ size = Vector3.new(5.5, 2.2, 3.6), color = Color3.fromRGB(245, 245, 250), mat = "SmoothPlastic", life = L, transp = 1 })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.2, 3.2), color = WATER, life = L, transp = 1 })
				local st = { th = 0, al = 0.32, long = 3, fy = 12, sway = 0, tub = P - UP * 3 }
				S.loop(function(dt, t)
					if not tile.Parent then
						return false
					end
					tile.CFrame = CFrame.lookAt(F, F + d) * CFrame.Angles(-st.th, 0, 0) * CFrame.new(0, 0.3, 3.5)
					local lg = -d * math.cos(st.al) + UP * math.sin(st.al)
					local ctr = Ft + lg * ((st.long - 2) / 2)
					lever.Size = Vector3.new(1, 0.4, st.long + 2)
					lever.CFrame = CFrame.lookAt(ctr, ctr + lg)
					tub.CFrame = CFrame.lookAt(st.tub + UP * 1.1, st.tub + UP * 1.1 + d) * CFrame.Angles(0, math.pi / 2, 0)
					water.CFrame = CFrame.new(st.tub + UP * 2.25) * CFrame.Angles(0, 0, math.pi / 2)
					local tipEnd = Ft + lg * st.long
					feather.CFrame = CFrame.new(tipEnd + UP * (0.4 + st.fy) + d * math.sin(t * 5) * st.sway) * CFrame.lookAt(Vector3.new(), d) * CFrame.Angles(0, 0, math.sin(t * 5) * 0.6 * st.sway)
					return S.alive(rec)
				end, L)
				S.say(Ft + UP * 3, "DATEMI UNA LEVA...", WOOD, 0.9)
				S.warn(P, 3.8, 1.5, c)
				S.seq({
					{ 0.3, function()
						S.show("label", Ft + UP * 5, { tx = "PIU' LUNGA!", c = WOOD, size = 0.8 })
						S.anim(0.6, function(a)
							st.long = 3 + 13 * S.ease.back(a)
						end)
					end },
					{ 0.6, function()
						st.sway = 1
						S.anim(0.9, function(a)
							st.fy = 12 * (1 - a)
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.sway = 0
						S.say(feather, "BASTA UNA PIUMA!", WHITE, 0.6)
						S.anim(0.12, function(a)
							st.al = 0.32 - 0.62 * a
						end)
						S.anim(0.2, function(a)
							st.th = 1.9 * S.ease.out(a)
						end)
					end },
					{ 1.62, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "HOP!", c = c, size = 1 })
						S.hit(u, P, 3.8, 6 * k, { knock = 8, up = 24, fx = item.fx, bag = rec })
					end },
					{ 1.85, function()
						-- la piastrella torna giu' e al suo posto sale una vasca piena d'acqua
						S.anim(0.3, function(a)
							st.th = 1.9 * (1 - a)
						end)
						S.warn(P, 4.5, 0.8, WATER)
						local T0 = P - UP * 2.4
						S.anim(0.35, function(a)
							st.tub = T0 + UP * 2.4 * S.ease.back(a)
						end)
						tub.Transparency = 0
						water.Transparency = 0.2
						S.say(P + UP * 5, "UN BAGNO?", WATER, 0.6)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = WATER, size = 1.4 })
						S.show("ring", P + UP * 0.3, { c = WATER, r = 5, n = 3 })
						S.show("props", P + UP * 2, { mode = "ball", c = WATER, n = 10, size = 0.4 })
						S.fx("geyser", { c = WATER, pos = P, r = 3 })
						S.hit(u, P, 4.5, 9 * k, { knock = 22, up = 6, slow = 1.5, fx = item.fx, bag = rec })
						water.Size = Vector3.new(0.3, 9, 9)
					end },
					{ 2.95, function()
						S.show("label", Ft + UP * 4, { tx = "EUREKA!", c = Color3.fromRGB(255, 220, 80), size = 1.2 })
						S.show("sparkle", Ft + UP * 2, { c = c, n = 8 })
					end },
					{ 3.2, function()
						S.fade(tile, 0.35)
						S.fade(lever, 0.35)
						S.fade(w1, 0.35)
						S.fade(w2, 0.35)
						S.fade(feather, 0.35)
						S.fade(tub, 0.35)
						S.fade(water, 0.35)
					end },
				})
			end, "leva_archimede")
		end,
	}
end
