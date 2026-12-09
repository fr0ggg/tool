-- BEAUTY CASE (stella S, trap): le chiazze di shampoo che fanno scivolare restano. In piu' davanti al nemico
-- atterra il beauty case, si apre con un "ZZZIP!" e ne salta fuori un TUBETTO DI DENTIFRICIO gigante che si
-- strizza da solo dal fondo: "SPREMI!". Ne esce una lunghissima striscia alla menta, bianca e azzurra, che
-- corre sotto i piedi del nemico (il cerchio avvisa): "SCIVOLO DI MENTA!", lui ci scivola sopra fino in
-- fondo, dove lo aspetta un batuffolo di cotone enorme: "POF!". "TUTTO IN ORDINE!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CASE = Color3.fromRGB(250, 160, 200)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local MINT = Color3.fromRGB(110, 210, 230)
	local TUBE = Color3.fromRGB(235, 240, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cC = item.colors[1] or CASE
				local cW = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, MINT)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local A = P - d * 6
				local B = P + d * 6
				local L = 3.4
				local CB = S.face(A - d * 1.5 + UP * 1, d)
				local box = S.part({ size = Vector3.new(4, 2, 2.6), color = cC, mat = "Fabric", life = L, cf = CB + UP * 10 })
				local lid = S.part({ size = Vector3.new(4, 0.4, 2.6), color = cW, mat = "Fabric", life = L })
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.3, 1.3), color = TUBE, life = L, transp = 1 })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.8, 0.8), color = MINT, life = L, transp = 1 })
				local paste = S.part({ size = Vector3.new(1.4, 0.35, 0.2), color = cW, life = L, transp = 1 })
				local stripe = S.part({ size = Vector3.new(0.5, 0.4, 0.2), color = MINT, life = L, transp = 1 })
				local plate = S.part({ size = Vector3.new(3, 0.3, 3), color = cW, transp = 1, life = L })
				local cotton = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
				-- y = caduta del beauty case, open = coperchio, sq = strizzata, len = striscia, ride = scivolata, puff = cotone
				local st = { y = 10, open = 0, out = 0, sq = 0, len = 0, ride = 0, puff = 0 }
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					box.CFrame = CB + UP * st.y
					lid.CFrame = CB * CFrame.new(0, 1 + st.y, 1.3) * CFrame.Angles(st.open * 1.8, 0, 0) * CFrame.new(0, 0.2, -1.3)
					-- il tubetto: esce dal beauty case e si stende verso il nemico, si accorcia mentre si strizza
					local tl = 3 * (1 - 0.6 * st.sq)
					local tc = A - d * (tl / 2 + 1.5 * (1 - st.out)) + UP * (0.7 + 2.5 * math.sin(st.out * math.pi))
					tube.Size = Vector3.new(tl, 1.3 * (1 - 0.3 * st.sq), 1.3 + 0.4 * st.sq)
					tube.CFrame = S.face(tc, d) * CFrame.Angles(0, math.pi / 2, 0)
					cap.CFrame = S.face(tc + d * (tl / 2 + 0.2), d) * CFrame.Angles(0, math.pi / 2, 0)
					if st.len > 0.05 then
						local mid = A + d * (st.len / 2) + UP * 0.2
						paste.Size = Vector3.new(1.4, 0.35, st.len)
						paste.CFrame = S.face(mid, d)
						stripe.Size = Vector3.new(0.5, 0.4, st.len)
						stripe.CFrame = S.face(mid + UP * 0.05, d)
					end
					plate.CFrame = CFrame.new(A:Lerp(B, st.ride) + UP * 0.2)
					local cs = 0.5 + 4.5 * st.puff
					cotton.Size = Vector3.new(cs, cs * 0.85, cs)
					cotton.CFrame = CFrame.new(B + d * 1.5 + UP * (cs * 0.42))
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = 10 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = A, r = 2 })
					S.show("label", box.Position + UP * 3, { tx = "ZZZIP!", c = cC, size = 0.9 })
					S.anim(0.25, function(a)
						st.open = S.ease.back(a)
					end)
				end)
				S.warn(P, 3, 0.95, c)
				S.seq({
					{ 0.45, function()
						tube.Transparency = 0
						cap.Transparency = 0
						S.anim(0.3, function(a)
							st.out = a
						end)
						S.anim(0.4, function(a)
							st.puff = S.ease.back(a)
						end)
					end },
					{ 0.75, function()
						S.fade(cap, 0.2)
						S.say(tube, "SPREMI!", MINT, 0.5)
						paste.Transparency = 0
						stripe.Transparency = 0
						S.anim(0.45, function(a)
							st.sq = a
							st.len = 12 * a
						end)
					end },
					-- la striscia arriva sotto il nemico: si scivola
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SCIVOLO DI MENTA!", c = MINT, size = 1.1 })
						S.warn(B + d * 1.5, 3.4, 0.65, c)
						local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
						st.ride = 0.5
						for i = 1, #(list or {}) do
							S.ride(list[i].u, plate, 0.6)
						end
						S.anim(0.55, function(a)
							st.ride = 0.5 + 0.5 * a * a
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = B + d * 1.5
						S.show("label", Q + UP * 6, { tx = "POF!", c = cW, size = 1.4 })
						S.show("props", Q + UP * 3, { c = Color3.new(1, 1, 1), c2 = MINT, mode = "ball", n = 10, r = 3 })
						S.anim(0.25, function(a)
							st.puff = 1 + 0.3 * math.sin(a * math.pi)
						end)
						S.hit(u, Q, 3.4, 8 * k, { knock = 20, up = 22, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						S.anim(0.2, function(a)
							st.open = 1 - a
						end)
						S.say(box, "TUTTO IN ORDINE!", cC, 0.7)
						for _, p in ipairs({ tube, paste, stripe, cotton }) do
							S.fade(p, 0.4)
						end
					end },
					{ 2.9, function()
						S.fade(box, 0.2)
						S.fade(lid, 0.2)
					end },
				})
			end, "beauty_case")
		end,
	}
end
