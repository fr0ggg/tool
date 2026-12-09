-- PESCE PAGLIACCIO (stella E, arma): le bolle normali restano. In piu' sulla tua spalla spunta un
-- anemone rosa che ondeggia, con il pesciolino nascosto dentro. Ogni due colpi il pesce sbuca
-- ("BLUB!") e sputa una grossa bolla a strisce: se prende qualcuno scoppia e lo fa girare. Se manca,
-- resta a galleggiare come una mina (massimo tre): quando un nemico le passa vicino si gonfia e
-- lampeggia (cerchio 0,5 s) e poi "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local ORANGE = Color3.fromRGB(255, 120, 20)
	local WHITE = Color3.new(1, 1, 1)

	local function setup(ps, item, w)
		local u = ps.unit
		local st = { bubbles = {}, peek = 0 }
		w.clown = st
		st.parts = {}
		for i = 1, 5 do
			st.parts[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.22, 0.22), color = PINK, neon = (i % 2 == 0) })
		end
		st.fish = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.5, 0.9), color = item.colors[1] or ORANGE })
		st.band = S.part({ size = Vector3.new(0.72, 0.52, 0.15), color = WHITE })
		S.loop(function(dt, t)
			local alive = u.alive and u.root and ps.weapon == w
			if not alive or t > 40 then
				for i = 1, 5 do
					S.remove(st.parts[i])
				end
				S.remove(st.fish)
				S.remove(st.band)
				for i = 1, #st.bubbles do
					S.remove(st.bubbles[i].p)
					S.remove(st.bubbles[i].s)
				end
				return false
			end
			-- l'anemone sulla spalla che ondeggia e il pesce che sbuca
			local sh = u.root.CFrame * CFrame.new(1.3, 1.8, 0)
			for i = 1, 5 do
				local ang = i * 1.25
				local sway = math.sin(t * 4 + i) * 0.35
				st.parts[i].CFrame = sh * CFrame.new(math.cos(ang) * 0.25, 0.4, math.sin(ang) * 0.25) * CFrame.Angles(math.cos(ang) * 0.4 + sway, 0, math.pi / 2 + math.sin(ang) * 0.4)
			end
			st.peek = math.max(0, st.peek - dt)
			local fcf = sh * CFrame.new(0, 0.2 + math.min(1, st.peek * 3) * 0.9, 0) * CFrame.Angles(0, t * 2, 0)
			st.fish.CFrame = fcf
			st.band.CFrame = fcf
			-- le bolle: volano, poi galleggiano come mine
			for i = #st.bubbles, 1, -1 do
				local b = st.bubbles[i]
				b.age = b.age + dt
				local done = false
				if not b.p.Parent then
					done = true
				elseif b.fly then
					local np = b.pos + b.vel * dt
					local hits = S.sweep(u, b.pos, np, 1.3, 5 * S.mul(item), { knock = 10, fx = item.fx, bag = w })
					b.pos = np
					if #hits > 0 then
						S.status(hits[1], "confuse", 1.2, 1, u)
						S.show("label", np + UP * 2, { tx = "POP!", c = PINK })
						done = true
					elseif b.age > 0.45 then
						b.fly, b.age = false, 0
					end
				elseif b.trig then
					b.trig = b.trig - dt
					b.p.Size = Vector3.new(2, 2, 2) * (1 + (0.5 - b.trig))
					b.p.Transparency = (math.floor(b.trig * 16) % 2 == 0) and 0.2 or 0.6
					if b.trig <= 0 then
						S.fx("pop", { pos = b.pos, r = 3.5, c = PINK })
						local _, list = S.hit(u, b.pos, 3.5, 6 * S.mul(item), { knock = 20, fx = item.fx, bag = w })
						for j = 1, #list do
							S.status(list[j].u, "confuse", 1.5, 1, u)
						end
						S.show("label", b.pos + UP * 2, { tx = "POP!", c = PINK, size = 1.2 })
						done = true
					end
				elseif b.age > 6 then
					done = true
				elseif b.age > 0.5 and #S.targets(u.team, S.ground(b.pos), 3) > 0 then
					b.trig = 0.5
					S.warn(S.ground(b.pos), 3.5, 0.5, PINK)
				else
					b.pos = b.pos + UP * math.sin(t * 3 + i) * dt * 0.6
				end
				if done then
					S.remove(b.p)
					S.remove(b.s)
					table.remove(st.bubbles, i)
				elseif b.p.Parent then
					b.p.CFrame = CFrame.new(b.pos) * CFrame.Angles(0, t * 1.5, 0.4)
					b.s.CFrame = b.p.CFrame
					b.s.Size = Vector3.new(0.3, b.p.Size.Y * 1.02, b.p.Size.Z * 1.02)
				end
			end
			return true
		end, 40)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.root) then
				return
			end
			if not w.clown then
				setup(ps, item, w)
			end
			local st = w.clown
			if (w.n or 1) % 2 ~= 0 then
				return
			end
			st.peek = 1
			S.say(st.fish, "BLUB!", ORANGE, 0.5)
			if #st.bubbles >= 3 then
				local old = table.remove(st.bubbles, 1)
				S.remove(old.p)
				S.remove(old.s)
			end
			local look = S.dir(u, ps.aim)
			local from = G.pos(u) + UP * 2 + look * 1.5
			local p = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = item.colors[1] or ORANGE, transp = 0.45, mat = "Glass" })
			local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.05, 2.05), color = WHITE, transp = 0.2 })
			S.remove(p, 8)
			S.remove(stripe, 8)
			st.bubbles[#st.bubbles + 1] = { p = p, s = stripe, pos = from, vel = look * 40, fly = true, age = 0 }
		end,
	}
end
