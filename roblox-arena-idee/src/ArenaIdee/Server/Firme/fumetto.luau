-- FUMETTO (stella R, strike): lo SBAM! della nuvoletta resta. In piu' per terra si disegna una STRISCIA A FUMETTI:
-- tre vignette in fila col bordo nero, la prima proprio sotto il nemico, ognuna con la sua didascalia gialla
-- sospesa sopra (le vignette sono l'avviso). "INTANTO...": una raffica di linee di movimento lo spinge nella
-- seconda vignetta. "POCO DOPO...": altra raffica, e finisce nella terza. "FINE!": l'ultima vignetta si stampa
-- con un lampo e lo sbalza fuori dalla pagina, mentre la striscia si chiude come un giornalino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 25, 30)
	local PAGE = Color3.fromRGB(255, 252, 240)
	local CAPTION = Color3.fromRGB(255, 225, 70)
	local TEXTS = { "INTANTO...", "POCO DOPO...", "FINE!" }
	local W = 6.4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or CAPTION
			local cB = item.colors[2] or Color3.fromRGB(230, 60, 50)
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local panels = {}
				for i = 1, 3 do
					local C = P + d * ((i - 1) * (W + 0.6))
					local F = CFrame.lookAt(C + UP * 0.07, C + UP * 0.07 + d)
					local pn = { C = C, F = F, parts = {} }
					pn.floor = S.part({ size = Vector3.new(W, 0.1, W), color = PAGE, cf = F, transp = 1, life = L })
					local edges = {
						{ Vector3.new(W + 0.5, 0.18, 0.4), Vector3.new(0, 0.05, -W / 2) },
						{ Vector3.new(W + 0.5, 0.18, 0.4), Vector3.new(0, 0.05, W / 2) },
						{ Vector3.new(0.4, 0.18, W + 0.5), Vector3.new(-W / 2, 0.05, 0) },
						{ Vector3.new(0.4, 0.18, W + 0.5), Vector3.new(W / 2, 0.05, 0) },
					}
					for j = 1, 4 do
						pn.parts[j] = S.part({ size = edges[j][1], color = INK, cf = F * CFrame.new(edges[j][2]), transp = 1, life = L })
					end
					pn.cap = S.part({ size = Vector3.new(3.6, 1.1, 0.15), color = cA, transp = 1, life = L })
					pn.cap.CFrame = CFrame.lookAt(C + UP * 5 + d * (W / 2 - 0.5) - side * 1.2, C + UP * 5 + d * (W / 2 - 0.5) - side * 1.2 - d)
					panels[i] = pn
				end
				local function show(i, t0)
					G.after(t0, function()
						local pn = panels[i]
						pn.floor.Transparency = 0.15
						for j = 1, 4 do
							pn.parts[j].Transparency = 0
						end
						pn.cap.Transparency = 0
						S.show("label", pn.C + UP * 6.6, { tx = TEXTS[i], c = INK, size = 0.7 })
					end, "fumetto vignetta")
				end
				show(1, 0)
				show(2, 0.12)
				show(3, 0.24)
				-- linee di movimento: cinque righe nere che arrivano da dietro il nemico
				local function speed(C)
					for j = 1, 5 do
						local off = side * ((j - 3) * 0.8) + UP * (1 + (j % 3) * 0.9)
						local ln = S.part({ size = Vector3.new(0.18, 0.18, 3.5), color = INK, life = 0.5 })
						local a0 = C - d * 9 + off
						S.fly(ln, a0, C - d * 1.5 + off, 0.18, 0, function()
							S.fade(ln, 0.2)
						end)
					end
				end
				S.warn(P, 3.2, 0.75, c)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						speed(panels[1].C)
						S.show("label", P + UP * 4.5, { tx = "SWOOSH!", c = cB, size = 0.9 })
						local list = S.targets(u.team, P, 3.2)
						for i = 1, #list do
							S.hitOne(u, list[i].u, 4 * k, { knock = 26, stun = 0.3, fx = item.fx, bag = rec })
						end
						S.warn(panels[2].C, 3.2, 0.7, c)
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						speed(panels[2].C)
						S.show("label", panels[2].C + UP * 4.5, { tx = "ZOOOM!", c = cB, size = 0.9 })
						S.line(u, P - d * 3, panels[2].C + d * 2, 3.2, 4 * k, { knock = 26, stun = 0.3, fx = item.fx, bag = rec })
						S.warn(panels[3].C, 3.4, 0.75, c)
						S.warn(P, 3.2, 0.75, c)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local C3 = panels[3].C
						S.flash(C3 + UP, Color3.new(1, 1, 1), 6)
						S.show("label", C3 + UP * 6, { tx = "FINE!", c = cB, size = 1.5 })
						S.show("confetti", C3 + UP * 2, { c = cA, c2 = cB, n = 10 })
						S.line(u, P - d * 3, C3 + d * 3, 3.4, 8 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						for i = 1, 3 do
							local pn = panels[i]
							S.fade(pn.floor, 0.4)
							S.fade(pn.cap, 0.4)
							for j = 1, 4 do
								S.fade(pn.parts[j], 0.4)
							end
						end
					end },
				})
			end, "fumetto")
		end,
	}
end
