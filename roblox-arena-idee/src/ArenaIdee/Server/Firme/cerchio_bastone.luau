-- CERCHIO COL BASTONE (stella O, throw): spingi il cerchio e lui rotola dritto sugli stinchi, come sempre.
-- Al primo lancio e poi ogni quattro parte anche il CERCHIO GRANDE col trucco dell'EFFETTO: lo lanci girando
-- all'indietro, lui rotola lungo la striscia accesa, travolge il nemico e lo supera... si ferma, frulla sul
-- posto, "ZZZRRR...", e torna indietro da solo passandogli addosso un'altra volta: "RITORNO!". Alla fine
-- rotola fino a te e il bastoncino lo ferma al volo: "TAC! PRESO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 12
	local R = 2.6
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
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(190, 140, 80)
			local cR = item.colors[2] or Color3.fromRGB(220, 50, 50)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 80))
			local L = 3.4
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
				local far = P + d * 8
				local seg = {}
				for i = 1, N do
					seg[i] = S.part({ size = Vector3.new(2 * math.pi * R / N * 1.05, 0.3, 0.35), color = (i % 3 == 0) and cR or cW, mat = "Wood", life = L })
				end
				local stick = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.25, 0.25), color = cW, mat = "Wood", transp = 1, life = L })
				local st = { c = O, spin = 0, wob = 0 }
				local side = Vector3.new(-d.Z, 0, d.X)
				S.loop(function(dt, t)
					if not seg[1].Parent then
						return false
					end
					local cf = CFrame.lookAt(st.c + UP * (R + 0.2), st.c + UP * (R + 0.2) + side) * CFrame.Angles(0, math.sin(t * 30) * st.wob, 0) * CFrame.Angles(0, 0, st.spin)
					for i = 1, N do
						seg[i].CFrame = cf * CFrame.Angles(0, 0, i / N * math.pi * 2) * CFrame.new(0, R, 0)
					end
					return true
				end, L)
				-- la striscia della corsa e il cerchio sul nemico
				S.part({ size = Vector3.new(2, 0.1, (far - O).Magnitude), color = c, neon = true, transp = 0.6, life = 2.8, shadow = false,
					cf = CFrame.lookAt((O + far) / 2 + UP * 0.06, far + UP * 0.06) })
				S.warn(P, 3, 0.6, c)
				local function roll(a, b, time, spinDir, dmg, opts, done)
					local seen = {}
					local last = a
					S.anim(time, function(x, dt)
						st.c = a:Lerp(b, x)
						st.spin = st.spin + dt * 14 * spinDir
						if S.alive(rec) and u.alive then
							S.sweep(u, last + UP * 1.5, st.c + UP * 1.5, R * 0.7, dmg, opts, seen)
						end
						last = st.c
					end, done)
				end
				S.seq({
					{ 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						roll(O, far, 0.55, -1, 5 * k, { knock = 8, stun = 0.3, fx = item.fx, bag = rec }, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.say(far + UP * 6, "ZZZRRR...", cW, 0.7)
							S.show("smoke", far + UP * 0.5, { c = Color3.fromRGB(210, 190, 160), n = 4 })
							st.wob = 0.15
							S.anim(0.6, function(x, dt)
								st.spin = st.spin + dt * 30
							end)
							if e and e.alive then
								P = S.ground(G.pos(e))
							end
							S.warn(P, 3.2, 0.65, cR)
						end)
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.show("label", far + UP * 6, { tx = "RITORNO!", c = cR, size = 1.2 })
						local home = S.ground(G.pos(u)) + d * 1.5
						roll(far, home, 0.7, 1, 8 * k, { knock = 20, up = 10, fx = item.fx, bag = rec }, function()
							if not u.alive then
								return
							end
							stick.Transparency = 0
							local rim = home + UP * (R * 2) + d * 0.3
							stick.CFrame = CFrame.lookAt(rim + UP * 1.5 - d, rim) * CFrame.Angles(0, math.pi / 2, 0)
							S.say(u.model, "TAC! PRESO!", cW, 0.6)
							S.anim(0.4, function(x)
								st.c = home + UP * (x * 2)
							end, function()
								for i = 1, N do
									S.fade(seg[i], 0.3)
								end
								S.fade(stick, 0.3)
							end)
						end)
					end },
				})
			end, "cerchio grande")
		end,
	}
end
