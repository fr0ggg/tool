-- PUNTASPILLI (stella L, trap): gli spilli sparsi a terra restano. In piu' accanto al nemico cade il
-- puntaspilli-pomodoro gigante con la sua FRAGOLINA legata a un filo: "GIRA, FRAGOLINA!". La fragolina
-- prende a girare attorno al cuscino come una fionda (l'anello a terra e' l'avviso) e passa due volte
-- sul nemico. Poi "TAC!": il filo si spezza e la fragolina gli piomba in testa, "PUNTO E BASTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOMATO = Color3.fromRGB(215, 40, 40)
	local LEAF = Color3.fromRGB(60, 150, 60)
	local STRAW = Color3.fromRGB(235, 60, 80)
	local THREAD = Color3.fromRGB(245, 240, 225)
	local HEADS = { Color3.fromRGB(250, 210, 40), Color3.fromRGB(60, 140, 240), Color3.fromRGB(250, 250, 250), Color3.fromRGB(240, 120, 200) }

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or TOMATO
			local cS = item.colors[2] or Color3.fromRGB(200, 200, 210)
			local c = G.fxColor(item.fx, STRAW)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(E, G.pos(u))
				if d.Magnitude < 0.1 then
					d = -dir
				end
				local C = S.ground(E + d * 4)
				local R = 4.5
				local L = 3.4
				local cush = S.part({ shape = "Ball", size = Vector3.new(4, 3.2, 4), color = cT, mat = "Fabric", life = L })
				local leaf = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = LEAF, mat = "Fabric", life = L })
				local pins, heads = {}, {}
				for i = 1, 4 do
					pins[i] = S.part({ size = Vector3.new(0.15, 2, 0.15), color = cS, mat = "Metal", life = L })
					heads[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = HEADS[i], life = L })
				end
				local straw = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), color = STRAW, mat = "Fabric", life = L })
				local thread = S.part({ size = Vector3.new(0.12, 0.12, 0.1), color = THREAD, neon = true, life = L })
				local st = { y = 14, ang = 0, r = 0.6, free = false, wob = 0 }
				local function strawPos()
					return C + UP * 1.3 + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.r
				end
				S.loop(function(dt, t)
					if not cush.Parent then
						return false
					end
					local base = CFrame.new(C + UP * (1.6 + st.y))
					cush.CFrame = base
					leaf.CFrame = base * CFrame.new(0, 1.55, 0) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 4 do
						local a = i * math.pi / 2 + 0.4
						local tilt = 0.5 + math.sin(t * 30 + i) * 0.15 * st.wob
						local cf = base * CFrame.Angles(0, a, 0) * CFrame.Angles(0, 0, tilt) * CFrame.new(0, 2, 0)
						pins[i].CFrame = cf
						heads[i].CFrame = cf * CFrame.new(0, 1, 0)
					end
					if not st.free and straw.Parent then
						local sp = strawPos() + UP * st.y
						straw.CFrame = CFrame.new(sp)
						local a0 = C + UP * (1.6 + st.y)
						thread.Size = Vector3.new(0.12, 0.12, math.max(0.1, (sp - a0).Magnitude))
						thread.CFrame = CFrame.lookAt((a0 + sp) / 2, sp + UP * 0.001)
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.y = 14 * (1 - S.ease.bounce(a))
				end, function()
					S.fx("thud", { pos = C, r = 3 })
				end)
				S.seq({
					{ 0.45, function()
						S.say(cush, "GIRA, FRAGOLINA!", c, 1)
						S.warn(C, R + 1.5, 0.7, c)
						st.wob = 1
						S.anim(0.7, function(a)
							st.r = 0.6 + (R - 0.6) * a
							st.ang = st.ang + 0.15 * a
						end)
					end },
					{ 1.15, function()
						S.warn(C, R + 1.5, 0.9, c)
						local seen, lap, prev = {}, 0, strawPos()
						local a0 = st.ang
						S.anim(0.9, function(a)
							if not (S.alive(rec) and u.alive) then
								return
							end
							st.ang = a0 + a * math.pi * 4
							local l = math.floor(a * 2)
							if l ~= lap then
								lap = l
								seen = {}
							end
							local cur = strawPos()
							S.sweep(u, prev, cur, 2, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
							prev = cur
						end)
					end },
					{ 2.1, function()
						if not straw.Parent then
							return
						end
						st.free = true
						st.wob = 0
						S.fade(thread, 0.1)
						S.show("label", C + UP * 5, { tx = "TAC!", c = THREAD, size = 0.9 })
						local T = S.ground(e and e.alive and G.pos(e) or E)
						S.warn(T, 3, 0.6, c)
						S.fly(straw, straw.Position, T + UP * 0.8, 0.6, 7, nil, 2)
						G.after(0.6, function()
							S.fade(cush, 0.5)
							S.fade(leaf, 0.5)
							for i = 1, 4 do
								S.fade(pins[i], 0.4)
								S.fade(heads[i], 0.4)
							end
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 6, { tx = "PUNTO E BASTA!", c = c, size = 1.2 })
							S.fx("pop", { c = c, pos = T + UP * 1.5, r = 3 })
							S.hit(u, T, 3, 7 * k, { knock = 10, up = 18, fx = item.fx, bag = rec })
							S.fade(straw, 0.4)
						end, "puntaspilli fragola")
					end },
				})
			end, "puntaspilli")
		end,
	}
end
