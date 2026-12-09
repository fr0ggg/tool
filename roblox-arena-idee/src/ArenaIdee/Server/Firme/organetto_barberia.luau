-- ORGANETTO DI BARBERIA (stella M, summon): la scimmietta salta sul nemico e lo tiene come sempre. In piu'
-- accanto a te spunta l'organetto sul carretto: la manovella gira da sola, "UMPA-PA! UMPA-PA!", e sopra il
-- nemico compare un grande CAPPELLO A CILINDRO rovesciato: "UNA CARAMELLA?". Dall'organetto volano dentro
-- tre caramelle incartate, "PLOP! PLOP! PLOP!", e il cappello si fa sempre piu' pesante (cerchio d'avviso).
-- Poi fa una capriola e gli cala in testa: "TUMP!", buio e stordito; si rialza tra le caramelle: "GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 90, 50)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local HAT = Color3.fromRGB(35, 30, 40)
	local SWEETS = { Color3.fromRGB(255, 120, 180), Color3.fromRGB(120, 210, 255), Color3.fromRGB(150, 230, 110) }

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cR = item.colors[2] or Color3.fromRGB(200, 40, 40)
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local O = A + side * 3 + d * 1
				local T = 3.6
				local ob = CFrame.lookAt(O + UP * 1.8, O + UP * 1.8 + d)
				local box = S.part({ size = Vector3.new(2.4, 2, 1.6), color = cR, cf = ob, life = T })
				local panel = S.part({ size = Vector3.new(1.8, 1.2, 0.1), color = GOLD, cf = ob * CFrame.new(0, 0.1, -0.82), life = T })
				local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = WOOD, cf = ob * CFrame.new(1.3, -1.1, 0), life = T })
				local crank = S.part({ size = Vector3.new(0.2, 1, 0.2), color = GOLD, mat = "Metal", life = T })
				local pipes = {}
				for i = 1, 3 do
					pipes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.8 + i * 0.3, 0.35, 0.35), color = GOLD, mat = "Metal", life = T })
				end
				local crown = S.part({ shape = "Cylinder", size = Vector3.new(3, 3, 3), color = HAT, life = T })
				local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 4.8, 4.8), color = HAT, life = T })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.1, 3.1), color = cR, life = T })
				local st = { y = 9.5, flip = math.pi, swing = 0, toot = 0 }
				S.loop(function(dt, t)
					if not crown.Parent then
						return false
					end
					crank.CFrame = ob * CFrame.new(-1.3, 0.2, 0) * CFrame.Angles(t * 8, 0, 0) * CFrame.new(0, 0.4, 0)
					for i = 1, 3 do
						local h = 0.8 + i * 0.3 + math.max(0, math.sin(t * 10 + i * 2)) * 0.3 * st.toot
						pipes[i].CFrame = ob * CFrame.new((i - 2) * 0.6, 1 + h / 2, 0.2) * CFrame.Angles(0, 0, math.pi / 2)
						pipes[i].Size = Vector3.new(h, 0.35, 0.35)
					end
					local hf = CFrame.new(P + UP * st.y) * CFrame.Angles(st.flip + math.sin(t * 5) * 0.12 * st.swing, 0, 0)
					brim.CFrame = hf * CFrame.Angles(0, 0, math.pi / 2)
					crown.CFrame = hf * CFrame.new(0, 1.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
					band.CFrame = hf * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					return t < T
				end, T)
				S.fx("spawn", { c = GOLD, pos = O, r = 2.5 })
				st.toot = 1
				st.swing = 1
				S.say(box, "UMPA-PA! UMPA-PA!", GOLD, 0.9)
				S.show("glyphs", O + UP * 3.5, { tx = "♪♫", c = GOLD, c2 = cR, n = 5, mode = "rise" })
				G.after(0.25, function()
					S.say(P + UP * 11, "UNA CARAMELLA?", GOLD, 0.8)
				end, "organetto caramella")
				for i = 1, 3 do
					G.after(0.3 + i * 0.25, function()
						if not crown.Parent then
							return
						end
						local sw = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 0.7), color = SWEETS[i], life = 0.6 })
						S.fly(sw, O + UP * 3.5, P + UP * (st.y - 1), 0.35, 5, function()
							S.remove(sw)
							S.show("label", P + UP * (st.y + 1), { tx = "PLOP!", c = SWEETS[i], size = 0.7 })
							st.y = st.y - 0.7
						end, 2)
					end, "organetto dolcetto")
				end
				S.seq({
					{ 0.9, function()
						S.warn(P, 3.8, 0.95, c)
					end },
					{ 1.4, function()
						st.swing = 0
						local y0 = st.y
						S.anim(0.4, function(a)
							st.flip = math.pi * (1 - a)
							st.y = y0 - (y0 - 0.1) * a * a
						end, function()
							st.flip = 0
							st.y = 0.1
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TUMP!", c = c, size = 1.3 })
							S.fx("thud", { pos = P, r = 3.8 })
							S.shake(P, 0.6)
							S.hit(u, P, 3.8, 9 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
							S.say(crown, "BUIO!", Color3.fromRGB(240, 240, 240), 0.6)
						end)
					end },
					{ 2.55, function()
						S.anim(0.35, function(a)
							st.y = 0.1 + 5 * S.ease.out(a)
							st.flip = -0.5 * a
						end)
						S.show("props", P + UP * 1.5, { mode = "ball", c = SWEETS[1], n = 8, size = 0.5 })
						S.show("confetti", P + UP * 2, { c = SWEETS[2], c2 = SWEETS[3], n = 12 })
						S.say(box, "GRAZIE!", GOLD, 0.7)
						st.toot = 0
						if rec.units and rec.units[1] and rec.units[1].model then
							S.say(rec.units[1].model, "APPLAUSI!", cR, 0.6)
						end
					end },
					{ 3.05, function()
						for _, p in ipairs({ box, panel, wheel, crank, pipes[1], pipes[2], pipes[3], crown, brim, band }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "organetto")
		end,
	}
end
