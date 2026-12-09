-- MELA CHE CADE (stella O, strike): la mela che piomba in testa al nemico resta. In piu' accanto a lui cresce
-- un melo con tre mele appese alla stessa altezza: una piccolina, una media e una enorme, proprio sopra la sua
-- testa (i tre cerchi sono l'avviso). "CHI ARRIVA PRIMA?": l'albero si scuote e cadono tutte insieme... e
-- toccano terra nello stesso istante, "TOC! TOC! TONF!". Pesanti o leggere cadono uguali: "STESSO TEMPO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local GREEN = Color3.fromRGB(110, 200, 70)
	local LEAF = Color3.fromRGB(60, 150, 60)
	local BARK = Color3.fromRGB(120, 80, 45)
	local HANG = 11

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cV = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.3
				local T0 = P + d * 4.5
				local trunk = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.6, 1.6), color = BARK, mat = "Wood", life = L })
				local crown = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LEAF, mat = "Grass", life = L })
				-- le tre mele: piccola, enorme (sul nemico), media
				local apples = {
					{ at = P + side * 5, r = 0.6, col = cV, dmg = 3, hr = 2.5, word = "TOC!" },
					{ at = P, r = 2, col = cR, dmg = 9, hr = 3.5, word = "TONF!" },
					{ at = P - side * 5, r = 1.1, col = cR:Lerp(cV, 0.5), dmg = 3, hr = 2.5, word = "TOC!" },
				}
				for i = 1, 3 do
					local a = apples[i]
					a.p = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = a.col, life = L })
					a.s = S.part({ size = Vector3.new(0.15, 0.6, 0.15), color = BARK, life = L })
					a.y = HANG
				end
				local st = { grow = 0, ripe = 0, shake = 0 }
				S.loop(function(dt, t)
					if not trunk.Parent then
						return false
					end
					local g = st.grow
					local th = 14 * g
					trunk.Size = Vector3.new(math.max(0.2, th), 1.6, 1.6)
					trunk.CFrame = CFrame.new(T0 + UP * (th / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					local wob = Vector3.new(math.sin(t * 40), 0, math.cos(t * 37)) * st.shake * 0.5
					crown.Size = Vector3.new(15, 6, 15) * math.max(0.07, g)
					crown.CFrame = CFrame.new(P + d * 1.5 + UP * (9 + 6.5 * g) + wob)
					for i = 1, 3 do
						local a = apples[i]
						local r = a.r * st.ripe
						local w = (a.y >= HANG) and wob or Vector3.new()
						a.p.Size = Vector3.new(1, 1, 1) * math.max(0.2, 2 * r)
						a.p.CFrame = CFrame.new(a.at + UP * a.y + w)
						a.s.CFrame = CFrame.new(a.at + UP * (a.y + r + 0.2) + w)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.grow = S.ease.back(a)
				end)
				S.seq({
					{ 0.3, function()
						S.anim(0.4, function(a)
							st.ripe = S.ease.back(a)
						end)
						S.show("label", P + UP * 17, { tx = "CHI ARRIVA PRIMA?", c = cR, size = 1 })
					end },
					{ 0.45, function()
						for i = 1, 3 do
							S.warn(apples[i].at, apples[i].hr, 1.2, c)
						end
					end },
					{ 0.75, function()
						st.shake = 1
						S.say(T0 + UP * 6, "FRUSC FRUSC!", LEAF, 0.5)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						S.anim(0.45, function(a)
							for i = 1, 3 do
								apples[i].y = HANG - (HANG - apples[i].r) * a * a
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							for i = 1, 3 do
								local a = apples[i]
								S.show("label", a.at + UP * (3 + a.r * 2), { tx = a.word, c = a.col, size = 0.6 + a.r * 0.3 })
								S.hit(u, a.at, a.hr, a.dmg * k, { knock = (i == 2) and 6 or 10, stun = (i == 2) and 0.7 or nil, fx = item.fx, bag = rec })
							end
							S.fx("thud", { pos = P, r = 3.5 })
							S.show("label", P + UP * 9, { tx = "STESSO TEMPO!", c = c, size = 1.2 })
							S.anim(0.45, function(a)
								for i = 1, 3 do
									apples[i].y = apples[i].r + math.sin(a * math.pi) * (1.2 / apples[i].r)
								end
							end)
						end)
					end },
					{ 2.3, function()
						S.say(T0 + UP * 3, "VIVA LA GRAVITA'!", cV, 0.6)
						S.show("glyphs", P + UP * 4, { tx = "9,8", c = c, mode = "rise", n = 4 })
					end },
					{ 2.8, function()
						S.fade(trunk, 0.4)
						S.fade(crown, 0.4)
						for i = 1, 3 do
							S.fade(apples[i].p, 0.4)
							S.fade(apples[i].s, 0.4)
						end
					end },
				})
			end, "mela_che_cade")
		end,
	}
end
