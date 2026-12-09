-- SQUARCIO NEL VUOTO (stella T, force): lo strappo che risucchia tutto resta. In piu' il pavimento sotto il
-- nemico si scolla come l'angolo di un adesivo: "CRIIIC... SI STACCA!", e sotto c'e' il cielo stellato. Il
-- vuoto fa "SSSLURP!" e gli tira i piedi (il cerchio e' l'avviso). Ma e' gia' pieno di stelline: "TROPPO
-- PIENO!", e le sputa fuori tutte in una fontana, "PLIN PLIN PLIN!", lanciandolo in aria. Poi il pavimento
-- torna giu' e si liscia da solo con due colpetti: "TUTTO A POSTO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VOID = Color3.fromRGB(15, 10, 35)
	local FLOOR = Color3.fromRGB(200, 195, 180)
	local STAR = Color3.fromRGB(255, 240, 150)
	local NS, W = 7, 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cV = item.colors[2] or Color3.fromRGB(150, 80, 220)
				local c = G.fxColor(item.fx, cV)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				-- cerniera sul lato lontano: il lembo si alza verso di te (asse Z locale = -d)
				local H = P + d * (W / 2) + UP * 0.05
				local F = CFrame.fromMatrix(H, side, UP)
				local void = S.part({ size = Vector3.new(W, 0.1, W), cf = CFrame.new(P + UP * 0.05), color = VOID, life = L })
				local rim = S.part({ size = Vector3.new(W + 0.6, 0.08, W + 0.6), cf = CFrame.new(P + UP * 0.02), color = cV, neon = true, transp = 0.5, life = L })
				local flap = S.part({ size = Vector3.new(W, 0.25, W), color = FLOOR, life = L })
				local curl = S.part({ shape = "Cylinder", size = Vector3.new(W, 0.7, 0.7), color = FLOOR, life = L })
				local stars = {}
				for i = 1, NS do
					local an = i * 2.3
					local off = Vector3.new(math.cos(an), 0, math.sin(an)) * (1 + (i % 3) * 1.1)
					stars[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = STAR, neon = true, life = L }), off = off, y = 0.2 }
				end
				local st = { th = 0, swirl = 0, gone = false }
				S.loop(function(dt, tt)
					if st.gone or not flap.Parent then
						return false
					end
					local base = F * CFrame.Angles(-st.th, 0, 0)
					flap.CFrame = base * CFrame.new(0, 0.2, W / 2)
					curl.CFrame = base * CFrame.new(0, 0.45, W) * CFrame.Angles(0, 0, 0)
					for i = 1, NS do
						local s = stars[i]
						local tw = 0.4 + 0.3 * math.abs(math.sin(tt * 6 + i))
						s.p.Size = Vector3.new(tw, tw, tw)
						if s.y < 0.5 then
							local an = st.swirl
							local o = s.off * (1 - 0.6 * math.min(1, st.swirl / 6))
							local ro = Vector3.new(o.X * math.cos(an) - o.Z * math.sin(an), 0, o.X * math.sin(an) + o.Z * math.cos(an))
							s.p.CFrame = CFrame.new(P + ro + UP * 0.2)
						end
					end
					return true
				end, L)
				S.say(P + UP * 4, "CRIIIC... SI STACCA!", FLOOR, 0.9)
				S.warn(P, 4, 1.0, c)
				-- prima l'angolo trema, poi il lembo si scolla tutto
				S.anim(0.55, function(a)
					st.th = 0.35 * a + math.sin(a * math.pi * 6) * 0.08
				end, function()
					S.anim(0.4, function(a)
						st.th = 0.35 + 1.45 * S.ease.out(a)
					end)
				end)
				local lk = { Q = P }
				S.seq({
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SSSLURP!", c = cV, size = 1.1 })
						S.hit(u, P, 4, 5 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
						S.anim(1.0, function(a)
							st.swirl = a * 8
						end)
					end },
					{ 1.4, function()
						lk.Q = P
						if e and e.alive and (S.ground(G.pos(e)) - P).Magnitude < 4 then
							lk.Q = S.ground(G.pos(e))
						end
						S.warn(lk.Q, 4, 0.7, c)
						S.say(P + UP * 3, "TROPPO PIENO!", STAR, 0.6)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", lk.Q + UP * 8, { tx = "PLIN PLIN PLIN!", c = STAR, size = 1.3 })
						S.show("sparkle", P + UP * 3, { c = STAR, n = 16 })
						S.hit(u, lk.Q, 4, 7 * k, { knock = 8, up = 32, fx = item.fx, bag = rec })
						for i = 1, NS do
							local s = stars[i]
							s.y = 1
							local from = s.p.Position
							S.fly(s.p, from, from + s.off * 2.2 + UP * (2 + (i % 3)), 0.8, 9)
						end
					end },
					{ 2.4, function()
						S.anim(0.35, function(a)
							st.th = 1.8 * (1 - S.ease.inOut(a))
						end, function()
							-- due colpetti per lisciarlo
							S.anim(0.4, function(a)
								st.th = math.abs(math.sin(a * math.pi * 2)) * 0.08
							end)
							S.show("label", P + UP * 4, { tx = "TUTTO A POSTO", c = FLOOR, size = 0.8 })
						end)
					end },
					{ 3.15, function()
						st.gone = true
						S.fade(flap, 0.35)
						S.fade(curl, 0.35)
						S.fade(void, 0.35)
						S.fade(rim, 0.35)
						for i = 1, NS do
							S.fade(stars[i].p, 0.35)
						end
					end },
				})
			end, "squarcio nel vuoto")
		end,
	}
end
