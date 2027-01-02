-- ANTIMATERIA (stella I, bomb): accanto al nemico cadono due palline gemelle, una bianca di materia e una
-- magenta di antimateria, che non si possono proprio toccare: "STAMMI LONTANA!" "MA IO TI VOGLIO BENE!".
-- Si rincorrono in tondo attorno a lui stringendo sempre di piu' il giro (e chi tagliano si scotta), finche'
-- si abbracciano al centro: lampo bianco, "ANNICHILAZIONE!", e chi e' nel mezzo vede tutto bianco e vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local MAGENTA = Color3.fromRGB(255, 60, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or MAGENTA)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local R0 = 7 * sz
			local cols = { item.colors[1] or WHITE, c }
			local orbs, glows = {}, {}
			for i = 1, 2 do
				orbs[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = cols[i], neon = true, life = 3, cf = CFrame.new(u.root.Position + UP * 3) })
				glows[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4) * sz, color = cols[i], neon = true, transp = 0.75, life = 3 })
			end
			local st = { r = R0, ang = 0, P = nil, run = false }
			local seen = { {}, {} }
			local function place(i)
				local a = st.ang + (i - 1) * math.pi
				return st.P + Vector3.new(math.cos(a) * st.r, 2.4, math.sin(a) * st.r)
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					st.P = e and S.ground(G.pos(e)) or S.front(u, 16)
					local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R0 * 2, R0 * 2), color = c, neon = true, transp = 0.8, life = 2.3,
						cf = CFrame.new(st.P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					S.warn(st.P, R0, 2, c)
					for i = 1, 2 do
						S.fly(orbs[i], orbs[i].Position, place(i), 0.35, 4)
					end
					G.after(0.4, function()
						S.say(orbs[1], "STAMMI LONTANA!", cols[1], 0.8)
						S.say(orbs[2], "MA IO TI VOGLIO BENE!", cols[2], 0.8)
						st.run = true
					end, "antimateria")
					S.anim(2, function(a)
						if ring.Parent then
							ring.Size = Vector3.new(0.12, R0 * 2 * (1 - a * 0.85), R0 * 2 * (1 - a * 0.85))
						end
					end)
				end },
			})
			-- il girotondo che si stringe
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and orbs[1].Parent) then
					return false
				end
				if not st.run then
					return true
				end
				local spin = math.min(1, (t - 0.65) / 1.6)
				st.ang = st.ang + dt * (4 + spin * 8)
				st.r = R0 * math.max(0, 1 - math.max(0, t - 0.95) / 1.3)
				for i = 1, 2 do
					local last = orbs[i].Position
					local p = place(i)
					orbs[i].CFrame = CFrame.new(p)
					glows[i].CFrame = CFrame.new(p)
					if t > 0.95 then
						S.sweep(u, last, p, 1.6, 3 * k, { knock = 10, burn = 1, fx = item.fx, bag = rec }, seen[i])
					end
				end
				return st.r > 0.05
			end, 2.6)
			G.after(1.6, function()
				if st.P then
					S.warn(st.P, R0 * 0.8, 0.65, WHITE)
				end
			end, "antimateria")
			-- l'abbraccio: ANNICHILAZIONE!
			G.after(2.3, function()
				for i = 1, 2 do
					S.remove(orbs[i])
					S.remove(glows[i])
				end
				if not (S.alive(rec) and u.alive and st.P) then
					return
				end
				local P = st.P
				S.show("label", P + UP * 8, { tx = "ANNICHILAZIONE!", c = WHITE, size = 1.4 })
				S.show("flash", P, { c = WHITE, r = 30 })
				S.show("ring", P + UP, { c = c, r = R0, n = 2 })
				S.fx("nova", { big = true, c = WHITE, pos = P, r = R0 })
				S.shake(P, 1)
				local n, list = S.hit(u, P, R0 * 0.8, 13 * k, { knock = 40, up = 20, stun = 0.5, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.show("tint", list[j].u, { c = WHITE, dur = 0.8 })
				end
				G.after(0.5, function()
					S.show("glyphs", P + UP * 2, { tx = "+-", c = c, n = 8, mode = "rise" })
				end, "antimateria")
			end, "antimateria")
		end,
	}
end
