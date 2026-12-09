-- CAPSULA CRIOGENICA (stella L, trap): le trappole che ibernano restano. In piu' accanto a te si posa una
-- capsula d'argento sdraiata col vetro aperto: "IMBARCO!". Scivola come un bob su una pista di brina fino al
-- nemico (la scia e il cerchio sono l'avviso), il vetro si chiude di scatto su di lui, "CRIOSONNO!", e
-- sopra parte il conto alla rovescia della sveglia. "DRIIIN!": il vetro si spalanca e lo sbuffo di
-- vapore gelato lo spara in aria: "BUONGIORNO!".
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
				local st = { pos = A, ang = -1.9, spin = 0, wob = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local base = S.face(st.pos + UP * 1.4, d) * CFrame.Angles(0, st.spin, 0) * CFrame.new(0, math.sin(t * 50) * st.wob, 0)
					body.CFrame = base * ROT
					lid.CFrame = base * CFrame.new(1.25, 1.3, 0) * CFrame.Angles(0, 0, st.ang) * CFrame.new(-1.25, 0, 0)
					lampA.CFrame = base * CFrame.new(0, 0.6, -3)
					lampB.CFrame = base * CFrame.new(0, 0.6, 3)
					return S.alive(rec)
				end, L)
				S.say(body, "IMBARCO!", cI, 0.7)
				S.warn(P, 3.5, 1.0, c)
				S.seq({
					{ 0.4, function()
						S.anim(0.6, function(a)
							st.pos = A:Lerp(P, a * a)
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.ang = -1.9 * (1 - a)
						end)
						S.show("label", P + UP * 6, { tx = "CRIOSONNO!", c = cI, size = 1.2 })
						S.fx("poof", { c = cI, pos = P + UP * 1.5, r = 3 })
						S.hit(u, P, 3.5, 6 * k, { knock = 0, freeze = 1.2, fx = item.fx, bag = rec })
						S.show("count", P + UP * 2, { n = 3, tx = "DRIIIN!", c = cI, c2 = Color3.new(1, 1, 1), dur = 1.4 })
						S.show("glyphs", P + UP * 3, { tx = "Z", c = cI, mode = "rise", n = 5 })
						st.wob = 0.05
					end },
					{ 1.9, function()
						st.wob = 0.18
						S.warn(P, 4, 0.6, c)
					end },
					{ 2.5, function()
						st.wob = 0
						S.anim(0.15, function(a)
							st.ang = -2.4 * a
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BUONGIORNO!", c = Color3.fromRGB(255, 230, 120), size = 1.3 })
						S.fx("geyser", { c = cI, pos = P, r = 3 })
						S.hit(u, P, 4, 8 * k, { knock = 14, up = 22, fx = item.fx, bag = rec })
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
