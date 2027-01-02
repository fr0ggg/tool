-- TRE PORCELLINI (stella C, fiaba popolare): i tre fratelli caricano come sempre, ma ogni tanto il
-- primo grida "CANTIERE!" e i tre costruiscono in fila, verso il nemico, tre casette una dopo l'altra:
-- la casa di PAGLIA si sfalda e soffia fili di paglia lungo la corsia, la casa di LEGNO cade in avanti
-- come un domino, e la casa di MATTONI compare sospesa sopra il nemico (ombra a terra) e gli crolla
-- addosso in una pioggia di mattoni. "OINK OINK!" di festa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 170, 190)
	local STRAW = Color3.fromRGB(235, 205, 100)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local BRICK = Color3.fromRGB(175, 70, 50)
	local DOOR = Color3.fromRGB(70, 45, 30)

	-- casetta di 3 pezzi (corpo, tetto a spigolo, porta); cf = base a terra, davanti verso -Z
	local function house(mat, c1, c2, life)
		local h = {}
		h.body = S.part({ size = Vector3.new(4, 3.2, 4), color = c1, mat = mat, life = life })
		h.roof = S.part({ size = Vector3.new(3, 3, 4.4), color = c2, mat = mat, life = life })
		h.door = S.part({ size = Vector3.new(1.2, 1.8, 0.2), color = DOOR, mat = "Wood", life = life })
		return h
	end
	local function setHouse(h, cf)
		if h.body.Parent then
			h.body.CFrame = cf * CFrame.new(0, 1.6, 0)
		end
		if h.roof.Parent then
			h.roof.CFrame = cf * CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 0, math.rad(45))
		end
		if h.door.Parent then
			h.door.CFrame = cf * CFrame.new(0, 0.9, -2.05)
		end
	end
	local function dropHouse(h, t)
		S.fade(h.body, t)
		S.fade(h.roof, t)
		S.fade(h.door, t)
	end
	-- la casetta spunta da terra con un rimbalzo
	local function rise(h, cf)
		S.anim(0.35, function(a)
			setHouse(h, cf * CFrame.new(0, -4 * (1 - S.ease.back(a)), 0))
		end)
		S.fx("build", { pos = cf.Position, r = 3, c = PINK })
	end
	-- pezzetti che schizzano via (paglia o mattoni)
	local function bits(from, n, size, color, mat, spread, life)
		for i = 1, n do
			local b = S.part({ size = size, color = color, mat = mat, life = life })
			local ang = (i / n) * math.pi * 2
			local to = S.ground(from + Vector3.new(math.cos(ang), 0, math.sin(ang)) * spread * (0.6 + math.random() * 0.5))
			S.fly(b, from + UP * 2, to + UP * 0.2, 0.5, 3, function()
				S.fade(b, 0.4)
			end, 1)
		end
	end

	local function build(me, t, rec)
		local pigs = {}
		for _, p in ipairs(rec.units) do
			if p.alive and p.model and p.model.Parent then
				pigs[#pigs + 1] = p
			end
		end
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local fxc = G.fxColor(item.fx, PINK)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		for _, p in ipairs(pigs) do
			S.hold(p, 2.9)
			S.pose(p.model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.15)
		end
		S.say(me.model, "CANTIERE!", PINK, 0.9)
		S.show("meter", me, { tx = "CASETTE", c = PINK, dur = 0.8 })

		-- 1) casa di paglia: soffia la paglia lungo la corsia
		local p1 = S.ground(tp - dir * 10)
		local cf1 = S.face(p1, dir)
		local straw = house("Sand", STRAW, Color3.fromRGB(215, 180, 70), 3)
		rise(straw, cf1)
		for i = 1, 3 do
			S.warn(S.ground(p1 + dir * (i * 3.5)), 2.2, 0.75, fxc)
		end
		if pigs[2] then
			S.say(pigs[2].model, "PAGLIA!", STRAW, 0.7)
		end

		-- 2) casa di legno: cade in avanti come un domino
		local p2 = S.ground(tp - dir * 5.5)
		local cf2 = S.face(p2, dir)
		local wood

		-- 3) casa di mattoni: sospesa sopra il nemico
		local brick, drop

		S.seq({
			{ 0.75, function()
				if not S.alive(rec) then
					dropHouse(straw, 0.2)
					return
				end
				S.fx("poof", { pos = p1 + UP * 2, r = 3, c = STRAW })
				S.show("label", p1 + UP * 5, { tx = "PUF!", c = STRAW })
				dropHouse(straw, 0.25)
				for i = 1, 5 do
					local b = S.part({ size = Vector3.new(0.15, 0.15, 1.4), color = STRAW, mat = "Sand", life = 1.2 })
					local a0 = p1 + UP * (1 + i * 0.4)
					S.fly(b, a0, S.ground(tp + dir * 2 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 4) + UP * 0.3, 0.35, 1.5, function()
						S.fade(b, 0.3)
					end, 2)
				end
				S.line(me, p1, tp + dir * 2, 2.2, 4 * k, { knock = 15, fx = item.fx, bag = rec })
				wood = house("WoodPlanks", WOOD, Color3.fromRGB(110, 70, 40), 3)
				rise(wood, cf2)
				S.warn(S.ground(p2 + dir * 4.4), 2.6, 0.75, fxc)
				if pigs[3] then
					S.say(pigs[3].model, "LEGNO!", WOOD, 0.7)
				end
			end },
			{ 1.5, function()
				if not (wood and S.alive(rec)) then
					if wood then
						dropHouse(wood, 0.2)
					end
					return
				end
				S.anim(0.3, function(a)
					local ang = math.rad(90) * a * a
					setHouse(wood, cf2 * CFrame.new(0, 0, -2) * CFrame.Angles(-ang, 0, 0) * CFrame.new(0, 0, 2))
				end, function()
					S.fx("thud", { pos = p2 + dir * 4.4, r = 3 })
					S.show("label", p2 + dir * 4.4 + UP * 4, { tx = "CRAC!", c = WOOD })
					S.line(me, p2 + dir * 2, p2 + dir * 6.8, 2, 6 * k, { knock = 25, fx = item.fx, bag = rec })
					dropHouse(wood, 0.5)
				end)
				-- la casa di mattoni appare sopra il nemico (se si e' spostato, la segue)
				if t.alive then
					tp = S.ground(G.pos(t))
				end
				drop = tp
				brick = house("Brick", BRICK, Color3.fromRGB(120, 40, 35), 3.5)
				setHouse(brick, S.face(drop + UP * 10, dir))
				S.warn(drop, 3.8, 0.8, fxc)
				S.say(me.model, "MATTONI!", BRICK, 0.8)
			end },
			{ 2.3, function()
				if not (brick and S.alive(rec)) then
					if brick then
						dropHouse(brick, 0.2)
					end
					return
				end
				local cfB = S.face(drop, dir)
				S.anim(0.2, function(a)
					setHouse(brick, cfB * CFrame.new(0, 10 * (1 - a * a), 0))
				end, function()
					S.fx("quake", { pos = drop, r = 7 })
					S.fx("crater", { pos = drop, r = 3.5 })
					S.show("label", drop + UP * 5, { tx = "CROLLO!", c = BRICK })
					S.hit(me, drop, 3.8, 10 * k, { knock = 35, stun = 0.7, fx = item.fx, bag = rec })
					bits(drop, 6, Vector3.new(1, 0.5, 0.5), BRICK, "Brick", 6, 1.5)
					dropHouse(brick, 0.6)
					for _, p in ipairs(pigs) do
						if p.alive and p.model and p.model.Parent then
							S.pose(p.model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.2)
							S.say(p.model, "OINK OINK!", PINK, 0.8)
							G.after(0.4, function()
								if p.model and p.model.Parent then
									S.pose(p.model, "Head", CFrame.new(), 0.2)
								end
							end, "porcellini")
						end
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- solo il primo porcellino guida il cantiere (gli altri aiutano)
			if rec.capoCantiere and rec.capoCantiere.alive then
				return
			end
			rec.capoCantiere = u
			u.special = {
				every = 6,
				range = 24,
				pause = 2.8,
				fn = function(me, t)
					return build(me, t, rec)
				end,
			}
		end,
	}
end
