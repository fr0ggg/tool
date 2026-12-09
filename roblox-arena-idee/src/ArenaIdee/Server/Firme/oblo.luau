-- OBLO' (stella L, shield): l'oblo' di ottone che para i colpi resta. In piu' dentro il vetro nuota un
-- PESCIOLINO rosso che a un certo punto bussa: "TOC TOC!". L'anta di ottone si spalanca verso il nemico
-- (la striscia azzurra per terra e' l'avviso) e il pesce schizza fuori come un siluro con un getto d'acqua:
-- "PESCE A BORDO!", chi e' sulla striscia scivola via fradicio. Poi il pesce torna a casa con un "BLUB!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 160, 60)
	local SEA = Color3.fromRGB(60, 150, 230)
	local FISH = Color3.fromRGB(255, 120, 40)
	local ROT = CFrame.Angles(0, math.pi / 2, 0) -- i cilindri hanno l'asse lungo X: cosi' guardano avanti

	local function porthole(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BRASS
		local c = G.fxColor(item.fx, SEA)
		local L = 2.6
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.2, 4.2), color = cB, mat = "Metal", life = L })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = c, transp = 0.55, life = L })
		local hatch = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.6, 3.6), color = cB, mat = "Metal", transp = 0.2, life = L })
		local body = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 1.3), color = FISH, life = L })
		local tail = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.8, 0.7), color = FISH, life = L })
		local st = { d = S.dir(u, ps.aim), ang = 0, mode = "swim", fp = nil, knock = 0 }
		S.loop(function(dt, t)
			if not (ring.Parent and u.alive and u.root) then
				return false
			end
			local O = G.pos(u) + st.d * 3.2 + UP * 2.6
			local base = CFrame.lookAt(O, O + st.d) * CFrame.new(0, 0, -math.abs(math.sin(st.knock * 30)) * 0.15)
			ring.CFrame = base * ROT
			glass.CFrame = base * ROT
			hatch.CFrame = base * CFrame.new(1.8, 0, -0.3) * CFrame.Angles(0, math.rad(st.ang), 0) * CFrame.new(-1.8, 0, 0) * ROT
			local fcf
			if st.mode == "swim" then
				local a = t * 3
				local p = base * Vector3.new(math.cos(a) * 1, math.sin(a) * 0.8, 0)
				local v = base:VectorToWorldSpace(Vector3.new(-math.sin(a), math.cos(a) * 0.8, 0))
				fcf = CFrame.lookAt(p, p + v)
			else
				fcf = CFrame.lookAt(st.fp, st.fp + st.d)
			end
			body.CFrame = fcf
			tail.CFrame = fcf * CFrame.new(0, 0, 0.9) * CFrame.Angles(0, math.sin(t * 20) * 0.5, 0)
			return t < L
		end, L)
		S.say(ring, "BLUB BLUB", c, 0.6)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude > 0.1 then
				st.d = d
			end
			d = st.d
			local A = S.ground(G.pos(u) + d * 3)
			local B = A + d * 24
			S.part({ size = Vector3.new(3.5, 0.06, 24), color = c, neon = true, transp = 0.55, life = 0.75, cf = S.face((A + B) / 2 + UP * 0.08, d) })
			S.warn(P, 3, 0.75, c)
			S.say(ring, "TOC TOC!", cB, 0.5)
			S.anim(0.4, function(a)
				st.knock = a
			end)
			local seen = {}
			S.seq({
				{ 0.45, function()
					S.anim(0.2, function(a)
						st.ang = -100 * S.ease.back(a)
					end)
				end },
				{ 0.75, function()
					if not (u.alive and u.root) then
						return
					end
					local O = G.pos(u) + d * 3.2 + UP * 2.6
					st.mode = "out"
					st.fp = O
					S.show("label", O + UP * 3, { tx = "PESCE A BORDO!", c = FISH, size = 1.2 })
					local jet = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.6, 1.6), color = c, neon = true, transp = 0.35, life = 1 })
					local last = O
					S.anim(0.4, function(a)
						local now = O + d * 24 * a
						st.fp = now
						local len = math.max(0.5, (now - O).Magnitude)
						jet.Size = Vector3.new(len, 1.6, 1.6)
						jet.CFrame = CFrame.lookAt((O + now) / 2, now) * ROT
						if u.alive then
							S.sweep(u, last, now, 2.4, 8 * k, { knock = 18, slow = 1.5, fx = item.fx, bag = bag }, seen)
						end
						last = now
					end, function()
						S.fade(jet, 0.3)
						S.fx("pop", { c = c, pos = st.fp, r = 3 })
						S.show("smoke", st.fp, { c = Color3.new(1, 1, 1), n = 5 })
					end)
				end },
				{ 1.3, function()
					local from = st.fp
					S.anim(0.5, function(a)
						if u.alive and u.root then
							local O = G.pos(u) + d * 3.2 + UP * 2.6
							st.fp = from:Lerp(O, a) + UP * 6 * a * (1 - a)
						end
					end, function()
						st.mode = "swim"
						S.say(ring, "BLUB!", c, 0.5)
						S.anim(0.2, function(a)
							st.ang = -100 * (1 - a)
						end)
					end)
				end },
				{ 2.2, function()
					for _, p in ipairs({ ring, glass, hatch, body, tail }) do
						S.fade(p, 0.35)
					end
				end },
			})
		end, "oblo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			porthole(ps, item)
		end,
	}
end
