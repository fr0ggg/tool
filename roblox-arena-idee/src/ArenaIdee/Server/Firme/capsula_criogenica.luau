-- CAPSULA CRIOGENICA (stella L, trap): le trappole che ibernano restano. In piu' accanto a te si posa una
-- capsula d'argento sdraiata col vetro aperto: "IN PISTA!". Parte come un bob su una scia di brina e
-- attraversa il nemico (la scia e il cerchio sono l'avviso), gli fa un giro di pista tutto attorno lasciando
-- un anello gelato, poi punta dritta su di lui e inchioda di traverso come un pattinatore, "SKRRRR!":
-- l'onda di polvere di brina lo investe e lo lascia surgelato: "SPRUZZO DI BRINA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 210, 225)
	local ICE = Color3.fromRGB(150, 225, 255)
	local ROT = CFrame.Angles(0, math.pi / 2, 0) -- cilindro con l'asse lungo la direzione

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or ICE
			local cS = item.colors[2] or SILVER
			local c = G.fxColor(item.fx, cI)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) + d * 4)
				local len = (P - A).Magnitude
				local L = 3.4
				local body = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.6, 2.6), color = cS, mat = "Metal", life = L })
				local lid = S.part({ size = Vector3.new(2.4, 0.3, 5.4), color = cI, mat = "Glass", transp = 0.45, life = L })
				local lampA = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cI, neon = true, life = L })
				local lampB = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cI, neon = true, life = L })
				S.part({ size = Vector3.new(3, 0.06, len), color = cI, neon = true, transp = 0.5, life = 1.3, cf = S.face((A + P) / 2 + UP * 0.06, d) })
				local st = { pos = A, d = d, ang = -0.7, spin = 0, wob = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local base = S.face(st.pos + UP * 1.4, st.d) * CFrame.Angles(0, st.spin, 0) * CFrame.new(0, math.sin(t * 50) * st.wob, 0)
					body.CFrame = base * ROT
					lid.CFrame = base * CFrame.new(1.25, 1.3, 0) * CFrame.Angles(0, 0, st.ang) * CFrame.new(-1.25, 0, 0)
					lampA.CFrame = base * CFrame.new(0, 0.6, -3)
					lampB.CFrame = base * CFrame.new(0, 0.6, 3)
					return S.alive(rec)
				end, L)
				S.say(body, "IN PISTA!", cI, 0.7)
				S.warn(P, 3.5, 1.0, c)
				local R = 5.5
				local B = P + d * R
				local seen = {}
				S.seq({
					{ 0.4, function()
						st.wob = 0.04
						local prev = A
						S.anim(0.6, function(a)
							st.pos = A:Lerp(B, a * a)
							if u.alive then
								S.sweep(u, prev, st.pos, 2.6, 5 * k, { knock = 8, slow = 1.2, fx = item.fx, bag = rec }, seen)
							end
							prev = st.pos
						end)
						S.show("label", P + UP * 5, { tx = "WHOOSH!", c = cI, size = 0.9 })
					end },
					-- un giro di pista attorno al nemico
					{ 1.0, function()
						if not S.alive(rec) then
							return
						end
						S.show("ring", P, { c = cI, r = R })
						local th0 = math.atan2(d.Z, d.X)
						S.anim(0.8, function(a)
							local th = th0 + a * math.pi * 1.5
							st.pos = P + Vector3.new(math.cos(th), 0, math.sin(th)) * R
							st.d = Vector3.new(-math.sin(th), 0, math.cos(th))
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						P = (e and e.alive) and S.ground(G.pos(e)) or P
						S.warn(P, 4, 0.75, c)
						S.say(body, "FRENO!", cI, 0.5)
					end },
					{ 1.8, function()
						if not S.alive(rec) then
							return
						end
						local p0 = st.pos
						local dd = G.flatDir(p0, P)
						if dd.Magnitude < 0.1 then
							dd = d
						end
						st.d = dd
						local stop = P - dd * 3.2
						S.anim(0.3, function(a)
							st.pos = p0:Lerp(stop, S.ease.out(a))
							st.spin = a * math.pi / 2
							st.wob = 0.12 * (1 - a)
						end)
						S.show("label", stop + UP * 5, { tx = "SKRRRR!", c = cS, size = 1.1 })
					end },
					{ 2.2, function()
						st.wob = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("cone", { c = cI, dir = st.d, from = st.pos + UP, range = 9 })
						S.show("props", P + UP * 3, { c = Color3.new(1, 1, 1), n = 14, mode = "ball", dur = 0.7 })
						S.show("label", P + UP * 7, { tx = "SPRUZZO DI BRINA!", c = cI, size = 1.2 })
						S.hit(u, P, 4, 8 * k, { knock = 16, up = 6, freeze = 1, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for _, p in ipairs({ body, lid, lampA, lampB }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "capsula_criogenica")
		end,
	}
end
