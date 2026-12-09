-- RUPE (stella J, strike): la fila di roccia che scaraventa via spunta come sempre. In piu' dietro il
-- nemico sale una RUPE con l'erba in cima, e dalla cima cresce una lastra a STRAPIOMBO che gli si allunga
-- sopra la testa (la sua ombra e' l'avviso). Cadono sassolini, "CRIC... CRIC...", la lastra trema,
-- "CRAAAC!"... e gli piomba addosso tutta intera: "STRAPIOMBO!". Poi la rupe si sbriciola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(135, 125, 115)
	local GRASS = Color3.fromRGB(90, 170, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local rock = item.colors[1] or ROCK
			local grass = item.colors[2] or GRASS
			local c = G.fxColor(item.fx, Color3.fromRGB(240, 160, 60))
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local H, W, T = 9 * sz, 10 * sz, 3
			local R = 4.2 * sz
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Q = P + d * (R + 1.5)
				local st = { h = 0.2, L = 0.4, y = 0, jit = 0, tilt = 0 }
				local wall = S.part({ size = Vector3.new(W, 0.2, T), color = rock, mat = "Slate", life = 3.9 })
				local turf = S.part({ size = Vector3.new(W + 0.3, 0.5, T + 0.3), color = grass, mat = "Grass", life = 3.9 })
				local slab = S.part({ size = Vector3.new(W * 0.8, 1.6, 0.4), color = rock, mat = "Slate", transp = 1, life = 3.9 })
				local slabTurf = S.part({ size = Vector3.new(W * 0.8, 0.4, 0.4), color = grass, mat = "Grass", transp = 1, life = 3.9 })
				S.loop(function(dt, t)
					if not wall.Parent then
						return false
					end
					local face = S.face(Q, -d)
					wall.Size = Vector3.new(W, st.h, T)
					wall.CFrame = face * CFrame.new(0, st.h / 2, 0)
					turf.CFrame = face * CFrame.new(0, st.h + 0.2, 0)
					local j = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * st.jit
					local top = st.h - 0.8 - st.y
					local sc = face * CFrame.new(j.X, top, -st.L / 2 + T / 2 + j.Z) * CFrame.Angles(st.tilt, 0, 0)
					slab.Size = Vector3.new(W * 0.8, 1.6, st.L)
					slab.CFrame = sc
					slabTurf.Size = Vector3.new(W * 0.8, 0.4, st.L)
					slabTurf.CFrame = sc * CFrame.new(0, 1, 0)
					return S.alive(rec)
				end, 3.9)
				S.shake(Q, 1)
				S.anim(0.4, function(a)
					st.h = math.max(0.2, H * S.ease.back(a))
				end)
				S.seq({
					-- la lastra si allunga sopra il nemico
					{ 0.45, function()
						if not S.alive(rec) then
							return
						end
						slab.Transparency = 0
						slabTurf.Transparency = 0
						S.warn(P, R, 1.4, c)
						S.anim(0.7, function(a)
							st.L = 0.4 + (R + 1.5 + T / 2 + R * 0.6) * S.ease.out(a)
						end)
					end },
					-- sassolini che cadono
					{ 0.75, function()
						if not S.alive(rec) then
							return
						end
						S.say(P + UP * (H + 2), "CRIC... CRIC...", rock, 0.8)
						for i = 1, 4 do
							G.after(i * 0.12, function()
								if not S.alive(rec) then
									return
								end
								local q = P + Vector3.new(math.random() * 4 - 2, 0, math.random() * 4 - 2)
								local pb = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = rock, mat = "Slate", life = 0.8, cf = CFrame.new(q + UP * (H - 1)) })
								S.fly(pb, q + UP * (H - 1), q + UP * 0.3, 0.4, 0, function()
									S.fade(pb, 0.3)
								end, 1)
							end, "rupe sassolini")
						end
					end },
					{ 1.2, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, R, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						end
					end },
					-- trema
					{ 1.45, function()
						if not S.alive(rec) then
							return
						end
						st.jit = 0.25
						S.show("label", P + UP * (H + 3), { tx = "CRAAAC!", c = rock, size = 1.1 })
					end },
					-- e cade
					{ 1.9, function()
						if not S.alive(rec) then
							return
						end
						st.jit = 0
						S.anim(0.22, function(a)
							st.y = (H - 1.6) * a * a
							st.tilt = -0.15 * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "STRAPIOMBO!", c = c, size = 1.3 })
							S.fx("quake", { pos = P, r = R + 1 })
							S.show("props", P + UP, { mode = "wedge", c = rock, n = 8, size = 0.6 })
							S.hit(u, P, R + 0.3, 10 * k, { knock = 24, up = 6, stun = 0.7, fx = item.fx, bag = rec })
						end)
					end },
					-- la rupe si sbriciola
					{ 3.0, function()
						S.show("props", Q + UP * 3, { mode = "wedge", c = rock, n = 6, size = 0.7 })
						S.fade(wall, 0.5)
						S.fade(turf, 0.5)
						S.fade(slab, 0.5)
						S.fade(slabTurf, 0.5)
					end },
				})
			end, "rupe")
		end,
	}
end
