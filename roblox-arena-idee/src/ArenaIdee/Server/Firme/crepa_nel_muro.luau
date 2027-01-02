-- CREPA NEL MURO (stella Q, strike): la crepa che corre lungo il pavimento resta. In piu' parte una seconda
-- crepa da cartone animato, tutta a zig-zag, che corre fino al nemico "ZIG! ZAG!" e gli disegna un cerchio
-- attorno (il cerchio e' l'avviso): "CRIC-CRAC!". Il pezzo di pavimento ritagliato salta su come il tappo di
-- un barattolo, "POP!", e lo lancia in aria. Poi torna giu' al suo posto e la crepa diventa bianca: "STUCCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 38, 36)
	local PATCH = Color3.fromRGB(240, 238, 230)
	local FLOOR = Color3.fromRGB(150, 150, 145)
	local NZ, NR = 8, 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cD = item.colors[2] or DARK
				local cF = item.colors[1] or FLOOR
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 180, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local R = 3.3
				local L = 3.2
				local cracks = {}
				-- segmento di crepa piatto da a a b
				local function seg(a, b, t)
					G.after(t, function()
						local m = (a + b) / 2 + UP * 0.08
						local p = S.part({ size = Vector3.new(0.35, 0.12, (b - a).Magnitude + 0.3), color = cD, life = L - t })
						p.CFrame = CFrame.lookAt(m, m + (b - a))
						cracks[#cracks + 1] = p
					end, "crepa_nel_muro")
				end
				local A = O + d * 3
				local Z = P - d * R
				local prev = A
				for i = 1, NZ do
					local q = A:Lerp(Z, i / NZ)
					if i < NZ then
						q = q + side * ((i % 2) * 2 - 1) * 1.1
					end
					seg(prev, q, i * 0.05)
					prev = q
				end
				S.say(A:Lerp(Z, 0.5) + UP * 3, "ZIG! ZAG!", cD, 0.5)
				S.warn(P, R + 0.4, 1.05, c)
				-- cerchio a zig-zag attorno al nemico
				local a0 = math.atan2(-d.Z, -d.X)
				prev = Z
				for i = 1, NR do
					local an = a0 + i * math.pi * 2 / NR
					local rr = R + ((i % 2) * 2 - 1) * 0.45
					if i == NR then
						rr = R
					end
					local q = P + Vector3.new(math.cos(an), 0, math.sin(an)) * rr
					seg(prev, q, 0.45 + i * 0.045)
					prev = q
				end
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.8, R * 2 - 0.4, R * 2 - 0.4), color = cF, mat = "Concrete", life = L })
				local st = { y = -0.5, tilt = 0, wob = 0 }
				S.loop(function(dt, t)
					if not lid.Parent then
						return false
					end
					lid.CFrame = CFrame.new(P + UP * st.y) * CFrame.Angles(st.tilt + math.sin(t * 40) * st.wob, 0, math.pi / 2)
					return true
				end, L)
				S.seq({
					{ 0.9, function()
						S.show("label", P + UP * 5, { tx = "CRIC-CRAC!", c = cD, size = 0.9 })
						st.wob = 0.05
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.show("label", P + UP * 7, { tx = "POP!", c = c, size = 1.3 })
						S.anim(0.25, function(a)
							st.y = -0.5 + 3.5 * S.ease.out(a)
							st.tilt = 0.5 * a
						end)
						S.show("props", P + UP, { mode = "cube", c = cF, n = 8, size = 0.4 })
						S.hit(u, P, R + 0.4, 9 * k, { knock = 4, up = 20, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 1.75, function()
						S.anim(0.35, function(a)
							st.y = 3 - 3.4 * S.ease.bounce(a)
							st.tilt = 0.5 * (1 - a) + math.pi * 2 * a
						end, function()
							S.show("label", P + UP * 2, { tx = "TUNK!", c = cF, size = 0.7 })
						end)
					end },
					{ 2.3, function()
						S.say(P + UP * 4, "STUCCATO!", PATCH, 0.8)
						S.show("sparkle", P + UP, { c = PATCH, n = 8 })
						for i = 1, #cracks do
							if cracks[i].Parent then
								cracks[i].Color = PATCH
							end
						end
					end },
					{ 2.8, function()
						for i = 1, #cracks do
							if cracks[i].Parent then
								S.fade(cracks[i], 0.3)
							end
						end
						S.fade(lid, 0.3)
					end },
				})
			end, "crepa_nel_muro")
		end,
	}
end
