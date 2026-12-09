-- VITE AVANZATA (stella Q, trap): la vitina che fa inciampare resta. In piu' compare la VITE AVANZATA
-- gigante, quella che resta sempre dopo aver montato un mobile: ritta sulla punta come una trottola, gira
-- in tondo attorno al nemico stringendo la spirale e cercando il suo buco: "DOVE VA?", "QUI? NO...".
-- Al centro trova il posto giusto (il cerchio e' l'avviso): "QUI!", salta e gli piomba in testa, "TOC!",
-- si avvita per terra "CRIC CRIC"... e poi schizza fuori lo stesso, "PING!": "...ANCORA AVANZATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local DARK = Color3.fromRGB(90, 95, 105)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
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
				local cS = item.colors[1] or STEEL
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 4
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.8, 0.8), color = cS, mat = "Metal", life = L })
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.1, 2.1), color = cS, mat = "Metal", life = L })
				local slot = S.part({ size = Vector3.new(1.8, 0.2, 0.3), color = DARK, mat = "Metal", life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cS, mat = "Metal", life = L })
				local th = {}
				for i = 1, 3 do
					th[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.15, 1.15), color = DARK, mat = "Metal", life = L })
				end
				-- st.pos: punta della vite; st.sp: giro su se stessa; st.tilt: ondeggio da trottola
				local st = { pos = P + d * 7, sp = 0, spd = 14, tilt = 0.15, flip = 0 }
				S.loop(function(dt, t)
					if not shaft.Parent then
						return false
					end
					st.sp = st.sp + st.spd * dt
					local B = CFrame.new(st.pos) * CFrame.Angles(math.sin(t * 9) * st.tilt + st.flip, st.sp, math.cos(t * 9) * st.tilt)
					shaft.CFrame = B * CFrame.new(0, 2.3, 0) * ROT
					head.CFrame = B * CFrame.new(0, 4.5, 0) * ROT
					slot.CFrame = B * CFrame.new(0, 4.8, 0)
					tip.CFrame = B * CFrame.new(0, 0.3, 0)
					for i = 1, 3 do
						th[i].CFrame = B * CFrame.new(0, 0.6 + i * 0.9, 0) * ROT
					end
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = cS, pos = st.pos, r = 2 })
				S.say(head, "DOVE VA?", c, 0.7)
				S.show("glyphs", P + UP * 5, { tx = "?", c = c, n = 6, dur = 1.6 })
				-- spirale che si stringe attorno al nemico
				local a0 = math.atan2(d.Z, d.X) + math.pi
				S.anim(1.6, function(a)
					local r = 7 * (1 - S.ease.inOut(a))
					local ang = a0 + a * math.pi * 4
					st.pos = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
				end)
				S.seq({
					{ 0.6, function()
						S.say(head, "QUI? NO...", c, 0.5)
					end },
					{ 1.05, function()
						S.say(head, "E QUI?", c, 0.4)
						S.warn(P, 3.5, 1.1, c)
					end },
					{ 1.6, function()
						S.say(P + UP * 7, "QUI!", c, 0.6)
						st.spd = 30
						S.anim(0.5, function(a)
							st.pos = P + UP * (6 * math.sin(a * math.pi))
						end)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TOC!", c = cS, size = 1.1 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.5, 9 * k, { knock = 4, stun = 1, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.pos = P - UP * (1.6 * a)
						end)
						S.say(P + UP * 5, "CRIC CRIC", DARK, 0.5)
					end },
					{ 2.5, function()
						S.warn(P, 3.5, 0.65, c)
						st.tilt = 0.35
					end },
					{ 3.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tilt = 0
						S.show("label", P + UP * 7, { tx = "PING!", c = c, size = 1.3 })
						S.show("sparkle", P + UP * 2, { c = cS, n = 10 })
						S.hit(u, P, 3.5, 5 * k, { knock = 10, up = 8, fx = item.fx, bag = rec })
						local from = st.pos
						local to = S.ground(P - d * 8) + UP * 1
						S.anim(0.6, function(a)
							st.pos = from:Lerp(to, a) + UP * (10 * 4 * a * (1 - a))
							st.flip = a * math.pi * 3
						end)
					end },
					{ 3.5, function()
						S.say(P + UP * 6, "...ANCORA AVANZATA!", cS, 0.6)
						for _, p in ipairs({ shaft, head, slot, tip, th[1], th[2], th[3] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "vite_avanzata")
		end,
	}
end
