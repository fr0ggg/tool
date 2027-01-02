-- PINO (stella G, sradica): il pino spunta dal terreno davanti a te e si piega all'indietro come una molla
-- gigante, con la cima quasi a terra ("CRIIIC..."), mentre in punta gli crescono tre grosse pigne.
-- Attorno al nemico si accendono tre cerchi verdi: "TWANG!" il pino scatta in avanti e spara le pigne a
-- parabola, che scoppiano in schegge e aghi. Poi oscilla ancora ("BOING BOING") e torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CONE = Color3.fromRGB(130, 85, 45)
	local NEEDLE = Color3.fromRGB(60, 140, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or NEEDLE)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local H = 12 * sz
			local base = S.ground(G.pos(u) + dir * 4)
			local tree = S.model(item, { height = H })
			S.remove(tree, 4.4)
			local st = { ang = 0, rise = -H, d = dir }
			local cones, flying = {}, {}
			local function tip()
				local cf = S.face(base + UP * st.rise, st.d) * CFrame.Angles(st.ang, 0, 0)
				return cf, (cf * CFrame.new(0, H * 0.92, 0)).Position
			end
			local function put()
				if not tree.Parent then
					return
				end
				local cf, tp = tip()
				S.place(tree, cf)
				for i = 1, #cones do
					if cones[i].Parent and not flying[i] then
						local a = i * 2.1
						cones[i].CFrame = CFrame.new(tp + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.1 * sz)
					end
				end
			end
			S.fx("uproot", { pos = base, r = 4 })
			S.anim(0.35, function(a)
				st.rise = -H * (1 - S.ease.out(a))
				put()
			end)
			local P
			local spots = {}
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = e and S.ground(G.pos(e)) or S.ground(base + dir * 18)
					st.d = G.flatDir(base, P)
				end },
				-- si piega all'indietro e carica le pigne
				{ 0.4, function()
					if not S.alive(rec) then
						return
					end
					S.say(tree, "CRIIIC...", CONE, 0.9)
					for i = 1, 3 do
						cones[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 2, 1.6) * sz, color = item.colors[2] or CONE, mat = "Wood", life = 3 })
					end
					S.anim(0.7, function(a)
						st.ang = math.rad(72) * S.ease.out(a)
						put()
					end)
					local side = Vector3.new(-st.d.Z, 0, st.d.X)
					spots = { P, S.ground(P + side * 5 + st.d * 2), S.ground(P - side * 5 + st.d * 2) }
					for i = 1, 3 do
						S.warn(spots[i], 3.5, 1.1, c)
					end
				end },
				-- TWANG! le pigne partono
				{ 1.5, function()
					if not (S.alive(rec) and tree.Parent) then
						return
					end
					S.show("label", base + UP * (H * 0.6), { tx = "TWANG!", c = c, size = 1.2 })
					local _, tp = tip()
					for i = 1, 3 do
						flying[i] = true
						local cone, at = cones[i], spots[i]
						S.fly(cone, tp, at + UP * 0.8, 0.45, 9, function()
							S.remove(cone)
							if not S.alive(rec) then
								return
							end
							S.fx("pop", { pos = at, r = 3.5, c = CONE })
							S.show("props", at + UP, { mode = "wedge", c = NEEDLE, n = 6, size = 0.3 })
							S.hit(u, at, 3.5, ((i == 1) and 9 or 6) * k, { knock = 20, up = 10, fx = item.fx, bag = rec })
						end, 2)
					end
					-- oscillazione della molla che si smorza
					S.loop(function(dt, t)
						if not tree.Parent or t > 1.4 then
							return false
						end
						st.ang = math.rad(72) * math.exp(-3 * t) * math.cos(t * 13)
						put()
						return true
					end, 1.5)
				end },
				{ 2.2, function()
					if tree.Parent then
						S.say(tree, "BOING BOING", NEEDLE, 0.8)
					end
				end },
				-- torna sotto terra
				{ 3.4, function()
					if not tree.Parent then
						return
					end
					S.fx("uproot", { pos = base, r = 4 })
					S.anim(0.5, function(a)
						st.rise = -H * a * a
						put()
					end, function()
						S.remove(tree)
					end)
				end },
			})
		end,
	}
end
