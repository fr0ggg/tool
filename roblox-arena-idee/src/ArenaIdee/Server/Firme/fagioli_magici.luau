-- FAGIOLI MAGICI (stella C): lanci tre fagioli luccicanti che si piantano attorno al nemico (un cerchio
-- verde per ognuno). Da ogni buca schizza su una pianta di fagioli gigante, con le foglie a spirale e una
-- nuvoletta in cima: chi c'e' sopra viene sparato fino alle nuvole ("SU SU SU!"). Lassu' le foglie si
-- piegano ("OPLA'!"), a terra si riaccende il cerchio e chi e' salito ricade con un "TONF!". Poi le
-- piante si ritirano nella terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 180, 60)
	local LEAF = Color3.fromRGB(110, 210, 80)
	local BEAN = Color3.fromRGB(140, 220, 90)
	local CLOUD = Color3.fromRGB(250, 250, 255)

	local function stalk(rec, u, at, k, c, sz)
		local item = rec.item
		local H = 20 * sz
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4 * sz, 1.4 * sz), color = GREEN, mat = "Grass", life = 6 })
		local leaves = {}
		for i = 1, 3 do
			leaves[i] = S.part({ shape = "Ball", size = Vector3.new(3, 0.4, 1.6) * sz, color = LEAF, mat = "Grass", life = 6 })
		end
		local puff = S.part({ shape = "Ball", size = Vector3.new(4, 2.2, 4) * sz, color = CLOUD, transp = 0.15, life = 6 })
		local grow, fold = 0, 0
		local function draw(t)
			local h = math.max(0.5, H * grow)
			stem.Size = Vector3.new(h, 1.4 * sz, 1.4 * sz)
			stem.CFrame = CFrame.new(at + UP * (h / 2)) * CFrame.Angles(0, t * 0.5, math.pi / 2) * CFrame.Angles(math.sin(t * 3) * 0.03, 0, 0)
			for i = 1, 3 do
				local y = h * (0.3 + 0.25 * i)
				local ang = i * 2.1 + t * 0.4
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				local p = at + UP * y + out * 1.6 * sz
				leaves[i].CFrame = CFrame.lookAt(p, p + out) * CFrame.Angles(-fold * 1.2, math.pi / 2, 0)
			end
			puff.CFrame = CFrame.new(at + UP * (h + 1))
		end
		local t0 = G.now()
		local alive = true
		S.anim(0.6, function(a)
			grow = S.ease.back(a)
			draw(G.now() - t0)
		end, function()
			-- resta su e ondeggia
			S.loop(function(dt, t)
				if not (alive and stem.Parent) then
					return false
				end
				draw(G.now() - t0)
				return true
			end, 4)
		end)
		S.fx("geyser", { pos = at, r = 2.5, c = LEAF })
		-- chi c'e' sopra vola alle nuvole
		local list = G.targets(u.team, at, 3.5 * sz)
		S.hit(u, at, 3.5 * sz, 6 * k, { knock = 0, fx = item.fx, bag = rec })
		for i = 1, #list do
			local t = list[i].u
			S.status(t, "lift", 1.6, 1, u)
			G.knock(t, UP * 110)
			S.show("label", t, { tx = "SU SU SU!", c = LEAF })
		end
		S.seq({
			{ 1.2, function()
				S.say(puff, "OPLA'!", c, 0.8)
				S.anim(0.4, function(a)
					fold = a
				end)
				S.warn(at, 4 * sz, 0.7, c)
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fx("quake", { pos = at, r = 5 })
				S.show("label", at + UP * 3, { tx = "TONF!", c = Color3.fromRGB(160, 110, 60) })
				S.hit(u, at, 4 * sz, 9 * k, { knock = 20, fx = item.fx, bag = rec })
			end },
			{ 3.2, function()
				alive = false
				local g0 = grow
				S.anim(0.5, function(a)
					grow = g0 * (1 - a)
					if stem.Parent then
						draw(G.now() - t0)
					end
				end, function()
					S.remove(stem)
					S.remove(puff)
					for i = 1, 3 do
						S.remove(leaves[i])
					end
					S.fx("poof", { pos = at, r = 2, c = LEAF })
				end)
			end },
		})
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BEAN)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local e = S.enemy(u, 40)
		local center = e and S.ground(G.pos(e)) or S.ground(spot + dir * 6)
		local fwd = G.flatDir(G.pos(u), center)
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		local spots = { center, S.ground(center + side * 6 - fwd * 2), S.ground(center - side * 6 - fwd * 2) }
		S.say(u.model, "CRESCETE!", c, 0.8)
		for i = 1, 3 do
			local at = spots[i]
			S.warn(at, 3.5 * sz, 1.1, c)
			local bean = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), color = BEAN, neon = true, life = 0.7 })
			S.fly(bean, G.pos(u) + UP * 2, at + UP * 0.3, 0.5 + i * 0.05, 5, function()
				S.remove(bean)
				S.fx("poof", { pos = at, r = 1.5, c = Color3.fromRGB(120, 85, 50) })
				S.show("sparkle", at, { c = BEAN, n = 6 })
			end)
			S.seq({
				{ 1.1 + (i - 1) * 0.12, function()
					if S.alive(rec) and u.alive then
						stalk(rec, u, at, k, c, sz)
					end
				end },
			})
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			spot = spot or S.front(u, 6)
			S.seq({
				{ 0.1, function()
					if S.alive(rec) and u.alive then
						run(rec, spot, dir or S.dir(u))
					end
				end },
			})
		end,
	}
end
