-- VESPAIO (stella N, build): il vespaio appeso che spara pungiglioni a raffica resta. In piu' sopra il
-- nemico spunta un ramo con un secondo nido di carta che dondola ("BZZ? BZZ?", il cerchio e' l'avviso).
-- "TIC!": il filo si spezza e il nido gli cade in testa come un CAPPELLO NUOVO, che lo stordisce e lo
-- incolla. Dentro le vespe si arrabbiano: il nido trema e si gonfia ("BZZZZZ!!", secondo cerchio) finche'
-- "POP!" scoppia e le vespe schizzano fuori in tutte le direzioni, sbalzandolo via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(215, 200, 170)
	local BARK = Color3.fromRGB(110, 80, 50)
	local WASP = Color3.fromRGB(255, 200, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PAPER
			local cG = item.colors[2] or Color3.fromRGB(150, 150, 150)
			local c = G.fxColor(item.fx, WASP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local hook = P + UP * 14
				local L = 3.6
				local branch = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.8, 0.8), color = BARK, mat = "Wood", life = 1.4, cf = CFrame.new(hook) })
				local str = S.part({ size = Vector3.new(0.1, 3, 0.1), color = cG, life = L })
				local nest = S.part({ shape = "Ball", size = Vector3.new(2.8, 3.6, 2.8), color = cP, mat = "Fabric", life = L })
				local bands = {
					S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.9, 2.9), color = cG, life = L }),
					S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = cG, life = L }),
				}
				local hole = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(30, 25, 20), life = L })
				local wasps = {}
				for i = 1, 3 do
					wasps[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.9), color = WASP, neon = true, life = L })
				end
				local st = { pos = hook - UP * 4, swing = true, sc = 1, shake = 0, follow = nil, orbit = 1.8 }
				S.loop(function(dt, t)
					if not nest.Parent then
						return false
					end
					if st.swing then
						local a = math.sin(t * 5) * 0.35
						st.pos = hook + Vector3.new(math.sin(a), -math.cos(a), 0) * 4
						str.CFrame = CFrame.lookAt((hook + st.pos) / 2, st.pos) * CFrame.Angles(math.pi / 2, 0, 0)
					elseif st.follow and st.follow.alive then
						st.pos = G.pos(st.follow) + UP * 3.4
					end
					local jit = Vector3.new(math.sin(t * 50), 0, math.cos(t * 47)) * 0.15 * st.shake
					local cf = CFrame.new(st.pos + jit)
					nest.Size = Vector3.new(2.8, 3.6, 2.8) * st.sc
					nest.CFrame = cf
					bands[1].CFrame = cf * CFrame.new(0, 0.5 * st.sc, 0) * CFrame.Angles(0, 0, math.pi / 2)
					bands[2].CFrame = cf * CFrame.new(0, -0.6 * st.sc, 0) * CFrame.Angles(0, 0, math.pi / 2)
					bands[1].Size = Vector3.new(0.3, 2.9, 2.9) * st.sc
					bands[2].Size = Vector3.new(0.3, 2.6, 2.6) * st.sc
					hole.CFrame = cf * CFrame.new(0, -1.5 * st.sc, 0)
					for i = 1, 3 do
						local a = t * 9 + i * 2.1
						if wasps[i].Parent and not st.burst then
							wasps[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a), math.sin(a * 0.7) * 0.6, math.sin(a)) * st.orbit * st.sc)
						end
					end
					return true
				end, L)
				S.say(nest, "BZZ? BZZ?", WASP, 0.7)
				S.warn(P, 3.5, 0.95, c)
				S.seq({
					{ 0.6, function()
						st.swing = false
						S.show("label", hook + UP * 1.5, { tx = "TIC!", c = cG, size = 0.9 })
						S.fade(str, 0.1)
						S.fade(branch, 0.6)
						local from = st.pos
						S.anim(0.35, function(a)
							st.pos = from:Lerp(P + UP * 3.4, a * a)
						end)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CAPPELLO NUOVO!", c = cP, size = 1.2 })
						local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
						if list[1] then
							st.follow = list[1].u
							S.status(list[1].u, "glue", 1.4)
						end
					end },
					{ 1.35, function()
						local Q = S.ground(st.pos)
						st.follow = nil
						S.say(nest, "BZZZZZ!!", WASP, 0.7)
						S.warn(Q, 5.5, 0.75, c)
						st.Q = Q
						S.anim(0.75, function(a)
							st.shake = a * 4
							st.sc = 1 + 0.45 * a
							st.orbit = 1.8 - 0.8 * a
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = st.Q or P
						st.burst = true
						S.show("label", Q + UP * 8, { tx = "POP!", c = WASP, size = 1.4 })
						S.show("props", st.pos, { c = cP, c2 = cG, n = 12, mode = "wedge" })
						S.fx("pop", { c = WASP, pos = st.pos, r = 4 })
						S.hit(u, Q, 5.5, 8 * k, { knock = 20, up = 10, fx = item.fx, bag = rec })
						S.fade(nest, 0.1)
						S.fade(hole, 0.1)
						S.fade(bands[1], 0.1)
						S.fade(bands[2], 0.1)
						for i = 1, 3 do
							local a = i * math.pi * 2 / 3
							S.fly(wasps[i], st.pos, st.pos + Vector3.new(math.cos(a), 0.5, math.sin(a)) * 14, 0.6, 2, function()
								S.fade(wasps[i], 0.2)
							end)
						end
					end },
				})
			end, "vespaio")
		end,
	}
end
