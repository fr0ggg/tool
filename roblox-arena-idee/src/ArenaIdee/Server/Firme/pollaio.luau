-- POLLAIO (stella H, summon): le galline furiose escono come sempre, ma ogni tanto fanno lo SCHERZO DEL
-- POLLAIO: davanti a te spunta una casetta di legno e dietro al nemico ne spunta un'altra uguale. "TUTTE
-- DENTRO!": le galline si tuffano nella prima... e la seconda comincia a tremare tutta (cerchio d'avviso).
-- Poi la porticina salta via e le galline esplodono fuori addosso al nemico: "SORPRESA! COCCODE'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local ROOF = Color3.fromRGB(200, 60, 45)
	local FEATHER = Color3.fromRGB(250, 248, 240)

	local function coop(pos, face, col)
		local cf = S.face(pos, face)
		local box = S.part({ size = Vector3.new(4, 3.2, 3.4), cf = cf * CFrame.new(0, 1.6, 0), color = col, mat = "WoodPlanks", life = 3.4 })
		local roof = S.part({ shape = "Wedge", size = Vector3.new(4.4, 1.6, 3.8), cf = cf * CFrame.new(0, 4, 0), color = ROOF, life = 3.4 })
		local door = S.part({ size = Vector3.new(1.4, 1.6, 0.25), cf = cf * CFrame.new(0, 1, -1.8), color = Color3.fromRGB(60, 40, 25), life = 3.4 })
		return { box, roof, door }
	end

	local function prank(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local A = S.ground(G.pos(u) + d * 4)
		local B = S.ground(P + d * 6)
		local col = item.colors[1] or WOOD
		local c1 = coop(A, d, col)
		local c2 = {}
		S.fx("build", { c = col, pos = A, r = 3 })
		S.say(c1[2], "TUTTE DENTRO!", ROOF, 0.8)
		local hens = {}
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b.alive and b.model and b.model.Parent and #hens < 6 then
				hens[#hens + 1] = b
				S.hold(b, 2.6)
				local from = b.pos
				S.anim(0.5, function(a)
					if b.alive then
						b.pos = S.ground(from:Lerp(A, S.ease.inOut(a)))
						b.facing = d
					end
				end)
			end
		end
		S.seq({
			{ 0.6, function()
				if not (S.alive(rec) and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				B = S.ground(P + d * 6)
				c2 = coop(B, -d, col)
				S.fx("build", { c = col, pos = B, r = 3 })
				for i = 1, #hens do
					if hens[i].alive then
						hens[i].pos = B
					end
				end
				S.warn(P, 5, 0.7, ROOF)
				S.say(c2[2], "CHE CONFUSIONE...", FEATHER, 0.8)
				local base = c2[1].CFrame
				S.anim(0.7, function(a)
					if c2[1].Parent then
						local j = 0.15 + a * 0.35
						c2[1].CFrame = base * CFrame.new(math.sin(a * 60) * j, 0, 0) * CFrame.Angles(0, 0, math.sin(a * 47) * j * 0.2)
					end
				end)
			end },
			{ 1.3, function()
				if not (S.alive(rec) and c2[3]) then
					return
				end
				local door = c2[3]
				if door.Parent then
					S.fly(door, door.Position, P + UP * 6 + d * 3, 0.5, 4, function()
						S.fade(door, 0.3)
					end, 2)
				end
				for i = 1, #hens do
					local b = hens[i]
					local a = i / math.max(1, #hens) * math.pi * 2
					local goal = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.5)
					S.anim(0.25, function(t)
						if b.alive then
							b.pos = S.ground(B:Lerp(goal, t))
							b.facing = G.flatDir(b.pos, P)
						end
					end)
					if b.model then
						S.pose(b.model, "WingL", CFrame.Angles(0, 0, math.rad(-70)), 0.1)
						S.pose(b.model, "WingR", CFrame.Angles(0, 0, math.rad(70)), 0.1)
						G.after(0.5, function()
							if b.model and b.model.Parent then
								S.pose(b.model, "WingL", CFrame.new(), 0.2)
								S.pose(b.model, "WingR", CFrame.new(), 0.2)
							end
						end, "ali")
					end
				end
				S.show("label", P + UP * 7, { tx = "SORPRESA!", c = ROOF, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "wedge", c = FEATHER, c2 = item.colors[3] or FEATHER, n = 16, r = 6, size = 0.4 })
				S.say(P + UP * 3, "COCCODE'!!", FEATHER, 0.9)
				S.hit(u, P, 5, 9 * k, { knock = 28, up = 12, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				for i = 1, 3 do
					if c1[i].Parent then
						S.fade(c1[i], 0.5)
					end
					if c2[i] and c2[i].Parent then
						S.fade(c2[i], 0.5)
					end
				end
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.4, function()
				prank(rec)
			end, "pollaio")
			G.after(7, function()
				prank(rec)
			end, "pollaio")
		end,
	}
end
