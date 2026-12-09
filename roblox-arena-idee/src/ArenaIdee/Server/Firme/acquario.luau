-- ACQUARIO (stella E, lancio): sollevi sopra la testa una vasca di vetro con l'acqua che sciaborda e un
-- pesciolino arancione dentro ("BLUB?"). La lanci sul cerchio del nemico: "SPLASH!", vetri e un'ondata
-- che spinge via e fa scivolare chi e' vicino. Il pesciolino resta a saltellare nella pozza e soffia bolle
-- che vanno piano verso il nemico: chi le tocca le fa scoppiare e rallenta. Alla fine "PLIC!", si tuffa e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 245)
	local WATER = Color3.fromRGB(70, 150, 225)
	local FISH = Color3.fromRGB(255, 140, 30)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local wc = G.fxColor(item.fx, item.colors[2] or WATER)
			local fc = item.colors[3] or FISH
			local tank = S.part({ size = Vector3.new(2.4, 1.8, 1.6) * sz, color = item.colors[1] or GLASS, mat = "Glass", transp = 0.6, life = 6 })
			local water = S.part({ size = Vector3.new(2.2, 1.2, 1.4) * sz, color = wc, transp = 0.35, life = 6 })
			local fish = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.45, 0.8) * sz, color = fc, life = 6 })
			local tail = S.part({ shape = "Wedge", size = Vector3.new(0.1, 0.5, 0.4) * sz, color = fc, life = 6 })
			local st = { mode = "held", pos = G.pos(u), bubbles = {} }
			-- le bolle vanno piano verso il nemico piu' vicino; chi le tocca le fa scoppiare
			local function bubbles(dt)
				for i = #st.bubbles, 1, -1 do
					local b = st.bubbles[i]
					b.t = b.t + dt
					local e = G.nearestEnemy(u.team, b.p, 16)
					if e then
						b.p = b.p + G.flatDir(b.p, G.pos(e)) * 6 * dt
					end
					b.p = b.p + UP * math.sin(b.t * 5) * dt
					local done = not b.part.Parent or b.t > 2.5 or not u.alive
					if not done then
						b.part.CFrame = CFrame.new(b.p)
						if b.t > 0.6 and e and (G.pos(e) - b.p).Magnitude < 2.6 then
							S.show("label", b.p + UP * 2, { tx = "POP!", c = wc, size = 0.6 })
							S.hitOne(u, e, 2 * k, { knock = 0, bag = rec })
							S.status(e, "slow", 1.5, 0.5, u)
							done = true
						end
					end
					if done then
						S.remove(b.part)
						table.remove(st.bubbles, i)
					end
				end
			end
			S.say(fish, "BLUB?", fc, 0.9)
			local land
			S.loop(function(dt, t)
				if not (S.alive(rec) and fish.Parent) or st.mode == "gone" then
					return false
				end
				bubbles(dt)
				if st.mode == "held" and u.alive and u.root then
					st.pos = G.pos(u) + UP * (3.6 * sz)
				end
				if st.mode ~= "floor" then
					tank.CFrame = CFrame.new(st.pos) * CFrame.Angles(0, t, math.sin(t * 6) * 0.08)
					water.CFrame = tank.CFrame * CFrame.new(0, -0.2 * sz, 0) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.1)
				end
				local hop = (st.mode == "floor") and math.abs(math.sin(t * 7)) * 1.2 or 0
				local fcf = CFrame.new(st.pos + UP * hop) * CFrame.Angles(0, t * 2, (st.mode == "floor") and math.sin(t * 14) * 0.6 or 0)
				fish.CFrame = fcf
				tail.CFrame = fcf * CFrame.new(0, 0, 0.5 * sz) * CFrame.Angles(0, math.sin(t * 20) * 0.5, 0)
				return true
			end, 6.5)
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 45)
					land = e and S.ground(G.pos(e)) or S.front(u, 16)
					S.warn(land, 6 * sz, 0.95, wc)
				end },
				{ 0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.mode = "fly"
					local from = st.pos
					S.anim(0.5, function(a)
						st.pos = from:Lerp(land + UP * 1, a) + UP * (7 * 4 * a * (1 - a))
					end)
				end },
				{ 1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.mode = "floor"
					st.pos = land + UP * 0.4
					S.remove(tank)
					S.remove(water)
					S.show("label", land + UP * 5, { tx = "SPLASH!", c = wc, size = 1.3 })
					S.show("props", land + UP, { mode = "wedge", c = GLASS, n = 10, size = 0.4 })
					S.show("ring", land, { c = wc, r = 7 * sz, n = 2 })
					S.fx("geyser", { c = wc, pos = land, r = 3 })
					local _, list = S.hit(u, land, 6 * sz, 8 * k, { knock = 45, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "slow", 1.6, 0.5, u)
					end
					local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6 * sz, 6 * sz), color = wc, mat = "Glass", transp = 0.3,
						cf = CFrame.new(land + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), life = 5 })
					S.remove(pud, 4.8)
					-- le bolle del pesciolino
					for b = 1, 4 do
						G.after(0.3 + b * 0.75, function()
							if not (S.alive(rec) and u.alive and fish.Parent) then
								return
							end
							S.say(fish, "BLUB", fc, 0.5)
							local bub = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = wc, mat = "Glass", transp = 0.5, life = 3 })
							st.bubbles[#st.bubbles + 1] = { part = bub, p = land + UP * 1.5, t = 0 }
						end, "acquario")
					end
				end },
				{ 5.0, function()
					if fish.Parent then
						st.mode = "gone"
						for i = 1, #st.bubbles do
							S.remove(st.bubbles[i].part)
						end
						S.say(fish, "PLIC!", fc, 0.6)
						S.fly(fish, fish.Position, land + UP * -1, 0.4, 2, function()
							S.remove(fish)
							S.remove(tail)
						end)
					end
				end },
			})
		end,
	}
end
