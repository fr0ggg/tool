-- HARD DISK (stella O, throw): il disco che rotola a settemila giri resta. In piu' sopra il nemico scende il
-- PIATTO lucido di un disco gigante, che gira con la sua testina che fa "TIC TIC TIC", e attorno a lui da
-- terra spuntano blocchetti di dati sparpagliati, rossi, blu e gialli: "FRAMMENTATO!" (il cerchio avvisa).
-- Poi "RIORDINO...": i blocchetti scivolano al centro uno dopo l'altro e si impilano in una torre bella
-- ordinata proprio sul nemico: "DEFRAMMENTATO!". La torre salta in aria e il piatto se ne va girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(235, 70, 60), Color3.fromRGB(70, 130, 240), Color3.fromRGB(250, 210, 60) }
	local N = 10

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or Color3.fromRGB(200, 205, 215)
			local cD = item.colors[2] or Color3.fromRGB(30, 30, 35)
			local c = G.fxColor(item.fx, COLS[2])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local plat = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 8, 8), color = cS, mat = "Metal", life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6), color = cD, life = L })
				local arm = S.part({ size = Vector3.new(0.4, 0.3, 4.6), color = cD, life = L })
				-- y = altezza del piatto, rot = giri, tic = scatto della testina
				local st = { y = 18, rot = 0, tic = 0, speed = 8 }
				S.loop(function(dt, t)
					if not plat.Parent then
						return false
					end
					st.rot = st.rot + dt * st.speed
					local cP = CFrame.new(P + UP * st.y)
					plat.CFrame = cP * CFrame.Angles(0, st.rot, math.pi / 2)
					hub.CFrame = cP * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local swing = math.sin(t * 14) * 0.25 * st.tic
					arm.CFrame = cP * CFrame.new(4.6, 0.4, 0) * CFrame.Angles(0, 0.6 + swing, 0) * CFrame.new(0, 0, -2.1)
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.y = 18 - 11 * S.ease.out(a)
				end, function()
					st.tic = 1
					S.say(arm, "TIC TIC TIC", cS, 0.9)
				end)
				-- i blocchetti sparpagliati
				local blocks = {}
				local from = {}
				for i = 1, N do
					local a = i * 2.4
					local r = 3.5 + (i % 3) * 1.1
					from[i] = P + Vector3.new(math.cos(a) * r, 0.6, math.sin(a) * r)
					blocks[i] = S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = COLS[(i % 3) + 1], neon = true, cf = CFrame.new(from[i] - UP * 1.4), life = L })
					G.after(0.05 * i, function()
						local b = blocks[i]
						S.anim(0.2, function(q)
							if b.Parent then
								b.CFrame = CFrame.new(from[i] + UP * (-1.4 + 1.4 * S.ease.back(q)))
							end
						end)
					end, "hard_disk blocco")
				end
				S.show("label", P + UP * 5, { tx = "FRAMMENTATO!", c = COLS[1], size = 0.9 })
				S.warn(P, 3.8, 1.5, c)
				S.seq({
					{ 0.85, function()
						S.show("label", P + UP * 4, { tx = "RIORDINO...", c = c, size = 0.8 })
						st.speed = 20
						for i = 1, N do
							local layer = math.floor((i - 1) / 4)
							local slot = (i - 1) % 4
							local to = P + Vector3.new((slot % 2) * 1.25 - 0.62, 0.6 + layer * 1.25, math.floor(slot / 2) * 1.25 - 0.62)
							G.after(0.06 * (i - 1), function()
								local b = blocks[i]
								if not (S.alive(rec) and b.Parent) then
									return
								end
								S.fly(b, from[i], to, 0.25, 1.5)
							end, "hard_disk riordino")
						end
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "DEFRAMMENTATO!", c = COLS[3], size = 1.3 })
						S.show("sparkle", P + UP * 2, { c = COLS[2], n = 10 })
						S.fx("thud", { pos = P, r = 3.8 })
						S.hit(u, P, 3.8, 10 * k, { knock = 12, up = 18, stun = 0.5, fx = item.fx, bag = rec })
						st.tic = 0
					end },
					{ 2.1, function()
						for i = 1, N do
							local b = blocks[i]
							if b.Parent then
								local p0 = b.Position
								local out = Vector3.new(math.cos(i * 1.3), 0, math.sin(i * 1.3)) * 5
								S.fly(b, p0, p0 + out + UP * 2, 0.5, 4, nil, 1)
								S.fade(b, 0.55)
							end
						end
						S.anim(0.6, function(a)
							st.y = 7 + 14 * a
						end)
						S.fade(plat, 0.6)
						S.fade(hub, 0.6)
						S.fade(arm, 0.6)
					end },
				})
			end, "hard_disk")
		end,
	}
end
