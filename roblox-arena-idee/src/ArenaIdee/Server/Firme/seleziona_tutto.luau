-- SELEZIONA TUTTO (stella O, strike): i cinque cerchi che seguono i nemici restano. In piu' il nemico
-- viene evidenziato in azzurro come un testo selezionato, "SELEZIONATO!", e sopra di lui compare la
-- barra degli strumenti con tre tasti. Si accendono uno alla volta (ogni volta il cerchio avvisa):
-- "GRASSETTO!" (un blocco pesante gli cade addosso e lo rallenta), "CORSIVO!" (una stanga storta lo
-- spazza di lato) e "SOTTOLINEATO!" (una riga luminosa sotto i piedi lo fa saltare in aria).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 25, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or Color3.fromRGB(90, 170, 255)
			local cB = item.colors[2] or Color3.fromRGB(40, 70, 220)
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = 3.2
				local box = S.part({ size = Vector3.new(5, 6, 5), color = cS, transp = 0.65, cf = S.face(P + UP * 3, d), life = T })
				local btns = {}
				local names = { "G", "C", "S" }
				for i = 1, 3 do
					btns[i] = S.part({ size = Vector3.new(1.6, 1.6, 0.3), color = Color3.fromRGB(235, 235, 240), cf = S.face(P + UP * 9 + side * (i - 2) * 2, -d), life = T })
					S.say(btns[i], names[i], INK, 2.2)
				end
				S.say(P + UP * 11.5, "SELEZIONATO!", cS, 0.7)
				local function press(i)
					btns[i].Color = cS
					btns[i].Material = Enum.Material.Neon
				end
				local function Q()
					return S.ground((e and e.alive) and G.pos(e) or P)
				end
				-- GRASSETTO: il blocco pesante
				local P1
				S.seq({
					{ 0.15, function()
						if not S.alive(rec) then
							return
						end
						press(1)
						P1 = Q()
						S.warn(P1, 3.5, 0.65, c)
						local blk = S.part({ size = Vector3.new(3.6, 3.6, 3.6), color = INK, cf = CFrame.new(P1 + UP * 18), life = 1.4 })
						S.fly(blk, P1 + UP * 18, P1 + UP * 1.8, 0.65, 0)
						S.fade(blk, 1.4)
					end },
					{ 0.8, function()
						if not (S.alive(rec) and u.alive and P1) then
							return
						end
						S.show("label", P1 + UP * 6, { tx = "GRASSETTO!", c = INK, size = 1.2 })
						S.fx("thud", { pos = P1, r = 3.5 })
						S.hit(u, P1, 3.5, 4 * k, { knock = 3, slow = 1.5, fx = item.fx, bag = rec })
					end },
				})
				-- CORSIVO: la stanga storta spazza di lato
				local P2
				S.seq({
					{ 0.85, function()
						if not S.alive(rec) then
							return
						end
						press(2)
						P2 = Q()
						S.warn(P2, 3.5, 0.6, c)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive and P2) then
							return
						end
						S.show("label", P2 + UP * 6, { tx = "CORSIVO!", c = cB, size = 1.1 })
						local slash = S.part({ size = Vector3.new(0.8, 7, 0.8), color = cB, neon = true, life = 0.6 })
						local a0, a1 = P2 - side * 6, P2 + side * 6
						local seen = {}
						local last = a0
						S.anim(0.25, function(a)
							local p = a0:Lerp(a1, a)
							slash.CFrame = S.face(p + UP * 3.5, d) * CFrame.Angles(0, 0, -0.35)
							S.sweep(u, last + UP, p + UP, 1.8, 4 * k, { knock = 16, fx = item.fx, bag = rec }, seen)
							last = p
						end)
						S.fade(slash, 0.6)
					end },
				})
				-- SOTTOLINEATO: la riga sotto i piedi
				local P3
				S.seq({
					{ 1.5, function()
						if not S.alive(rec) then
							return
						end
						press(3)
						P3 = Q()
						S.warn(P3, 3.5, 0.6, c)
						S.part({ size = Vector3.new(0.8, 0.2, 6), color = cS, neon = true, cf = S.face(P3 + UP * 0.1 - d * 0.5, side), life = 0.9 })
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive and P3) then
							return
						end
						S.show("label", P3 + UP * 6.5, { tx = "SOTTOLINEATO!", c = cS, size = 1.2 })
						S.fx("spikes", { c = cS, pos = P3, r = 3 })
						S.hit(u, P3, 3.5, 6 * k, { knock = 6, up = 20, fx = item.fx, bag = rec })
					end },
					{ 2.5, function()
						S.say(P + UP * 11.5, "DESELEZIONA", cS, 0.5)
						S.fade(box, 0.4)
						for i = 1, 3 do
							S.fade(btns[i], 0.4)
						end
					end },
				})
			end, "seleziona tutto")
		end,
	}
end
