-- FRIGORIFERO (stella B): un frigo cade davanti a te, si gira verso il nemico e spalanca lo
-- sportello (luce accesa dentro): prima un soffio gelido a cono congela chi e' davanti, poi spara
-- a raffica il cibo (uovo, salame, budino, formaggio, peperoncino, polpetta), ognuno col suo avviso
-- e il suo effetto. Alla fine sbatte lo sportello e pesta il terreno con un tonfo di brina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(160, 225, 255)
	local LIGHT = Color3.fromRGB(255, 250, 200)
	local FOODS = {
		{ "food_round", "egg", Color3.fromRGB(250, 248, 235), "UOVO!", "slow" },
		{ "food_long", "sausage", Color3.fromRGB(180, 60, 60), "SALAME!", "knock" },
		{ "food_dish", "jelly", Color3.fromRGB(255, 120, 170), "BUDINO!", "glue" },
		{ "food_dish", "cheese", Color3.fromRGB(255, 210, 70), "FORMAGGIO!", "none" },
		{ "food_long", "chili", Color3.fromRGB(230, 40, 30), "PICCANTE!", "burn" },
		{ "food_round", "meatball", Color3.fromRGB(130, 75, 45), "POLPETTA!", "knock" },
	}

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 5 * sz
		local W = H * 0.5
		local Dp = H * 0.45
		local c = G.fxColor(item.fx, ICE)
		local fridge = S.model(item, { height = H })
		rec.model = fridge
		rec.bits = {}
		local P = S.ground(G.pos(u) + dir * 6)
		local face = dir
		S.warn(P, 3, 0.5, c)
		S.fly(fridge, P + UP * 25, P, 0.5, 0, function()
			S.fx("thud", { pos = P, r = 4 })
			S.shake(P, 1.5)
			S.show("smoke", P, { c = ICE, n = 3 })
		end)
		S.place(fridge, S.face(P + UP * 25, face))
		local door, glow

		S.seq({
			{ 0.55, function()
				if fridge.Parent then
					S.place(fridge, S.face(P, face))
					S.say(fridge, "BRRR! CHI HA FAME?", ICE, 1.1)
				end
			end },
			-- 1) si gira verso il nemico e apre lo sportello
			{ 0.8, function()
				if not (S.alive(rec) and fridge.Parent and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local want = e and G.flatDir(P, G.pos(e)) or dir
				local from = face
				S.anim(0.25, function(a)
					if fridge.Parent then
						local d = from:Lerp(want, a)
						if d.Magnitude > 0.01 then
							face = d.Unit
							S.place(fridge, S.face(P, face) * CFrame.new(0, math.sin(a * math.pi) * 0.5, 0))
						end
					end
				end, function()
					face = want
					if not fridge.Parent then
						return
					end
					S.place(fridge, S.face(P, face))
					glow = S.part({ size = Vector3.new(W * 0.85, H * 0.85, 0.1), cf = S.face(P, face) * CFrame.new(0, H * 0.5, -Dp * 0.5 - 0.05), color = LIGHT, neon = true, life = 6 })
					rec.bits[#rec.bits + 1] = glow
					door = S.lid(fridge, {
						size = Vector3.new(W, H * 0.92, 0.3),
						pos = Vector3.new(0, H * 0.5, -Dp * 0.5 - 0.2),
						hinge = Vector3.new(W * 0.5, 0, 0),
						axis = "y",
						color = item.colors[1] or Color3.fromRGB(240, 240, 245),
					})
					door:open(0.35, 115)
					-- avviso a cono davanti allo sportello
					local front = S.ground(P + face * 7)
					S.warn(front, 6, 0.7, c)
					S.show("smoke", P + face * 2 + UP * H * 0.5, { c = ICE, n = 4 })
				end)
			end },
			-- 2) soffio gelido
			{ 1.75, function()
				if not (S.alive(rec) and fridge.Parent) then
					return
				end
				local from = P + UP * H * 0.4 + face * (Dp * 0.5)
				S.fx("cone", { from = from, dir = face, range = 13, c = c })
				S.cone(u, from, face, 13, 60, 5 * k, { fx = item.fx, freeze = 1.2, knock = 10, bag = rec })
				S.show("label", P + face * 7 + UP * 4, { tx = "GELO!", c = ICE })
			end },
		})

		-- 3) raffica di cibo (ognuno col suo avviso dove atterra)
		for i = 1, #FOODS do
			local f = FOODS[i]
			S.seq({
				{ 2.4 + (i - 1) * 0.3, function()
					if not (S.alive(rec) and fridge.Parent and u.alive) then
						return
					end
					local list = G.targets(u.team, P, 40)
					local t = list[((i - 1) % math.max(1, #list)) + 1]
					local land = t and S.ground(G.pos(t.u)) or S.ground(P + face * 14 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 6)
					S.warn(land, 2.5, 0.55, f[3])
					local food = S.prop(f[1], f[2], { f[3], f[3], f[3] }, 1.3 * sz)
					local from = P + UP * H * (0.25 + (i % 3) * 0.22) + face * (Dp * 0.5 + 0.5)
					S.fly(food, from, land + UP * 0.5, 0.55, 3, function()
						if food.Parent then
							food:Destroy()
						end
						if not S.alive(rec) then
							return
						end
						local opts = { fx = item.fx, knock = 12, bag = rec }
						if f[5] == "knock" then
							opts.knock = 45
						elseif f[5] == "slow" then
							opts.slow = 2
						elseif f[5] == "burn" then
							opts.burn = 1.5
						end
						local _, got = S.hit(u, land + UP, 2.5, 4 * k, opts)
						if f[5] == "glue" then
							for j = 1, #got do
								S.status(got[j].u, "glue", 0.7, 1, u)
							end
						end
						S.fx("poof", { pos = land + UP, r = 2, c = f[3] })
						S.show("label", land + UP * 3.5, { tx = f[4], c = f[3] })
					end, 2)
				end },
			})
		end

		-- 4) sbatte lo sportello, salta e pesta: tonfo di brina
		S.seq({
			{ 4.4, function()
				if not (S.alive(rec) and fridge.Parent) then
					return
				end
				if door then
					door:close(0.15)
				end
				if glow then
					S.remove(glow, 0.15)
				end
				S.say(fridge, "SLAM!", ICE, 0.7)
				S.warn(P, 6, 0.7, c)
				local base = S.cf(fridge)
				S.anim(0.7, function(a)
					if fridge.Parent then
						S.place(fridge, base + UP * (5 * 4 * a * (1 - a)))
					end
				end, function()
					if not (S.alive(rec) and fridge.Parent) then
						return
					end
					S.fx("spikes", { pos = P, r = 6, c = c })
					S.shake(P, 2)
					S.hit(u, P + UP, 6, 6 * k, { fx = item.fx, knock = 50, slow = 1.5, bag = rec })
					S.show("label", P + UP * (H + 2), { tx = "TONFO GELATO!", c = ICE })
					S.seq({
						{ 0.5, function()
							if fridge.Parent then
								S.fade(fridge, 0.5)
							end
						end },
					})
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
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
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
