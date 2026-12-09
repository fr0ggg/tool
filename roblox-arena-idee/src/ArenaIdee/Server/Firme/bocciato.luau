-- BOCCIATO (stella G, trap): sopra il nemico compare un'enorme penna rossa da correzione. Prima segna la
-- riga rossa a terra e lo cancella con una riga netta: "SBAGLIATO!". Poi gli disegna un cerchio attorno e
-- sotto di lui si apre il buco: "BOCCIATO!". Infine lo schermo fa un salto all'indietro ("RIPETI!"): la
-- penna torna indietro come un nastro riavvolto e rifa' la stessa riga da capo, perche' l'anno si ripete.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(220, 25, 30)
	local PAPER = Color3.fromRGB(245, 240, 225)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or INK)
			local pen = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.8, 0.8), color = c, life = 4.4 })
			local cap = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = PAPER, life = 4.4 })
			local st = { pos = G.pos(u) + UP * 8 }
			local function put()
				if pen.Parent then
					-- penna inclinata: la punta in basso tocca st.pos
					local cf = CFrame.new(st.pos + UP * 2.2) * CFrame.Angles(0, 0, math.rad(70))
					pen.CFrame = cf
					cap.CFrame = cf * CFrame.new(-2.6, 0, 0)
				end
			end
			put()
			local P, A, B, ink
			local function strip(time)
				S.part({ size = Vector3.new(1.6, 0.1, (B - A).Magnitude), color = c, neon = true, transp = 0.55, life = time,
					cf = CFrame.lookAt((A + B) / 2 + UP * 0.08, B + UP * 0.08) })
			end
			local function slash(dmg, label)
				local seen, last = {}, A
				ink = ink or S.part({ size = Vector3.new(0.8, 0.12, 0.1), color = c, life = 3, mat = "Neon" })
				S.anim(0.25, function(a)
					st.pos = A:Lerp(B, a)
					put()
					local len = math.max(0.1, (st.pos - A).Magnitude)
					if ink.Parent then
						ink.Size = Vector3.new(0.8, 0.12, len)
						ink.CFrame = CFrame.lookAt(A + (st.pos - A) / 2 + UP * 0.1, st.pos + UP * 0.1)
					end
					S.sweep(u, last + UP * 1.5, st.pos + UP * 1.5, 2.2, dmg, { knock = 16, fx = item.fx, bag = rec }, seen)
					last = st.pos
				end, function()
					S.show("label", P + UP * 5, { tx = label, c = c, size = 1.1 })
				end)
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					local d = G.flatDir(G.pos(u), P)
					local side = Vector3.new(-d.Z, 0, d.X)
					A, B = S.ground(P - side * 7), S.ground(P + side * 7)
					S.fly(pen, st.pos + UP * 2.2, A + UP * 2.2, 0.5, 3)
					G.after(0.5, function()
						st.pos = A
						put()
					end, "penna")
					strip(0.75)
					S.say(P + UP * 4, "CORREZIONE...", c, 0.7)
				end },
				{ 0.95, function()
					if S.alive(rec) and P then
						slash(6 * k, "SBAGLIATO!")
					end
				end },
				-- il cerchio e il buco
				{ 1.3, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.warn(P, 4, 0.75, c)
					local r0 = B
					S.anim(0.7, function(a)
						local ang = a * math.pi * 2
						local d0 = (r0 - P).Unit
						st.pos = P + CFrame.Angles(0, ang, 0):VectorToWorldSpace(d0) * 4
						put()
					end)
				end },
				{ 2.05, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.fx("pit", { pos = P, r = 4 })
					S.show("label", P + UP * 6, { tx = "BOCCIATO!", c = c, size = 1.4 })
					S.hit(u, P, 4, 8 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				end },
				-- RIPETI: si riavvolge e rifa' la riga
				{ 2.5, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.show("glitch", P + UP * 2, { c = c, dur = 0.5 })
					S.say(P + UP * 4, "RIPETI!", PAPER, 0.8)
					local from = st.pos
					S.anim(0.3, function(a)
						st.pos = from:Lerp(A, a)
						put()
						if ink and ink.Parent then
							ink.Size = Vector3.new(0.8, 0.12, math.max(0.1, (B - A).Magnitude * (1 - a)))
							ink.CFrame = CFrame.lookAt(A + (B - A) * (1 - a) / 2 + UP * 0.1, B + UP * 0.1)
						end
					end)
					strip(0.7)
				end },
				{ 3.2, function()
					if S.alive(rec) and P then
						slash(4 * k, "DI NUOVO!")
					end
				end },
				{ 3.8, function()
					S.fade(pen, 0.4)
					S.fade(cap, 0.4)
					if ink then
						S.fade(ink, 0.4)
					end
				end },
			})
		end,
	}
end
