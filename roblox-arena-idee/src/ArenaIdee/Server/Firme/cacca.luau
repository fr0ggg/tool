-- CACCA (stella A): con una musichetta ridicola compare una cacchina con occhioni e sorriso, e tre
-- mosche che le girano attorno (cinematica). Poi la lanci: dove atterra fa "SPLAT!" e si alza una puzza
-- verde; chi ci sta dentro barcolla, si tappa il naso ("BLEAH!") e scappa via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STINK = Color3.fromRGB(140, 220, 70)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 3)
		local H = 2.6 * size
		local R = math.clamp(8 * math.sqrt(size), 6, 16)
		local c = G.fxColor(item.fx, STINK)
		local poo = S.model(item, { height = H })
		rec.model = poo
		local pos = S.ground(spot) + UP * 0.1
		local cf = S.face(pos, -dir)
		S.place(poo, cf)
		S.grow(poo, 0.2, 1, 0.45)
		S.fx("spawn", { pos = pos, r = 3, c = item.colors[1] })
		-- faccina: occhioni, pupille e sorriso; mosche attorno
		local parts = {}
		local eyes, pupils = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75) * size, color = WHITE })
			pupils[i] = S.part({ shape = "Ball", size = Vector3.new(0.38, 0.38, 0.38) * size, color = BLACK })
			parts[#parts + 1] = eyes[i]
			parts[#parts + 1] = pupils[i]
		end
		local smile = S.part({ size = Vector3.new(0.9, 0.14, 0.1) * size, color = BLACK })
		parts[#parts + 1] = smile
		local flies = {}
		for i = 1, 3 do
			flies[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK })
			parts[#parts + 1] = flies[i]
		end
		rec.parts = parts
		S.say(poo, "TARAPPA-PA!", Color3.fromRGB(255, 220, 150), 1.1)
		if u then
			local side = Vector3.new(-dir.Z, 0, dir.X)
			S.cine(u, {
				title = "CACCA FELICE!",
				c = Color3.fromRGB(200, 150, 90),
				shots = {
					{ from = pos - dir * H * 2.6 + side * H * 0.8 + UP * H * 0.8, at = pos + UP * H * 0.5, t = 1.3, fov = 45 },
				},
			})
		end
		-- la faccina e le mosche seguono la cacca (anche in volo)
		S.loop(function(dt, t)
			if not (S.alive(rec) and poo.Parent) then
				for i = 1, #parts do
					S.remove(parts[i])
				end
				return false
			end
			local m = S.cf(poo)
			local h = H * math.clamp(S.height(poo) / math.max(0.1, H), 0.2, 1.2)
			local blink = (t % 2.3) < 0.12 and 0.2 or 1
			for i = 1, 2 do
				local sx = i == 1 and -1 or 1
				local e = m * CFrame.new(sx * 0.42 * size, h * 0.62, -0.62 * size)
				eyes[i].CFrame = e
				eyes[i].Size = Vector3.new(0.75, 0.75 * blink, 0.75) * size
				pupils[i].CFrame = e * CFrame.new(0, -0.05 * size, -0.25 * size)
			end
			smile.CFrame = m * CFrame.new(0, h * 0.36, -0.75 * size) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.1)
			for i = 1, 3 do
				local a = t * (5 + i) + i * 2.1
				flies[i].CFrame = CFrame.new(m.Position + Vector3.new(math.cos(a) * 1.6 * size, h + 0.6 + math.sin(t * 9 + i) * 0.4, math.sin(a) * 1.6 * size))
			end
			return true
		end, 9)
		-- saltello felice, poi il lancio
		S.seq({
			{ 0.5, function()
				if poo.Parent then
					S.fly(poo, pos, pos, 0.4, 1.5)
					S.say(poo, "EHEH!", Color3.new(1, 1, 1), 0.6)
				end
			end },
			{ 1.2, function()
				if not (S.alive(rec) and poo.Parent and u) then
					return
				end
				local target = (G.Ideas and G.Ideas.enemyInFront and G.Ideas.enemyInFront(u, pos, dir, 45)) or G.nearestEnemy(u.team, pos, 45)
				local land = target and S.ground(G.pos(target)) or S.ground(pos + dir * 18)
				S.warn(land, R, 0.9, c)
				S.say(poo, "WIIII!", Color3.fromRGB(255, 230, 160), 0.9)
				S.fly(poo, pos, land + UP * 0.1, 0.9, 10, function()
					if not (S.alive(rec) and poo.Parent) then
						return
					end
					S.place(poo, S.face(land + UP * 0.1, G.flatDir(land, G.pos(u))))
					S.say(poo, "SPLAT!", Color3.fromRGB(200, 140, 80), 0.9)
					S.fx("poof", { pos = land, r = 4, c = item.colors[1] })
					S.fx("cloud", { pos = land + UP * 1.5, r = R, time = 5, c = c })
					S.hit(u, land, 3, 5 * k, { knock = 20, fx = item.fx, bag = rec })
					-- la puzza: barcollano, scappano tappandosi il naso
					local seen = {}
					local tickAt = 0.6
					S.loop(function(dt, t)
						if t > 5 or not (S.alive(rec) and u.alive) then
							return false
						end
						local list = G.targets(u.team, land, R)
						for i = 1, #list do
							local o = list[i].u
							local away = G.flatDir(land, G.pos(o))
							G.pull(o, away * 0.25)
							if not seen[o] then
								seen[o] = true
								S.say(G.pos(o) + UP * 2.5, "BLEAH!", STINK, 1)
								S.status(o, "confuse", 1.5, 1, u)
							end
						end
						if t >= tickAt then
							tickAt = tickAt + 0.8
							S.hit(u, land, R, 2 * k, { knock = 0, slow = 1, bag = rec })
						end
						return true
					end, 6)
					S.seq({
						{ 2.5, function()
							if poo.Parent then
								S.say(poo, "PRRT!", STINK, 0.8)
								S.fx("pulse", { pos = land, r = R, c = c })
							end
						end },
						{ 5, function()
							if poo.Parent then
								S.fade(poo, 0.6)
							end
						end },
					})
				end, 1)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 8
			rec.expires = G.now() + 8
			local u = S.owner(rec)
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 6), dir)
		end,
		onEnd = function(rec)
			if rec.parts then
				for i = 1, #rec.parts do
					S.remove(rec.parts[i])
				end
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
