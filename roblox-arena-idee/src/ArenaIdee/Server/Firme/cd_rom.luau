-- CD (stella O, throw): il disco che curva come un frisbee resta. In piu' accanto al nemico si pianta di
-- taglio un CD GIGANTE che luccica: "BLING!". Il sole ci batte sopra e il riflesso arcobaleno diventa un
-- pallino di luce che saltella per terra attorno al nemico, come per giocare. Poi il pallino si ferma sotto
-- di lui (il cerchio avvisa) e "ZAC!": il CD gli spara addosso sette raggi colorati che lo abbagliano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RB = {
		Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 150, 50), Color3.fromRGB(255, 230, 60), Color3.fromRGB(80, 220, 100),
		Color3.fromRGB(70, 200, 255), Color3.fromRGB(80, 110, 255), Color3.fromRGB(190, 100, 255),
	}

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
			local cS = item.colors[1] or Color3.fromRGB(215, 220, 230)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 255, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local C = S.ground(P - side * 5 - d * 2) + UP * 3.6
				local L = 3.3
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 7, 7), color = cS, mat = "Metal", life = L })
				local shine = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.4, 5.4), color = RB[5], neon = true, transp = 0.6, life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = Color3.fromRGB(30, 30, 35), life = L })
				local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = RB[1], neon = true, transp = 1, life = L })
				local ray = S.part({ size = Vector3.new(0.25, 0.25, 1), color = RB[1], neon = true, transp = 1, life = L })
				-- rise = uscita da terra, spot = dove sta il pallino, on = riflesso acceso
				local st = { rise = 0, spot = P, on = false, hue = 0 }
				S.loop(function(dt, t)
					if not disc.Parent then
						return false
					end
					st.hue = (st.hue + dt * 0.8) % 1
					local pos = C - UP * (7.5 * (1 - st.rise))
					local cf = CFrame.lookAt(pos, Vector3.new(P.X, pos.Y, P.Z)) * CFrame.Angles(0, math.pi / 2, 0)
					disc.CFrame = cf * CFrame.Angles(t * 0.5, 0, 0)
					shine.CFrame = cf
					shine.Color = Color3.fromHSV(st.hue, 0.7, 1)
					hole.CFrame = cf
					if st.on then
						local col = Color3.fromHSV((st.hue + 0.3) % 1, 0.9, 1)
						dot.Transparency = 0.1
						dot.Color = col
						dot.CFrame = CFrame.new(st.spot + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
						local a, b = pos, st.spot + UP * 0.2
						ray.Transparency = 0.4
						ray.Color = col
						ray.Size = Vector3.new(0.25, 0.25, (b - a).Magnitude)
						ray.CFrame = CFrame.lookAt((a + b) / 2, b)
					else
						dot.Transparency = 1
						ray.Transparency = 1
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end, function()
					S.show("label", C + UP * 4.5, { tx = "BLING!", c = cS, size = 1 })
					S.show("sparkle", C, { c = RB[3], n = 8 })
				end)
				S.seq({
					{ 0.4, function()
						if not S.alive(rec) then
							return
						end
						st.on = true
						S.say(P + UP * 5, "CHE COS'E'?", RB[5], 0.7)
						-- il pallino saltella attorno al nemico
						S.anim(0.85, function(a)
							local th = a * math.pi * 4
							local r = 4.2 * (1 - a * 0.85)
							st.spot = P + Vector3.new(math.cos(th) * r, 0, math.sin(th * 1.5) * r)
						end, function()
							st.spot = P
						end)
					end },
					{ 1.25, function()
						S.warn(P, 3.6, 0.75, c)
						S.say(disc, "FERMO LI'...", cS, 0.6)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.on = false
						for i = 1, #RB do
							local off = side * ((i - 4) * 0.5)
							S.fx("line", { c = RB[i], from = disc.Position + off * 0.4, to = P + UP * 2 + off, w = 0.5 })
						end
						S.show("label", P + UP * 7, { tx = "ZAC!", c = RB[1], size = 1.4 })
						S.show("flash", P, { c = Color3.fromRGB(255, 255, 255), r = 9 })
						S.show("rainbow", P + UP * 2, { r = 4, dur = 0.8 })
						S.hit(u, P, 3.6, 9 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.anim(0.4, function(a)
							st.rise = 1 - a
						end)
						for _, p in ipairs({ disc, shine, hole }) do
							S.fade(p, 0.5)
						end
					end },
				})
			end, "cd_rom")
		end,
	}
end
