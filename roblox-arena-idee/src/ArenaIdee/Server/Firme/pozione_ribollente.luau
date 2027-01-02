-- POZIONE RIBOLLENTE (stella L, bomb): la fiala bolle cosi' tanto che non sta ferma: saltella da sola
-- verso il nemico come un fagiolo saltatore, "BLUB! BLUB! BLUB!", lasciando pozzette viola. Arrivata ai suoi
-- piedi trema tutta (il cerchio e' l'avviso), il tappo schizza in cielo con un "POP!" e la pozione
-- trabocca in uno "SBRODOLONE!" di schiuma velenosa; due bollone rotolano ai lati e scoppiano. Infine il
-- tappo ricade giu': "TOC!", proprio in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(210, 235, 255)
	local BREW = Color3.fromRGB(160, 70, 220)
	local FOAM = Color3.fromRGB(120, 255, 120)
	local CORK = Color3.fromRGB(170, 120, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cB = item.colors[1] or BREW
			local cF = item.colors[2] or FOAM
			local c = G.fxColor(item.fx, cF)
			local nb = math.clamp(math.floor(2 * (item.count or 1) + 0.5), 1, 4)
			local L = 3.7
			local glass = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * sz, color = GLASS, transp = 0.6, life = L })
			local brew = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.5, 1.7) * sz, color = cB, neon = true, life = L })
			local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.8, 0.8) * sz, color = GLASS, transp = 0.5, life = L })
			local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7) * sz, color = CORK, life = L })
			local st = { pos = S.ground(G.pos(u) + dir * 3), wob = 0, cork = nil, sq = 1 }
			S.loop(function(dt, t)
				if not glass.Parent then
					return false
				end
				local w = math.sin(t * 40) * 0.25 * st.wob
				local cf = CFrame.new(st.pos + UP * 1.1 * sz) * CFrame.Angles(w, 0, w * 0.7)
				glass.Size = Vector3.new(2.2 / st.sq, 2.2 * st.sq, 2.2 / st.sq) * sz
				glass.CFrame = cf
				brew.CFrame = cf * CFrame.new(0, -0.2 * sz, 0)
				neck.CFrame = cf * CFrame.new(0, 1.4 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
				if not st.cork then
					cork.CFrame = cf * CFrame.new(0, 2.1 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				return true
			end, L)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = st.pos
				for n = 1, 3 do
					G.after((n - 1) * 0.33, function()
						local a0 = O:Lerp(P, (n - 1) / 3)
						local a1 = S.ground(O:Lerp(P, n / 3))
						S.anim(0.3, function(a)
							st.pos = a0:Lerp(a1, a) + UP * (3.5 * 4 * a * (1 - a))
							st.sq = 1 + 0.25 * math.sin(a * math.pi)
						end, function()
							st.sq = 0.8
							S.show("label", a1 + UP * 4, { tx = "BLUB!", c = cB, size = 0.6 + n * 0.1 })
							S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.2, 2.2), color = cB, transp = 0.3, life = 1.4,
								cf = CFrame.new(a1 + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) })
						end)
					end, "pozione salto")
				end
				S.seq({
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.sq = 1
						st.wob = 1
						S.warn(P, 4.5, 0.85, c)
						S.show("glyphs", P + UP * 4, { tx = "o", c = cF, n = 8, mode = "rise" })
						S.say(glass, "BLUB BLUB BLUB...", cB, 0.8)
					end },
					{ 1.35, function()
						st.cork = true
						S.show("label", P + UP * 5, { tx = "POP!", c = CORK, size = 1 })
						S.fly(cork, cork.Position, cork.Position + UP * 22, 0.5, 0, nil, 3)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SBRODOLONE!", c = cF, size = 1.3 })
						S.fx("geyser", { c = cF, pos = P, r = 4.5 })
						S.show("props", P + UP * 2, { c = cF, c2 = cB, n = 12, mode = "ball" })
						S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
						S.fade(glass, 0.3)
						S.fade(brew, 0.3)
						S.fade(neck, 0.3)
						for i = 1, nb do
							local a = (i / nb) * math.pi * 2 + 0.6
							local q = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5)
							local bub = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8) * sz, color = cF, transp = 0.25, life = 1.2 })
							S.warn(q, 3, 0.6, c)
							S.fly(bub, P + UP * 2, q + UP, 0.6, 3, function()
								S.remove(bub)
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.fx("pop", { c = cF, pos = q + UP, r = 3 })
								S.hit(u, q, 3, 3 * k, { knock = 10, fx = item.fx, bag = rec })
							end)
						end
					end },
					{ 2.4, function()
						if S.alive(rec) then
							S.warn(P, 2.6, 0.6, Color3.fromRGB(255, 220, 120))
							S.say(P + UP * 8, "OCCHIO AL TAPPO!", CORK, 0.6)
						end
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local top = P + UP * 24
						S.fly(cork, top, P + UP * 4, 0.35, 0, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TOC!", c = CORK, size = 1.2 })
							S.hit(u, P, 2.6, 3 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = rec })
							S.fade(cork, 0.3)
						end, 4)
					end },
				})
			end, "pozione ribollente")
		end,
	}
end
