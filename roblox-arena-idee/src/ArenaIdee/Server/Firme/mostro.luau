-- MOSTRO (stella A): un armadio spunta davanti a te, trema ("TOC TOC..."), le ante si spalancano
-- e ne salta fuori il mostro pieno di denti (cinematica). Poi la sua combo: rimbalza addosso al
-- nemico, lo ingoia in un boccone, fa un rutto che spinge via gli altri e risputa il malcapitato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 50)
	local BURP = Color3.fromRGB(150, 230, 90)

	local function live(rec, me)
		return S.alive(rec) and me.alive and me.model and me.model.Parent
	end

	-- l'armadio con due ante che si aprono sui cardini laterali
	local function wardrobe(rec, me, withCine)
		local u = S.owner(rec)
		local item = rec.item
		local p = me.pos
		local h = math.clamp(me.height or 5, 3, 20)
		local H = math.clamp(h * 1.4, 5, 22)
		local W = H * 0.55
		local toward = u and G.flatDir(p, G.pos(u)) or Vector3.new(0, 0, 1)
		local face = S.face(p, toward)
		local box = S.prop("cabinet", "wardrobe", { item.colors[2] or WOOD, WOOD }, H)
		S.place(box, face)
		local speed = me.speed
		me.speed = 0
		me.hover = -(h + 4)
		me.cool = G.now() + 2.6
		if me.special then
			me.special.next = G.now() + 3
		end
		local doors = {}
		for i = 1, 2 do
			doors[i] = S.part({ size = Vector3.new(W * 0.5, H * 0.9, 0.25), color = item.colors[2] or WOOD, mat = "Wood", life = 3 })
		end
		local front = -(H * 0.18 + 0.2)
		local angle = 0
		local shake = 0
		local function placeDoors()
			local base = face * CFrame.new((math.random() - 0.5) * shake, H * 0.5, 0)
			for i = 1, 2 do
				local sgn = i == 1 and -1 or 1
				local hinge = base * CFrame.new(sgn * W * 0.5, 0, front)
				doors[i].CFrame = hinge * CFrame.Angles(0, -sgn * angle, 0) * CFrame.new(-sgn * W * 0.25, 0, 0)
			end
			S.place(box, face * CFrame.new((math.random() - 0.5) * shake, 0, 0))
		end
		placeDoors()
		S.fx("uproot", { pos = p, r = W })
		S.say(p + UP * H, "TOC TOC...", Color3.new(1, 1, 1), 1)
		if withCine and u then
			local side = Vector3.new(-toward.Z, 0, toward.X)
			S.cine(u, {
				title = "C'E' QUALCUNO DENTRO!",
				c = Color3.fromRGB(210, 150, 255),
				shots = {
					{ from = p + toward * H * 1.4 + UP * H * 0.5, at = p + UP * H * 0.5, t = 1.1, fov = 55 },
					{ from = p + toward * H * 1.2 + side * H + UP * H * 0.3, at = p + toward * 4 + UP * h * 0.5, t = 1.0, fov = 65 },
				},
			})
		end
		-- 1) trema
		S.anim(1.0, function(a)
			shake = 0.25 + a * 0.6
			if box.Parent then
				placeDoors()
			end
		end, function()
			shake = 0
			if not live(rec, me) then
				S.remove(box)
				return
			end
			-- 2) le ante si spalancano
			S.say(p + UP * H, "BAM!", Color3.fromRGB(255, 230, 120), 0.7)
			S.fx("poof", { pos = p + toward * 2 + UP * H * 0.4, r = W, c = Color3.fromRGB(80, 60, 90) })
			S.anim(0.25, function(a)
				angle = math.rad(115) * S.ease.back(a)
				if box.Parent then
					placeDoors()
				end
			end)
			-- 3) il mostro salta fuori verso di te e atterra davanti all'armadio
			local land = S.ground(p + toward * (W + 2))
			S.anim(0.55, function(a)
				if me.alive then
					me.pos = p:Lerp(land, a)
					me.hover = -h * (1 - a) * (1 - a) + h * 1.6 * a * (1 - a) * 4 * 0.5
				end
			end, function()
				if not me.alive then
					return
				end
				me.hover = 0
				me.pos = land
				S.fx("thud", { pos = land, r = h })
				if me.model then
					S.pose(me.model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.15)
					S.say(me.model, "GNAM GNAM!", Color3.fromRGB(220, 160, 255), 1)
					G.after(0.6, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "Jaw", CFrame.new(), 0.2)
						end
					end, "mostro")
				end
				me.speed = speed
			end)
			-- l'armadio sparisce
			S.seq({
				{ 1.2, function()
					for i = 1, 2 do
						if doors[i].Parent then
							S.fade(doors[i], 0.5)
						end
					end
					if box.Parent then
						S.fade(box, 0.5)
					end
				end },
			})
		end)
		rec.box = box
	end

	-- combo: rimbalzo addosso, boccone, rutto e sputo
	local function combo(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local h = math.clamp(me.height or 5, 3, 20)
		local speed = me.speed
		me.speed = 0
		local start = me.pos
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(start, tp)
		local land = tp - dir * ((me.radius or 1.5) + 1)
		S.warn(tp, 5, 0.6, item.colors[1])
		S.say(model, "GRRR!", Color3.fromRGB(220, 160, 255), 0.6)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(20), 0, 0), 0.2)
		local swallowed = nil
		local spot = tp
		S.seq({
			-- 1) rimbalzo addosso
			{ 0.6, function()
				if not live(rec, me) then
					return
				end
				S.anim(0.45, function(a)
					if me.alive then
						me.pos = start:Lerp(land, a)
						me.hover = h * 1.2 * 4 * a * (1 - a)
					end
				end, function()
					if not me.alive then
						return
					end
					me.hover = 0
					S.fx("thud", { pos = tp, r = 5 })
					S.hit(me, tp, 4, 5 * k, { knock = 15, fx = item.fx, bag = rec })
				end)
			end },
			-- 2) fauci spalancate: avviso del boccone
			{ 1.15, function()
				if not live(rec, me) then
					return
				end
				spot = S.ground(G.pos(t))
				S.warn(spot, 3.5, 0.6, Color3.fromRGB(255, 80, 80))
				S.pose(model, "Jaw", CFrame.Angles(math.rad(55), 0, 0), 0.25)
				S.say(model, "AAAAAM...", Color3.new(1, 1, 1), 0.7)
			end },
			{ 1.75, function()
				if not live(rec, me) then
					return
				end
				S.pose(model, "Jaw", CFrame.new(), 0.08)
				local list = G.targets(me.team, spot, 3.5)
				local o = list[1] and list[1].u
				if o then
					swallowed = o
					S.fx("bite", { model = model, pos = G.pos(o) })
					S.hit(me, G.pos(o), 0.5, 10 * k, { knock = 0, fx = item.fx, bag = rec })
					S.status(o, "grab", 1.2, 1, me)
					S.say(model, "GNAM!", Color3.fromRGB(255, 200, 120), 0.8)
				else
					S.say(model, "MANCATO?!", Color3.new(1, 1, 1), 0.8)
				end
			end },
			-- 3) rutto: anello d'avviso, poi spinta verde
			{ 2.3, function()
				if not live(rec, me) then
					return
				end
				S.warn(me.pos, 10, 0.55, BURP)
				S.say(model, "HIC!", BURP, 0.5)
			end },
			{ 2.85, function()
				if not live(rec, me) then
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(45), 0, 0), 0.1)
				S.say(model, "BUUUURP!", BURP, 1.1)
				S.fx("nova", { pos = me.pos + UP * h * 0.4, r = 10, c = BURP })
				S.fx("cloud", { pos = me.pos + UP * 1, r = 6, time = 1.2, c = BURP })
				local skip = {}
				if swallowed then
					skip[swallowed] = true
				end
				S.hit(me, me.pos, 10, 4 * k, { knock = 70, skip = skip, bag = rec })
				if swallowed and swallowed.alive then
					local f = me.facing or dir
					G.knock(swallowed, f * 60 + UP * 30)
					S.say(G.pos(swallowed) + UP * 2, "PTUH!", Color3.new(1, 1, 1), 0.8)
				end
			end },
			{ 3.4, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.25)
				end
				me.speed = speed
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for i, me in ipairs(rec.units) do
				if me.alive and me.model then
					wardrobe(rec, me, i == 1)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 5.5,
				range = 22,
				pause = 3.2,
				next = G.now() + 3,
				fn = function(me, t)
					if not live(rec, me) then
						return false
					end
					return combo(me, t, rec)
				end,
			}
		end,
		onEnd = function(rec)
			if rec.box and rec.box.Parent then
				S.remove(rec.box)
			end
		end,
	}
end
