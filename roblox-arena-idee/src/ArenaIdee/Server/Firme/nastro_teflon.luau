-- NASTRO DI TEFLON (stella Q, trap): il nastro scivoloso che fa pattinare resta. In piu' accanto al nemico
-- spunta da terra un BULLONE gigante e il rotolo di nastro bianco gli gira attorno per fasciare la filettatura,
-- prima dalla parte sbagliata ("SENSO ORARIO..." "SBAGLIATO!"), poi giusta, giro dopo giro. Dall'alto cala un
-- DADO enorme che si avvita giu' a tutta velocita', "ZZZIIIP!"... ma il teflon e' troppo scivoloso: in fondo
-- il dado schizza via di piatto rasoterra lungo la striscia accesa e travolge il nemico: "TROPPO SCIVOLOSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local STEEL = Color3.fromRGB(165, 170, 180)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WHITE
				local cS = item.colors[2] or STEEL
				local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + side * 5
				local L = 3
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(6, 1.4, 1.4), color = cS, mat = "Metal", life = L })
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.6, 2.6), color = cS, mat = "Metal", life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.8, 1.8), color = cW, life = L })
				local nut = S.part({ size = Vector3.new(2.6, 1, 2.6), color = cS, mat = "Metal", transp = 1, life = L })
				local rings = {}
				for i = 1, 4 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.7, 1.7), color = cW, transp = 1, life = L })
				end
				-- rise: quanto e' uscito il bullone; ang/vel: giro del rotolo; ny: altezza del dado; skid: dado in fuga
				local st = { rise = 0, ang = 0, vel = -7, ny = 8.5, spin = 0, skid = nil, roll = true }
				S.loop(function(dt, t)
					if not shaft.Parent then
						return false
					end
					local base = B + UP * (-6 + 6 * st.rise)
					shaft.CFrame = CFrame.new(base + UP * 3) * ROT
					head.CFrame = CFrame.new(base - UP * 0.2) * ROT
					for i = 1, 4 do
						rings[i].CFrame = CFrame.new(base + UP * (0.8 + i * 1.1)) * ROT
					end
					st.ang = st.ang + st.vel * dt
					if st.roll then
						local rp = base + UP * (1 + (math.sin(t * 3) + 1) * 2) + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 1.9
						roll.CFrame = CFrame.new(rp) * CFrame.Angles(0, -st.ang, 0) * CFrame.Angles(t * 8, 0, 0)
					end
					st.spin = st.spin + dt * (st.skid and 25 or 4 + 30 * (8.5 - st.ny) / 7)
					local np = st.skid or (B + UP * st.ny)
					nut.CFrame = CFrame.new(np) * CFrame.Angles(0, st.spin, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(B + UP * 7, "SENSO ORARIO...", c, 0.5)
				S.seq({
					{ 0.45, function()
						st.vel = 0
						S.show("label", B + UP * 7, { tx = "SBAGLIATO!", c = Color3.fromRGB(255, 90, 70), size = 0.9 })
					end },
					{ 0.65, function()
						st.vel = 12
					end },
				})
				for i = 1, 4 do
					S.seq({ { 0.65 + i * 0.12, function()
						rings[i].Transparency = 0.2
					end } })
				end
				S.seq({
					{ 1.15, function()
						st.roll = false
						S.fade(roll, 0.2)
						nut.Transparency = 0
						S.warn(P, 3.5, 1.0, c)
						local tip = P - side * 4
						S.part({ size = Vector3.new(2.6, 0.12, (tip - B).Magnitude), cf = CFrame.lookAt((B + tip) / 2 + UP * 0.1, tip + UP * 0.1), color = c, neon = true, transp = 0.5, life = 1.1 })
					end },
					{ 1.35, function()
						S.show("label", B + UP * 9, { tx = "ZZZIIIP!", c = cS, size = 1.1 })
						S.anim(0.5, function(a)
							st.ny = 8.5 - 7.9 * a * a
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TROPPO SCIVOLOSO!", c = cW, size = 1.1 })
						S.show("sparkle", B + UP, { c = cW, n = 10 })
						local A = B + UP * 0.6
						local Z = P - side * 6 + UP * 0.6
						local last = A
						local seen = {}
						S.anim(0.35, function(a)
							local p = A:Lerp(Z, a)
							st.skid = p
							local got = S.sweep(u, last, p, 1.8, 10 * k, { knock = 24, up = 4, stun = 0.4, fx = item.fx, bag = rec }, seen)
							for i = 1, #got do
								S.status(got[i], "confuse", 1.4, 1, u)
								S.show("label", G.pos(got[i]) + UP * 4, { tx = "SFIUUU!", c = c, size = 1 })
							end
							last = p
						end)
					end },
					{ 2.5, function()
						for _, p in ipairs({ shaft, head, nut, rings[1], rings[2], rings[3], rings[4] }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "nastro_teflon")
		end,
	}
end
