-- SPAGHETTI (stella C, trappola): un piatto di spaghetti atterra davanti a te e una forchetta si pianta
-- nel mezzo e comincia ad arrotolare ("ARROTOLO..."). Sui nemici vicini si accende un filo giallo di
-- mira: poi gli spaghetti scattano fuori come lacci e li legano ("LEGATO!"), restando tesi fra il piatto
-- e loro. Dietro al piatto cade una POLPETTA gigante: la sua corsia si accende, e rotola dritta sui
-- nemici legati travolgendoli. In fondo si spiaccica lasciando una macchia di sugo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTA = Color3.fromRGB(250, 220, 120)
	local MEAT = Color3.fromRGB(120, 65, 35)
	local SAUCE = Color3.fromRGB(200, 35, 25)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local pasta = G.fxColor(item.fx, item.colors[1] or PASTA)
			local sauce = item.colors[2] or SAUCE
			dir = dir or S.dir(u)
			local base = S.ground(G.pos(u) + dir * 5)
			local plate = S.model(item, { height = 1.2 })
			S.place(plate, S.face(base + UP * 10, dir))
			S.fly(plate, base + UP * 10, base, 0.3, 0)
			S.remove(plate, 8)
			local top = base + UP * 1

			-- la forchetta che gira nel piatto
			local handle = S.part({ size = Vector3.new(0.18, 2.6, 0.18), color = STEEL, mat = "Metal", life = 8 })
			local prongs = S.part({ size = Vector3.new(0.6, 0.5, 0.12), color = STEEL, mat = "Metal", life = 8 })
			local twirl = 0
			local fork = true
			S.loop(function(dt, t)
				if not (fork and S.alive(rec) and handle.Parent) then
					S.remove(handle)
					S.remove(prongs)
					return false
				end
				twirl = twirl + dt * 9
				local cf = CFrame.new(top + UP * 1.6) * CFrame.Angles(0, twirl, 0.25)
				handle.CFrame = cf
				prongs.CFrame = cf * CFrame.new(0, -1.4, 0)
				return true
			end, 8)
			G.after(0.3, function()
				S.say(top + UP * 3, "ARROTOLO...", pasta, 1)
			end, "spaghetti")

			-- 1) fili di mira sui nemici vicini, poi i lacci
			local tied = {}
			G.after(0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local list = G.targets(u.team, top, 26)
				for i = 1, math.min(#list, 3) do
					local t = list[i].u
					local at = S.ground(G.pos(t))
					S.show("beamto", at, { from = top, c = pasta, size = 0.12, dur = 0.7 })
					S.warn(at, 3.5, 0.7, pasta)
					G.after(0.7, function()
						if not (S.alive(rec) and u.alive and t.alive) then
							return
						end
						local strand = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.3, 0.3), color = pasta, life = 4 })
						local tp = G.pos(t)
						local caught = Vector3.new(tp.X - at.X, 0, tp.Z - at.Z).Magnitude < 4
						local t0 = G.now()
						S.loop(function(dt, tt)
							if not (strand.Parent and S.alive(rec)) then
								S.remove(strand)
								return false
							end
							-- prima scatta in avanti, poi resta teso sul nemico legato
							local reach = math.min(1, tt / 0.2)
							local goal = caught and t.alive and (G.pos(t) + UP * 0.5) or (at + UP * 0.5)
							local p = top:Lerp(goal, reach)
							local d = (p - top).Magnitude
							strand.Size = Vector3.new(math.max(0.1, d), 0.3, 0.3)
							strand.CFrame = CFrame.lookAt((top + p) / 2, p) * CFrame.Angles(0, math.pi / 2, 0)
							if tt > (caught and 2.6 or 0.5) then
								S.fade(strand, 0.3)
								if caught and t.alive then
									S.say(G.pos(t) + UP * 3, "SNAP!", pasta, 0.5)
								end
								return false
							end
							return true
						end, 4)
						if caught then
							tied[#tied + 1] = t
							S.hitOne(u, t, 4 * k, { knock = 0, fx = item.fx, bag = rec })
							S.status(t, "glue", 2.4, 1, u)
							S.show("ring", t, { c = pasta, n = 3, r = 2 })
							S.say(G.pos(t) + UP * 3.5, "LEGATO!", pasta, 0.9)
						end
					end, "spaghetti")
				end
			end, "spaghetti")

			-- 2) la polpetta gigante
			G.after(2.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				fork = false
				local aimAt = tied[1] and G.pos(tied[1]) or nil
				local e = aimAt or (S.enemy(u, 35) and G.pos(S.enemy(u, 35))) or (base + dir * 20)
				local lane = G.flatDir(base, e)
				if lane.Magnitude < 0.01 then
					lane = dir
				end
				local R = 2.2 * math.clamp(item.size or 1, 0.8, 1.8)
				local from = S.ground(base - lane * 3)
				local dist = math.clamp((Vector3.new(e.X, 0, e.Z) - Vector3.new(base.X, 0, base.Z)).Magnitude + 10, 16, 36)
				local to = S.ground(base + lane * dist)
				for i = 0, 4 do
					S.warn(S.ground(from:Lerp(to, i / 4)), R + 0.5, 0.9, MEAT)
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = MEAT, mat = "Sand", life = 4 })
				local blob = S.part({ shape = "Ball", size = Vector3.new(R * 1.2, R * 0.5, R * 1.2), color = sauce, mat = "Glass", life = 4 })
				S.say(from + UP * (R * 2 + 2), "POLPETTA!", MEAT, 1)
				-- cade dall'alto dietro al piatto
				S.anim(0.6, function(a)
					local p = from + UP * (R + 22 * (1 - a * a))
					ball.CFrame = CFrame.new(p)
					blob.CFrame = CFrame.new(p + UP * R * 0.85)
				end, function()
					S.shake(from, 0.8)
					local seen = {}
					local last = from + UP * R
					local spin = 0
					G.after(0.3, function()
						S.anim(dist / 30, function(a, dt)
							if not ball.Parent then
								return
							end
							local p = from:Lerp(to, a) + UP * R
							spin = spin + dt * 30 / R
							ball.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(Vector3.new(lane.Z, 0, -lane.X), spin)
							blob.CFrame = ball.CFrame * CFrame.new(0, R * 0.85, 0)
							if u.alive and S.alive(rec) then
								S.sweep(u, last, p, R, 12 * k, { knock = 55, up = 25, fx = item.fx, bag = rec }, seen)
							end
							last = p
						end, function()
							S.show("label", to + UP * 3, { tx = "SPLOF!", c = sauce, size = 1.2 })
							S.show("props", to, { mode = "ball", c = sauce, c2 = MEAT, n = 10, r = 6, size = 0.5 })
							S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 3, R * 3), color = sauce, mat = "Glass",
								cf = CFrame.new(to + UP * 0.07) * FLAT, life = 2.5 })
							S.fade(ball, 0.4)
							S.fade(blob, 0.4)
						end)
					end, "spaghetti")
				end)
			end, "spaghetti")
		end,
	}
end
