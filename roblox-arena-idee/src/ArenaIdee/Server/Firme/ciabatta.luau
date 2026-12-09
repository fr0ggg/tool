-- CIABATTA (stella C): la ciabatta spunta davanti a te, si alza in volo e batte due volte per terra per
-- scaldarsi ("TAC! TAC!"). Poi sceglie il nemico piu' vicino: sotto i suoi piedi compare un mirino che
-- lo segue ovunque scappi ("TI VEDO!"). Dopo un attimo la ciabatta sale sopra di lui e scende in
-- picchiata girando su se stessa, inseguendolo: "TAC!". Rimbalza e ricomincia; l'ultima volta e' la
-- sculacciata piu' forte, "TAAAC!", e poi torna da te sventolando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 70, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(90, 170, 255))
			local slip = S.model(item, { height = 2.2 * math.clamp(item.size or 1, 0.8, 1.6) })
			rec.slipper = slip
			S.remove(slip, 9)
			local pos = spot + UP * 1.2
			local flip = 0
			local function put(p, face)
				pos = p
				if slip.Parent then
					S.place(slip, S.face(p, face or dir) * CFrame.Angles(flip, 0, 0))
				end
			end
			put(pos)
			S.fx("spawn", { pos = spot, r = 3, c = c })

			-- riscaldamento: due colpetti per terra
			S.anim(0.8, function(a)
				local b = math.abs(math.sin(a * math.pi * 2))
				flip = -0.9 * (1 - b)
				put(spot + UP * (0.4 + b * 2.5))
			end)
			S.say(slip, "TAC! TAC!", c, 0.8)

			local strikes = math.clamp(2 + (item.count or 1), 3, 5)
			local function strike(n)
				if not (S.alive(rec) and u.alive and slip.Parent) then
					return
				end
				local last = n >= strikes
				local e = S.enemy(u, 45)
				if not e or n > strikes then
					-- torna da te sventolando
					S.say(slip, "PUFF!", c, 0.6)
					local from = pos
					S.anim(0.6, function(a)
						flip = math.sin(a * 20) * 0.6
						put(from:Lerp(G.pos(u) + UP * 3, a))
					end, function()
						S.fx("poof", { pos = pos, r = 2, c = c })
						S.remove(slip)
						rec.expires = G.now() + 0.2
					end)
					return
				end
				-- mirino che segue il bersaglio (avviso 0,7 s)
				local ring = S.part({ size = Vector3.new(0.2, 5, 5), shape = "Cylinder", color = RED, neon = true, transp = 0.4, life = 2 })
				S.say(G.pos(e) + UP * 3, last and "ADESSO BASTA!" or "TI VEDO!", RED, 0.7)
				local from = pos
				S.anim(0.7, function(a)
					if ring.Parent and e.alive then
						local g = S.ground(G.pos(e))
						ring.CFrame = CFrame.new(g + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
						ring.Size = Vector3.new(0.2, 5 - a * 2, 5 - a * 2)
						flip = flip + 0.15
						put(from:Lerp(g + UP * 9, S.ease.out(a)), G.flatDir(from, g))
					end
				end, function()
					-- picchiata che insegue (al massimo 0,8 s)
					local speed = 55 * (item.speedMul or 1)
					local t = 0
					S.loop(function(dt)
						t = t + dt
						if not (S.alive(rec) and u.alive and slip.Parent) then
							S.remove(ring)
							return false
						end
						local tp = e.alive and (G.pos(e) + UP * 1.5) or ring.Position
						if ring.Parent then
							ring.CFrame = CFrame.new(S.ground(tp) + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
						end
						local d = tp - pos
						flip = flip + dt * 25
						if d.Magnitude < 2.2 or t > 0.8 then
							S.remove(ring)
							S.show("label", pos + UP * 2, { tx = last and "TAAAC!" or "TAC!", c = c, size = last and 1.6 or 1 })
							S.fx("pop", { pos = pos, r = last and 4 or 2.5, c = c })
							S.hit(u, pos, last and 4 or 3, (last and 9 or 5) * k, { knock = last and 60 or 30, stun = last and 0.8 or 0.3, fx = item.fx, bag = rec })
							if last then
								S.shake(pos, 1)
							end
							-- rimbalzo e di nuovo
							local up0 = pos
							S.anim(0.35, function(a)
								flip = flip - 0.3
								put(up0 + UP * (5 * S.ease.out(a)))
							end, function()
								strike(n + 1)
							end)
							return false
						end
						put(pos + d.Unit * math.min(d.Magnitude, speed * dt), d)
						return true
					end, 2)
				end)
			end
			G.after(0.9, function()
				strike(1)
			end, "ciabatta")
		end,
		onEnd = function(rec)
			if rec.slipper and rec.slipper.Parent then
				S.fade(rec.slipper, 0.3)
			end
		end,
	}
end
