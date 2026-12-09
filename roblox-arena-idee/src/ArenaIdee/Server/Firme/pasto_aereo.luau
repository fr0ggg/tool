-- PASTO DELL'AEREO (stella P, throw): il vassoio misterioso che lascia storditi parte come sempre. In piu'
-- sopra il nemico arriva in volo un VASSOIO con il coperchio di stagnola, e sopra lampeggia la grande
-- domanda: "POLLO?" "PASTA?" "POLLO?" "PASTA?", sempre piu' veloce (il cerchio e' l'avviso). Il coperchio
-- salta via: "NESSUNO DEI DUE!". Ne schizza fuori un panino duro come un sasso che gli cade in testa,
-- "TOC!", poi il vassoio si capovolge e gli piomba addosso, "CIAC!". Un tovagliolino scende piano: "TOVAGLIOLO INCLUSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRAY = Color3.fromRGB(170, 175, 180)
	local FOIL = Color3.fromRGB(215, 220, 228)
	local BREAD = Color3.fromRGB(200, 140, 70)
	local JELLY = Color3.fromRGB(120, 220, 110)
	local BUTTER = Color3.fromRGB(255, 230, 120)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or TRAY
			local cO = item.colors[2] or Color3.fromRGB(150, 160, 80)
			local c = G.fxColor(item.fx, cO)
			local L = 4
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local tray = S.part({ size = Vector3.new(3.6, 0.35, 2.6), color = cT, life = L })
				local lid = S.part({ shape = "Ball", size = Vector3.new(3.2, 1.3, 2.3), color = FOIL, mat = "Foil", life = L })
				local jelly = S.part({ size = Vector3.new(0.8, 0.8, 0.8), color = JELLY, transp = 0.2, life = L })
				local butter = S.part({ size = Vector3.new(0.6, 0.25, 0.4), color = BUTTER, life = L })
				local roll = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.1, 1.1), color = BREAD, mat = "Sand", life = L })
				local st = { pos = G.pos(u) + UP * 3, flip = 0, lidUp = 0, wob = 0, rollOn = true }
				S.loop(function(dt, t)
					if not tray.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, math.rad(st.flip))
					tray.CFrame = cf
					jelly.CFrame = cf * CFrame.new(-1.1, 0.55, 0.6) * CFrame.Angles(0, 0, math.sin(t * 20) * 0.15 * st.wob)
					butter.CFrame = cf * CFrame.new(1.1, 0.3, 0.7)
					if st.rollOn then
						roll.CFrame = cf * CFrame.new(0, 0.7, -0.4)
					end
					if st.lidUp < 1 then
						lid.CFrame = cf * CFrame.new(0, 0.6 + st.lidUp * 3, 0) * CFrame.Angles(st.lidUp * 3, 0, 0)
					end
					return S.alive(rec)
				end, L)
				local top = P + UP * 7.5
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(top, a) + UP * 4 * math.sin(a * math.pi)
				end)
				S.warn(P, 3.4, 1.6, c)
				-- la domanda che lampeggia sempre piu' veloce
				local times = { 0.5, 0.75, 0.95, 1.1, 1.22, 1.32 }
				for i = 1, #times do
					G.after(times[i], function()
						S.show("label", top + UP * 2.5, { tx = (i % 2 == 1) and "POLLO?" or "PASTA?", c = (i % 2 == 1) and BUTTER or Color3.fromRGB(255, 160, 80), size = 0.8, dur = 0.2 })
						st.wob = 1
					end, "pasto domanda")
				end
				S.seq({
					{ 1.45, function()
						S.anim(0.3, function(a)
							st.lidUp = a
						end, function()
							S.fade(lid, 0.3)
						end)
						S.say(top + UP * 3, "NESSUNO DEI DUE!", cO, 0.8)
						st.rollOn = false
						local r0 = roll.Position
						S.fly(roll, r0, P + UP * 3, 0.4, 4, nil, 2)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TOC!", c = BREAD, size = 1 })
						S.hit(u, P, 3.4, 5 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = rec })
						S.fly(roll, roll.Position, P + d * 3, 0.4, 2)
						S.fade(roll, 0.5)
						S.warn(P, 3.8, 0.8, c)
					end },
					{ 2.2, function()
						local p0 = st.pos
						S.anim(0.45, function(a)
							st.flip = 180 * a
							st.pos = p0:Lerp(P + UP * 1, S.ease.inOut(a))
						end)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CIAC!", c = cT, size = 1.3 })
						S.shake(P, 0.4)
						S.show("confetti", P + UP * 2, { c = JELLY, c2 = BUTTER, n = 10 })
						S.hit(u, P, 3.8, 7 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
						local nap = S.part({ size = Vector3.new(1.6, 0.05, 1.6), color = Color3.fromRGB(255, 255, 255), life = 1.4 })
						local n0 = P + UP * 7
						S.anim(1.1, function(a)
							nap.CFrame = CFrame.new(n0 - UP * 5 * a + Vector3.new(math.sin(a * 12) * 1.2, 0, 0)) * CFrame.Angles(math.sin(a * 12) * 0.5, a * 3, 0)
						end)
						S.say(n0, "TOVAGLIOLO INCLUSO!", cO, 1)
					end },
					{ 3.5, function()
						S.fade(tray, 0.4)
						S.fade(jelly, 0.4)
						S.fade(butter, 0.4)
					end },
				})
			end, "pasto_aereo")
		end,
	}
end
