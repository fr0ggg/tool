-- PILA DI LIBRI (stella M, build): la torre di libri traballante che lancia pagine resta. In piu' ai due lati
-- del nemico compaiono due pesanti FERMALIBRI di marmo col pomello d'oro: "IN ORDINE!". Scivolano verso di lui
-- lungo due strisce luminose (l'avviso) e lo stringono in mezzo come un libro sullo scaffale, con i libroni
-- accanto: "ORDINATO!". Un attimo dopo la molla dello scaffale scatta e i fermalibri si spalancano: "TOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(200, 50, 50), Color3.fromRGB(50, 90, 200), Color3.fromRGB(60, 160, 80), Color3.fromRGB(230, 170, 40) }
	local GOLD = Color3.fromRGB(240, 200, 80)
	local MARBLE = Color3.fromRGB(225, 220, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GOLD)
			local cM = item.colors[3] or MARBLE
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				-- due fermalibri a L: base, lastra in piedi, pomello d'oro
				local ends = {}
				for i = 1, 2 do
					local sg = (i == 1) and 1 or -1
					ends[i] = {
						sg = sg,
						off = 9,
						parts = {
							S.part({ size = Vector3.new(2.6, 0.5, 3.4), color = cM, mat = "Marble", life = L }),
							S.part({ size = Vector3.new(0.6, 5, 3.4), color = cM, mat = "Marble", life = L }),
							S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Metal", life = L }),
						},
					}
					local a = P + side * 9 * sg
					S.part({ size = Vector3.new(0.6, 0.1, 8), color = c, neon = true, transp = 0.5, cf = CFrame.lookAt((a + P) / 2 + UP * 0.07 + d * 1.6, P + UP * 0.07 + d * 1.6), life = 1.2 })
					S.part({ size = Vector3.new(0.6, 0.1, 8), color = c, neon = true, transp = 0.5, cf = CFrame.lookAt((a + P) / 2 + UP * 0.07 - d * 1.6, P + UP * 0.07 - d * 1.6), life = 1.2 })
				end
				S.loop(function()
					if not ends[1].parts[1].Parent then
						return false
					end
					for i = 1, 2 do
						local en = ends[i]
						local at = P + side * en.off * en.sg
						local cf = CFrame.lookAt(at, at - side * en.sg)
						en.parts[1].CFrame = cf * CFrame.new(0, 0.25, 0.9)
						en.parts[2].CFrame = cf * CFrame.new(0, 2.5, 0)
						en.parts[3].CFrame = cf * CFrame.new(0, 5.4, 0)
					end
					return true
				end, L)
				S.say(P + UP * 7, "IN ORDINE!", c, 0.7)
				S.warn(P, 3, 0.8, c)
				-- scivolano verso il nemico e lo stringono
				S.anim(0.75, function(a)
					local off = 9 - 7.4 * (a * a)
					ends[1].off = off
					ends[2].off = off
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "ORDINATO!", c = GOLD, size = 1.2 })
					S.shake(P, 0.5)
					S.hit(u, P, 3, 9 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					-- i libroni dello scaffale spuntano accanto
					for i = 1, 4 do
						local sg = (i <= 2) and 1 or -1
						local off = (i % 2 == 1) and 2.4 or 3.4
						local book = S.part({ size = Vector3.new(0.9, 4.2, 3), color = COLS[i], life = 1.6 })
						local at = P + side * off * sg
						S.anim(0.2, function(a)
							if book.Parent then
								book.CFrame = CFrame.lookAt(at + UP * (2.1 * a - 2.2 * (1 - a)), at + UP * (2.1 * a) + d)
							end
						end)
						G.after(1.3, function()
							S.fade(book, 0.2)
						end, "pila libro")
					end
					S.warn(P, 4, 0.75, c)
				end)
				G.after(1.65, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- la molla scatta: i fermalibri si spalancano
					S.show("label", P + UP * 7, { tx = "TOING!", c = c, size = 1.3 })
					S.show("ring", P + UP, { c = c, r = 4, n = 2 })
					S.hit(u, P, 4, 5 * k, { knock = 22, up = 14, fx = item.fx, bag = rec })
					S.anim(0.3, function(a)
						local off = 1.6 + 6 * S.ease.out(a)
						ends[1].off = off
						ends[2].off = off
					end, function()
						for i = 1, 2 do
							for j = 1, 3 do
								S.fade(ends[i].parts[j], 0.4)
							end
						end
					end)
				end, "pila apre")
			end, "pila di libri")
		end,
	}
end
