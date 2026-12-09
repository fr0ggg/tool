-- GRU MAGNETICA (stella O, strike): i rottami che piovono dal cielo restano. In piu' accanto al nemico si
-- monta una gru da sfasciacarrozze: la calamita gigante si accende, "CORRENTE: ON!", e tira su una vecchia
-- auto arrugginita. Il braccio gira e la porta sopra il nemico... "OFF!", l'auto cade, "OPS! ON!", ripresa
-- al volo a meta' strada. Poi la calamita sfarfalla, "ON... OFF... ON..." (il cerchio e' l'avviso), finche'
-- "OFF!" per davvero: "SDENG!", l'auto gli piomba addosso e le ruote schizzano via rimbalzando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(170, 85, 45)
	local YEL = Color3.fromRGB(250, 200, 40)
	local TIRE = Color3.fromRGB(30, 30, 30)
	local H = 13

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[1] or Color3.fromRGB(70, 70, 75)
			local cR = item.colors[2] or RUST
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local M = P + side * 7
				local L = 3.6
				local mast = S.part({ size = Vector3.new(1.2, H, 1.2), color = YEL, mat = "Metal", life = L })
				local jib = S.part({ size = Vector3.new(0.9, 0.9, 8), color = YEL, mat = "Metal", life = L })
				local cable = S.part({ size = Vector3.new(0.2, 1, 0.2), color = TIRE, life = L })
				local mag = S.part({ shape = "Cylinder", size = Vector3.new(1, 4, 4), color = cM, mat = "Metal", life = L })
				local body = S.part({ size = Vector3.new(2.8, 1.6, 5), color = cR, mat = "Metal", life = L })
				local cab = S.part({ size = Vector3.new(2.5, 1.2, 2.6), color = cR, mat = "Metal", life = L })
				local wheels = {}
				local wpos = { Vector3.new(-1.45, -0.8, -1.6), Vector3.new(1.45, -0.8, -1.6), Vector3.new(-1.45, -0.8, 1.6), Vector3.new(1.45, -0.8, 1.6) }
				for i = 1, 4 do
					wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.3, 1.3), color = TIRE, life = L })
				end
				-- th = rotazione del braccio (pi = sopra l'auto, 0 = sopra il nemico); my = quota calamita
				-- cy = quota auto; held = l'auto e' attaccata; grow = la gru sale da terra
				local st = { th = math.pi, my = 3.2, cy = 0.9, held = true, grow = 0, carXZ = M + side * 7, loose = false }
				S.loop(function(dt, t)
					if not mast.Parent then
						return false
					end
					local h = H * st.grow
					mast.CFrame = CFrame.new(M + UP * (h - H / 2))
					local v = side * -math.cos(st.th) + d * math.sin(st.th)
					local top = M + UP * h
					local E = top + v * 7
					jib.CFrame = CFrame.lookAt(top + v * 3.5, top + v * 4)
					local magPos = Vector3.new(E.X, st.my, E.Z) + UP * (P.Y)
					local len = math.max(0.2, top.Y - magPos.Y - 0.5)
					cable.Size = Vector3.new(0.2, len, 0.2)
					cable.CFrame = CFrame.new(magPos + UP * (0.5 + len / 2))
					mag.CFrame = CFrame.new(magPos) * CFrame.Angles(0, 0, math.pi / 2)
					if st.held then
						st.carXZ = Vector3.new(E.X, 0, E.Z)
					end
					local cp = Vector3.new(st.carXZ.X, P.Y + st.cy, st.carXZ.Z)
					local bc = CFrame.lookAt(cp, cp + v)
					body.CFrame = bc
					cab.CFrame = bc * CFrame.new(0, 1.4, 0.3)
					if not st.loose then
						for i = 1, 4 do
							wheels[i].CFrame = bc * CFrame.new(wpos[i])
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.grow = S.ease.back(a)
				end)
				S.seq({
					{ 0.3, function()
						S.say(mag, "CORRENTE: ON!", c, 0.6)
						mag.Material = Enum.Material.Neon
						mag.Color = c
						S.anim(0.35, function(a)
							st.cy = 0.9 + 6.3 * a
							st.my = 3.2 + 6.3 * a
						end)
					end },
					{ 0.65, function()
						S.anim(0.5, function(a)
							st.th = math.pi * (1 - S.ease.inOut(a))
						end)
					end },
					{ 1.2, function()
						S.say(mag, "OFF!", cM, 0.4)
						mag.Material = Enum.Material.Metal
						mag.Color = cM
						st.held = false
						S.anim(0.16, function(a)
							st.cy = 7.2 - 3.5 * a * a
						end)
					end },
					{ 1.38, function()
						S.say(mag, "OPS! ON!", c, 0.5)
						mag.Material = Enum.Material.Neon
						mag.Color = c
						st.held = true
						S.anim(0.18, function(a)
							st.cy = 3.7 + 3.5 * S.ease.out(a)
						end)
					end },
					{ 1.65, function()
						S.show("label", P + UP * 12, { tx = "ON... OFF... ON...", c = c, size = 0.9 })
						S.warn(P, 3.8, 0.85, c)
						S.anim(0.65, function(a)
							local on = math.floor(a * 9) % 2 == 0
							mag.Material = on and Enum.Material.Neon or Enum.Material.Metal
							mag.Color = on and c or cM
						end)
					end },
					{ 2.35, function()
						S.show("label", P + UP * 11, { tx = "OFF!", c = Color3.fromRGB(255, 80, 60), size = 1.2 })
						st.held = false
						S.anim(0.12, function(a)
							st.cy = 7.2 - 6.3 * a * a
						end)
					end },
					{ 2.47, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SDENG!", c = cR, size = 1.4 })
						S.shake(P, 1)
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 3.8, 9 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = rec })
						st.loose = true
						for i = 1, 4 do
							local w0 = wheels[i]
							local a = i * math.pi / 2 + 0.6
							S.fly(w0, w0.Position, P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7 + UP * 0.6, 0.6, 4, function()
								S.fade(w0, 0.3)
							end, 2)
						end
					end },
					{ 2.9, function()
						S.say(mast, "ACCIDENTI...", YEL, 0.6)
						for _, p in ipairs({ mast, jib, cable, mag, body, cab }) do
							S.fade(p, 0.5)
						end
					end },
				})
			end, "gru_magnetica")
		end,
	}
end
