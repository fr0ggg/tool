-- MANO (stella R, trap): la mano che spunta da terra e afferra chi ci passa sopra resta. In piu' sopra il
-- nemico arriva una MANONA da cartone che gioca alle ombre con le dita: sotto di lui l'ombra diventa un
-- CAGNOLINO nero (l'ombra e' l'avviso) che apre la bocca, "BAU!"... "GNAM!". Poi la mano cambia posa, due
-- dita in su come orecchie, e l'ombra diventa un CONIGLIETTO che saltella attorno a lui e gli piomba
-- addosso: "HOP... HOP... BOING!". Alla fine la mano fa l'inchino come a teatro: "APPLAUSI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(235, 185, 150)
	local SHADOW = Color3.fromRGB(25, 20, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local s = 1.3 * math.clamp(item.size or 1, 0.8, 1.5)
			local skin = item.colors[1] or SKIN
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 90))
			local L = 4
			-- la mano: palmo, quattro dita (indice..mignolo) e pollice
			local palm = S.part({ size = Vector3.new(2, 2.2, 0.7) * s, color = skin, life = L, transp = 1 })
			local fing = {}
			for i = 1, 4 do
				fing[i] = S.part({ size = Vector3.new(0.45, 1.6, 0.45) * s, color = skin, life = L, transp = 1 })
			end
			local thumb = S.part({ size = Vector3.new(0.5, 1.3, 0.5) * s, color = skin, life = L, transp = 1 })
			-- l'ombra a terra: testa, muso/orecchio, mascella/orecchio, orecchio/coda
			local function disk(dm)
				return S.part({ shape = "Cylinder", size = Vector3.new(0.12, dm, dm), color = SHADOW, transp = 1, life = L })
			end
			local head = disk(3.6)
			local ear = disk(1.4)
			local jawA = S.part({ size = Vector3.new(1.4, 0.12, 2.6), color = SHADOW, transp = 1, life = L })
			local jawB = S.part({ size = Vector3.new(1.2, 0.12, 2.4), color = SHADOW, transp = 1, life = L })
			-- pose: dog = cagnolino, bunny = coniglietto
			local st = { P = nil, d = dir, pose = "dog", mouth = 0, bow = 0, hop = Vector3.new(), hh = 0 }
			local flat = CFrame.Angles(0, 0, math.pi / 2)
			S.loop(function(dt, t)
				if not palm.Parent then
					return false
				end
				if not st.P then
					return true
				end
				local d = st.d
				local side = Vector3.new(-d.Z, 0, d.X)
				local hc = CFrame.lookAt(st.P + UP * 9, st.P + UP * 9 - d) * CFrame.Angles(st.bow, 0, 0)
				palm.CFrame = hc
				local G0 = st.P + UP * 0.12
				if st.pose == "dog" then
					-- dita unite in avanti come un muso, il mignolo fa la bocca, il pollice e' l'orecchio
					for i = 1, 3 do
						fing[i].CFrame = hc * CFrame.new((1.4) * s, (0.7 - i * 0.35) * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					fing[4].CFrame = hc * CFrame.new(1.3 * s, (-0.8 - st.mouth * 0.6) * s, 0) * CFrame.Angles(0, 0, math.pi / 2 - st.mouth * 0.6)
					thumb.CFrame = hc * CFrame.new(-0.3 * s, 1.6 * s, 0)
					local muzzle = side * 2.6
					head.CFrame = CFrame.new(G0) * flat
					ear.CFrame = CFrame.new(G0 - side * 0.6 + d * 1.6 + UP * 0.01) * flat
					jawA.CFrame = CFrame.lookAt(G0 + muzzle + d * (0.4 + st.mouth * 0.5) + UP * 0.02, G0 + muzzle + d * 2 + side * 3)
					jawB.CFrame = CFrame.lookAt(G0 + muzzle - d * (0.4 + st.mouth * 0.5) + UP * 0.02, G0 + muzzle - d * 2 + side * 3)
				else
					-- indice e medio in su: le orecchie del coniglio
					fing[1].CFrame = hc * CFrame.new(-0.35 * s, 1.9 * s, 0) * CFrame.Angles(0, 0, 0.15)
					fing[2].CFrame = hc * CFrame.new(0.35 * s, 1.9 * s, 0) * CFrame.Angles(0, 0, -0.15)
					fing[3].CFrame = hc * CFrame.new(0.4 * s, 0.9 * s, -0.5 * s) * CFrame.Angles(math.pi / 2, 0, 0)
					fing[4].CFrame = hc * CFrame.new(0.8 * s, 0.7 * s, -0.5 * s) * CFrame.Angles(math.pi / 2, 0, 0)
					thumb.CFrame = hc * CFrame.new(-0.9 * s, 0.4 * s, -0.4 * s) * CFrame.Angles(0, 0, 1)
					local B = G0 + st.hop
					local sq = 1 + st.hh * 0.08
					head.CFrame = CFrame.new(B) * flat
					head.Size = Vector3.new(0.12, 3 * sq, 3 * sq)
					ear.CFrame = CFrame.new(B - d * 2.3 + UP * 0.01) * flat
					jawA.CFrame = CFrame.lookAt(B + d * 2.3 + side * 0.6 + UP * 0.02, B + d * 4 + side * 1.2)
					jawB.CFrame = CFrame.lookAt(B + d * 2.3 - side * 0.6 + UP * 0.02, B + d * 4 - side * 1.2)
				end
				return true
			end, L)
			local function showAll(tr)
				palm.Transparency = 0
				thumb.Transparency = 0
				for i = 1, 4 do
					fing[i].Transparency = 0
				end
				for _, p in ipairs({ head, ear, jawA, jawB }) do
					p.Transparency = tr
				end
			end
			local function mouth(t, to)
				local m0 = st.mouth
				S.anim(t, function(a)
					st.mouth = m0 + (to - m0) * a
				end)
			end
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
				st.P = P
				st.d = d
				showAll(0.25)
				S.fx("poof", { c = skin, pos = P + UP * 9, r = 2 })
				S.say(P + UP * 13, "GUARDA GIU'!", c, 0.6)
				S.warn(P, 3.5, 0.9, c)
				S.seq({
					{ 0.3, function()
						mouth(0.25, 1)
						S.show("label", P + UP * 5, { tx = "BAU!", c = Color3.new(1, 1, 1), size = 1 })
					end },
					{ 0.6, function()
						mouth(0.2, 0.2)
					end },
					{ 0.7, function()
						mouth(0.2, 1.2)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						mouth(0.08, 0)
						S.show("label", P + UP * 6, { tx = "GNAM!", c = c, size = 1.3 })
						S.hit(u, P, 3.5, 6 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.25, function()
						st.pose = "bunny"
						st.hop = -d * 3
						S.fx("poof", { c = SHADOW, pos = P, r = 2 })
						S.say(P + UP * 13, "E ADESSO...?", c, 0.5)
					end },
					{ 1.4, function()
						-- due saltelli attorno a lui, poi il salto grande
						local side = Vector3.new(-d.Z, 0, d.X)
						local pts = { -d * 3, side * 3, d * 3 }
						for i = 1, 2 do
							G.after((i - 1) * 0.4, function()
								local a0, b0 = pts[i], pts[i + 1]
								S.show("label", P + b0 + UP * 3, { tx = "HOP...", c = Color3.new(1, 1, 1), size = 0.7 })
								S.anim(0.35, function(a)
									st.hop = a0:Lerp(b0, a)
									st.hh = 4 * a * (1 - a)
								end)
							end)
						end
						S.warn(P, 4, 0.9, c)
					end },
					{ 2.2, function()
						local a0 = st.hop
						S.anim(0.3, function(a)
							st.hop = a0:Lerp(Vector3.new(), a)
							st.hh = 6 * 4 * a * (1 - a)
						end)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BOING!", c = c, size = 1.4 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 4, 7 * k, { knock = 20, up = 18, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.anim(0.4, function(a)
							st.bow = 0.9 * math.sin(a * math.pi)
						end)
						S.say(P + UP * 13, "APPLAUSI!", c, 0.7)
						S.show("confetti", P + UP * 9, { c = c, n = 12 })
					end },
					{ 3.4, function()
						for _, p in ipairs({ palm, thumb, head, ear, jawA, jawB, fing[1], fing[2], fing[3], fing[4] }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "mano")
		end,
	}
end
