-- POPCORN (stella B): lanci un sacchetto a righe che atterra vicino al nemico e si scalda (barra del
-- calore). Poi scoppietta: i popcorn saltano fuori, e ognuno, quando atterra, scoppia di nuovo in
-- altri due: una reazione a catena che fa saltellare i nemici come chicchi in padella. Ogni chicco
-- ha il suo cerchietto d'avviso. Alla fine il sacchetto si gonfia e scoppia: "POP!!!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local WHITE = Color3.fromRGB(255, 252, 240)
	local BUTTER = Color3.fromRGB(255, 225, 120)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, BUTTER)
		local red = item.colors[2] or RED
		rec.bits = {}
		local bag = S.part({ size = Vector3.new(1.8, 2.4, 1.8) * sz, color = red, life = 7 })
		local stripes = {
			S.part({ size = Vector3.new(0.4, 2.42, 1.82) * sz, color = WHITE, life = 7 }),
			S.part({ size = Vector3.new(1.82, 2.42, 0.4) * sz, color = WHITE, life = 7 }),
		}
		local tops = {}
		for i = 1, 3 do
			tops[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * sz, color = (i == 2) and BUTTER or WHITE, life = 7 })
		end
		local all = { bag, stripes[1], stripes[2], tops[1], tops[2], tops[3] }
		for _, p in ipairs(all) do
			rec.bits[#rec.bits + 1] = p
		end
		local st = { cf = CFrame.new(G.pos(u) + dir * 2 + UP * 2), scale = 1, shake = 0 }
		S.loop(function(dt, t)
			if not (S.alive(rec) and bag.Parent) then
				return false
			end
			local j = st.shake
			local cf = st.cf * CFrame.new((math.random() - 0.5) * j, 0, (math.random() - 0.5) * j) * CFrame.Angles(0, 0, (math.random() - 0.5) * j * 0.3)
			local s = st.scale * sz
			bag.Size = Vector3.new(1.8, 2.4, 1.8) * s
			bag.CFrame = cf
			stripes[1].CFrame = cf * CFrame.new(-0.35 * s, 0, 0)
			stripes[2].CFrame = cf * CFrame.new(0, 0, 0.35 * s)
			for i = 1, 3 do
				if tops[i].Parent then
					tops[i].CFrame = cf * CFrame.new((i - 2) * 0.5 * s, 1.3 * s + math.abs(math.sin(t * 10 + i)) * 0.3 * j * 3, 0)
				end
			end
			return true
		end, 7)
		S.say(u.model, "POPCORN!", BUTTER, 0.8)

		-- un chicco: avviso dove atterra, volo alto, scoppio che fa saltellare
		local function kernel(from, land, gen)
			S.warn(land, 2.2, 0.55, c)
			local pc = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = (gen == 1) and WHITE or BUTTER, life = 1.5 })
			S.fly(pc, from, land + UP * 0.45, 0.55, 5 - gen, function()
				if not S.alive(rec) then
					S.remove(pc)
					return
				end
				S.fx("pop", { pos = land + UP, r = 2, c = WHITE })
				S.hit(u, land + UP, 2.2, 3 * k, { fx = item.fx, knock = 8, up = 32, bag = rec })
				if gen == 1 then
					S.show("label", land + UP * 3, { tx = "POP!", c = BUTTER })
					-- scoppia ancora: due chicchi piu' piccoli
					local near = G.targets(u.team, land, 7)
					for j = 1, 2 do
						local to
						if j == 1 and near[1] then
							to = S.ground(G.pos(near[1].u))
						else
							local ang = math.random() * math.pi * 2
							to = S.ground(land + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (3 + math.random() * 2))
						end
						kernel(land + UP * 0.5, to, 2)
					end
					S.remove(pc)
				else
					S.fade(pc, 0.3)
				end
			end, 3)
		end

		local L
		S.seq({
			-- 1) lancio del sacchetto
			{ 0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local goal = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
				local d = G.flatDir(G.pos(u), goal)
				L = S.ground(goal - d * 3)
				local from = st.cf.Position
				S.anim(0.6, function(a)
					st.cf = CFrame.new(from:Lerp(L + UP * 1.2 * sz, a) + UP * (6 * 4 * a * (1 - a))) * CFrame.Angles(a * 6, 0, 0)
				end, function()
					st.cf = CFrame.new(L + UP * 1.2 * sz)
					S.fx("thud", { pos = L, r = 2 })
				end)
			end },
			-- 2) si scalda
			{ 0.95, function()
				if not (S.alive(rec) and L) then
					return
				end
				st.shake = 0.3
				S.say(bag, "POP?...", WHITE, 0.6)
				S.show("meter", bag, { tx = "CALORE", c = RED, dur = 0.8 })
			end },
			{ 1.6, function()
				if not (S.alive(rec) and L) then
					return
				end
				st.shake = 0.6
				S.say(bag, "POP POP POP!", BUTTER, 1)
				local near = G.targets(u.team, L, 14)
				for i = 1, 5 do
					G.after((i - 1) * 0.12, function()
						if not (S.alive(rec) and bag.Parent) then
							return
						end
						local to
						if i <= 2 and near[i] then
							to = S.ground(G.pos(near[i].u))
						else
							local ang = i / 5 * math.pi * 2 + math.random()
							to = S.ground(L + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (4 + math.random() * 5))
						end
						if tops[((i - 1) % 3) + 1].Parent and i <= 3 then
							tops[i]:Destroy()
						end
						kernel(L + UP * 2.6 * sz, to, 1)
					end, "popcorn chicco")
				end
			end },
			-- 3) il sacchetto si gonfia e scoppia
			{ 3.4, function()
				if not (S.alive(rec) and L and bag.Parent) then
					return
				end
				S.warn(L, 6, 0.8, RED)
				S.anim(0.8, function(a)
					st.scale = 1 + 0.8 * a
					st.shake = 0.3 + a
				end)
			end },
			{ 4.2, function()
				if not (S.alive(rec) and L and bag.Parent) then
					return
				end
				S.boom(u, L + UP, 6, 10 * k, { fx = item.fx, knock = 40, c = BUTTER, bag = rec })
				S.show("label", L + UP * 6, { tx = "POP!!!", c = RED })
				S.show("confetti", L + UP * 2, { c = WHITE, c2 = BUTTER })
				S.show("props", L, { c = WHITE, c2 = red, mode = "ball", n = 10 })
				for _, p in ipairs(all) do
					S.remove(p)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
		end,
	}
end
