-- GUSCIO ROTANTE (stella O, throw): dai un calcio al guscio e lui sfreccia rimbalzando, come sempre. Al
-- primo calcio e poi ogni quattro arriva anche un guscio con la PADRONA DENTRO: si ferma davanti al
-- nemico, ne spunta una tartaruga assonnata, "ZZZ... CHI MI HA CALCIATO?", e gli va incontro pianissimo,
-- "PASSO... PASSO..." (il cerchio a terra avvisa). Arrivata li' si stufa: "ORA BASTA!", ritira testa e
-- zampe e il guscio gira come un vortice sui suoi piedi, poi salta e ricade di peso: "TONK!".
-- Ne riesce la testa, soddisfatta: "PIANO... MA SICURO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(150, 190, 110)
	local count = setmetatable({}, { __mode = "k" })

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 1
			rec.expires = G.now() + 1
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local ps = rec.ps or u
			count[ps] = (count[ps] or 0) + 1
			if count[ps] % 4 ~= 1 then
				return
			end
			rec.life = 3.3
			rec.expires = G.now() + 3.3
			local k = S.mul(item)
			local cS = item.colors[1] or Color3.fromRGB(70, 130, 60)
			local cR = Color3.fromRGB(150, 110, 60)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local L = 3
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u)) + dir * 2
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local dome = S.part({ shape = "Ball", size = Vector3.new(3.2, 2, 3.6), color = cS, life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.6, 3.6), color = cR, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 1.1), color = SKIN, life = L })
				local legs = {}
				for i = 1, 4 do
					legs[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.6, 0.7), color = SKIN, life = L })
				end
				local st = { pos = O, out = 0, spin = 0, step = 0, h = 0 }
				local LEG = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
				S.loop(function(dt, t)
					if not dome.Parent then
						return false
					end
					local cf = S.face(st.pos + UP * (0.8 + st.h), d) * CFrame.Angles(0, st.spin, 0)
					dome.CFrame = cf * CFrame.new(0, 0.3, 0)
					rim.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					head.CFrame = cf * CFrame.new(0, 0.1, -1.1 - st.out * 0.9 + math.sin(t * 2) * 0.05)
					for i = 1, 4 do
						local l = LEG[i]
						local sw = math.sin(st.step + i * 1.6) * 0.3
						legs[i].CFrame = cf * CFrame.new(l[1] * (1 + st.out * 0.4), -0.3, l[2] * (1 + st.out * 0.3) + sw)
					end
					return true
				end, L)
				-- arriva scivolando e si ferma davanti al nemico
				local stop = P - d * 3.4
				S.anim(0.35, function(a)
					st.pos = O:Lerp(stop, S.ease.out(a))
					st.spin = (1 - a) * 12
				end, function()
					st.spin = 0
					S.anim(0.3, function(a)
						st.out = a
					end)
					S.show("glyphs", stop + UP * 3, { tx = "ZZZ", c = SKIN, n = 4, mode = "up" })
					S.say(head, "ZZZ... CHI MI HA CALCIATO?", SKIN, 0.8)
				end)
				-- passo... passo...
				G.after(0.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(stop + UP * 6, "PASSO... PASSO...", cS, 0.8)
					S.warn(P, 3.5, 0.95, c)
					local near = P - d * 1.6
					S.anim(0.9, function(a, dt)
						st.pos = stop:Lerp(near, a)
						st.step = st.step + dt * 5
					end)
				end, "guscio passo")
				-- ora basta: si chiude e gira come un vortice
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(head, "ORA BASTA!", cR, 0.5)
					S.warn(P, 3.5, 0.9, Color3.fromRGB(255, 70, 50))
					local from = st.pos
					S.anim(0.2, function(a)
						st.out = 1 - a
						st.pos = from:Lerp(P, a)
					end)
					S.anim(0.8, function(a, dt)
						st.spin = st.spin + dt * 30
					end)
				end, "guscio chiude")
				for j = 1, 2 do
					G.after(1.55 + j * 0.25, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 3.2, 2 * k, { knock = 3, fx = item.fx, bag = rec })
							S.show("label", P + UP * (4 + j), { tx = "VRRR!", c = cS, size = 0.8 })
						end
					end, "guscio vortice")
				end
				G.after(2.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.h = 5 * math.sin(a * math.pi * 0.5)
						st.spin = st.spin + 0.5
					end, function()
						S.anim(0.12, function(a)
							st.h = 5 * (1 - a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "TONK!", c = cS, size = 1.3 })
							S.hit(u, P, 3.5, 8 * k, { knock = 22, up = 6, fx = item.fx, bag = rec })
							S.fx("thud", { pos = P, r = 3.5 })
							S.shake(P, 0.5)
							S.anim(0.25, function(a)
								st.out = a
							end)
							S.say(head, "PIANO... MA SICURO!", SKIN, 0.6)
							G.after(0.4, function()
								S.fade(dome, 0.3)
								S.fade(rim, 0.3)
								S.fade(head, 0.3)
								for i = 1, 4 do
									S.fade(legs[i], 0.3)
								end
							end, "guscio via")
						end)
					end)
				end, "guscio salto")
			end, "guscio tartaruga")
		end,
	}
end
