-- CESTO DELLA BIANCHERIA (stella N, build): il cesto rovesciato che intrappola tra i panni resta. In piu'
-- dietro al nemico spunta un secondo cesto che fa da CANESTRO: "TIRA!". Tre calzini appallottolati partono ad
-- arco, rimbalzano sul nemico come sul tabellone, "SPONDA!", e finiscono dentro: "CANESTRO!" (cerchi d'avviso).
-- Alla fine il cesto si emoziona, fa un gran salto e atterra accanto a lui con una schiacciata: "SCHIACCIATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WICKER = Color3.fromRGB(215, 185, 135)
	local SOCKS = { Color3.fromRGB(230, 70, 70), Color3.fromRGB(250, 250, 250), Color3.fromRGB(70, 100, 170) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or WICKER
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + d * 6
				local A = S.ground(P - d * 9) + UP * 2
				local L = 3.6
				local basket = S.prop("container", "basket", { cB, item.colors[2] or Color3.new(1, 1, 1) }, 3)
				S.remove(basket, L)
				local bst = { pos = B, h = -3 }
				local function placeBasket()
					if basket.Parent then
						S.place(basket, S.face(bst.pos + UP * bst.h, -d))
					end
				end
				placeBasket()
				S.anim(0.25, function(a)
					bst.h = -3 * (1 - S.ease.back(a))
					placeBasket()
				end)
				S.say(B + UP * 5, "TIRA!", cB, 0.7)
				S.warn(P, 3, 0.9, c)
				-- tre calzini appallottolati: arco fino al nemico, sponda e dentro il cesto
				for i = 1, 3 do
					G.after(0.35 + (i - 1) * 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if i > 1 then
							S.warn(P, 2.6, 0.55, c)
						end
						local ball = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SOCKS[i], mat = "Fabric", life = 1.2 })
						local band = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.35, 1.35), color = SOCKS[(i % 3) + 1], mat = "Fabric", life = 1.2 })
						local function both(p)
							ball.CFrame = CFrame.new(p)
							band.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
						end
						local hitAt = P + UP * 3
						S.anim(0.55, function(a)
							both(A:Lerp(hitAt, a) + UP * (6 * 4 * a * (1 - a)))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", hitAt + UP * 2, { tx = "SPONDA!", c = SOCKS[i], size = 0.8 })
							S.hit(u, P, 2.8, 3 * k, { knock = 4, fx = item.fx, bag = rec })
							local top = B + UP * 3
							S.anim(0.4, function(a)
								both(hitAt:Lerp(top, a) + UP * (3 * 4 * a * (1 - a)))
							end, function()
								S.remove(ball)
								S.remove(band)
								S.show("label", top + UP * 2, { tx = "CANESTRO!", c = cB, size = 0.9 })
								S.fx("pop", { c = SOCKS[i], pos = top, r = 1.5 })
							end)
						end)
					end, "cesto calzino")
				end
				-- la schiacciata: il cesto salta e atterra accanto al nemico
				local D = P + side * 2.5
				G.after(2.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(B + UP * 5, "SCHIACCIATA!", c, 0.7)
					S.warn(D, 5, 0.7, c)
					local from = bst.pos
					S.anim(0.7, function(a)
						bst.pos = from:Lerp(D, a)
						bst.h = 9 * 4 * a * (1 - a)
						placeBasket()
					end, function()
						bst.h = 0
						placeBasket()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("quake", { pos = D, r = 5 })
						S.shake(D, 0.5)
						S.show("label", D + UP * 6, { tx = "BOOM DI BUCATO!", c = cB, size = 1.1 })
						S.hit(u, D, 5, 8 * k, { knock = 28, up = 12, stun = 0.3, fx = item.fx, bag = rec })
					end)
				end, "cesto schiacciata")
			end, "cesto")
		end,
	}
end
