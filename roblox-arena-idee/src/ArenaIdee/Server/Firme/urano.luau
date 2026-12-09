-- URANO (stella I, lancio): Urano gira sdraiato su un fianco, e allora lo lanci cosi': rotola come una
-- ruota gelata con l'anello in verticale lungo la corsia accesa e travolge chi trova. Arrivato sul nemico
-- traballa, si crepa in cima e annuncia "DENTRO HO I DIAMANTI!": dal buco schizzano su cinque diamanti
-- che ricadono sui cerchietti attorno a lui. "PIOGGIA DI DIAMANTI!" (succede davvero nei giganti di ghiaccio).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(120, 220, 230)
	local GEM = Color3.fromRGB(230, 250, 255)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local Hs = 3 * math.clamp(item.size or 1, 0.8, 1.6)
		local e = S.enemy(u, 50)
		local O = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (O + dir * 20))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = O + d * 3
		local dist = math.max(4, (P - A).Magnitude)
		local planet = S.model(item, { height = Hs })
		S.remove(planet, 4)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.15, Hs * 1.9, Hs * 1.9), color = c, neon = true, transp = 0.55, life = 4 })
		local lane = S.part({ size = Vector3.new(Hs + 1, 0.08, dist), color = c, neon = true, transp = 0.6, life = 1.4, cf = S.face(A + d * (dist / 2) + UP * 0.05, d) })
		local st = { pos = A, roll = 0, wob = 0 }
		local function put()
			local cf = CFrame.new(st.pos + UP * (Hs / 2)) * CFrame.fromAxisAngle(side, -st.roll) * CFrame.Angles(0, 0, st.wob)
			if planet.Parent then
				S.place(planet, cf)
			end
			if ring.Parent then
				ring.CFrame = CFrame.lookAt(st.pos + UP * (Hs / 2), st.pos + UP * (Hs / 2) + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.roll * 0.3, 0, 0)
			end
		end
		put()
		S.say(planet, "ROTOLO DI FIANCO!", c, 0.8)
		S.warn(P, 3, 0.6, c)
		local seen = {}
		S.seq({ { 0.55, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.anim(0.7, function(a)
				local prev = st.pos
				st.pos = A + d * (dist * a)
				st.roll = (dist * a) / (Hs / 2)
				put()
				S.sweep(u, prev + UP * 1.5, st.pos + UP * 1.5, Hs / 2 + 0.5, 5 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = rec }, seen)
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				-- traballa e si crepa in cima
				S.anim(0.5, function(a)
					st.wob = math.sin(a * math.pi * 5) * 0.25 * (1 - a)
					put()
				end)
				S.say(planet, "DENTRO HO I DIAMANTI!", GEM, 1)
				S.show("label", P + UP * (Hs + 3), { tx = "CRIC!", c = GEM, size = 0.8 })
				local spots = { P }
				for i = 1, 4 do
					local a = i * math.pi / 2 + math.random() * 0.5
					spots[#spots + 1] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + math.random() * 2))
				end
				for i = 1, #spots do
					S.warn(spots[i], 2.2, 0.8, GEM)
				end
				G.after(0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local top = st.pos + UP * (Hs + 0.5)
					for i = 1, #spots do
						local gem = S.part({ shape = "Wedge", size = Vector3.new(0.9, 1.3, 0.9), color = GEM, mat = "Glass", transp = 0.15, life = 1.6 })
						S.fly(gem, top, spots[i] + UP * 0.6, 0.55, 9, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							if i == 1 then
								S.show("label", P + UP * 6, { tx = "PIOGGIA DI DIAMANTI!", c = GEM, size = 1.1 })
							end
							S.show("sparkle", spots[i] + UP, { c = GEM, n = 6, r = 1.2 })
							S.hit(u, spots[i], 2.2, 3 * k, { knock = 8, slow = 1, fx = item.fx, bag = rec })
							S.fade(gem, 0.6)
						end, 2)
					end
				end, "urano diamanti")
				G.after(1.4, function()
					S.fade(ring, 0.5)
					if planet.Parent then
						S.grow(planet, 1, 0.1, 0.5, function()
							S.remove(planet)
						end)
					end
				end, "urano fine")
			end)
		end } })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
