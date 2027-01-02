-- MOSTRO (stella A, summon): un armadio spunta davanti a te, trema ("TOC TOC..."), le ante si spalancano
-- e ne salta fuori il mostro pieno di denti (cinematica). Ma il mostrone ha un segreto: ai piedi del
-- nemico spunta un TOPOLINO, "SQUIT!", e lui va nel panico: "AIUTO! UN TOPOLINO!". Saltella di qua e di la'
-- attorno al nemico pestando i piedi (ogni salto ha il suo cerchio), e l'ultimo balzo, a occhi chiusi,
-- gli piomba proprio addosso. Il topolino scappa via tranquillo: "...ERA COSI' PICCOLO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 50)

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


	-- il topolino: corpo, orecchie, coda
	local function mouse(at, look, life)
		local GREY = Color3.fromRGB(165, 160, 170)
		local m = {
			{ S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = GREY, life = life }), CFrame.new(0, 0.5, 0) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(255, 170, 190), life = life }), CFrame.new(-0.35, 1.05, -0.2) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(255, 170, 190), life = life }), CFrame.new(0.35, 1.05, -0.2) },
			{ S.part({ size = Vector3.new(0.12, 0.12, 1.4), color = GREY, life = life }), CFrame.new(0, 0.35, 1.2) },
		}
		local st = { at = at, look = look }
		S.loop(function(dt, t)
			if not m[1][1].Parent then
				return false
			end
			local cf = S.face(st.at + UP * math.abs(math.sin(t * 20)) * 0.2, st.look)
			for i = 1, #m do
				m[i][1].CFrame = cf * m[i][2]
			end
			return true
		end, life)
		return st, m
	end

	-- combo: il topolino e il panico
	local function combo(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local h = math.clamp(me.height or 5, 3, 20)
		local speed = me.speed
		me.speed = 0
		S.hold(me, 3)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		if dir.Magnitude < 0.1 then
			dir = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local ms, mparts = mouse(tp + side * 1.5, -dir, 3.4)
		S.say(tp + side * 1.5 + UP * 2, "SQUIT!", Color3.new(1, 1, 1), 0.6)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(50), 0, 0), 0.15)
		S.say(model, "AIUTO! UN TOPOLINO!", Color3.fromRGB(220, 160, 255), 0.9)
		S.show("glyphs", me.pos + UP * h, { tx = "!", c = Color3.fromRGB(255, 230, 120), n = 4 })
		-- tre balzi: due attorno al nemico e l'ultimo addosso
		local spots = { tp - dir * 3 + side * 2.5, tp - dir * 3 - side * 2.5, tp }
		local times = { 0.75, 1.4, 2.1 }
		local last = me.pos
		for i = 1, 3 do
			G.after(times[i] - 0.6, function()
				if not live(rec, me) then
					return
				end
				S.warn(S.ground(spots[i]), i == 3 and 4.5 or 3.5, 0.6, item.colors[1])
			end, "mostro avviso")
			G.after(times[i] - 0.35, function()
				if not live(rec, me) then
					return
				end
				local from = last
				local to = S.ground(spots[i])
				last = to
				S.say(model, i == 3 and "AAAAH!" or "IIIH!", Color3.new(1, 1, 1), 0.35)
				S.anim(0.35, function(a)
					if me.alive then
						me.pos = from:Lerp(to, a)
						me.hover = h * (i == 3 and 1.4 or 0.8) * 4 * a * (1 - a)
					end
				end, function()
					if not live(rec, me) then
						return
					end
					me.hover = 0
					S.fx("thud", { pos = to, r = i == 3 and 5 or 3.5 })
					if i == 3 then
						S.show("label", to + UP * h, { tx = "PATAPUNF!", c = Color3.fromRGB(220, 160, 255), size = 1.3 })
						S.shake(to, 0.7)
						S.hit(me, to, 4.5, 9 * k, { knock = 26, up = 14, fx = item.fx, bag = rec })
					else
						S.show("label", to + UP * h, { tx = "TUMP!", c = Color3.fromRGB(220, 160, 255), size = 0.9 })
						S.hit(me, to, 3.5, 4 * k, { knock = 12, fx = item.fx, bag = rec })
					end
				end)
				-- il topolino si sposta, tranquillo
				local m0 = ms.at
				local m1 = S.ground(tp + side * ((i % 2 == 0) and 2 or -2) + dir * 1.5)
				S.anim(0.3, function(a)
					ms.at = m0:Lerp(m1, a)
					ms.look = G.flatDir(m0, m1).Magnitude > 0.1 and G.flatDir(m0, m1) or ms.look
				end)
			end, "mostro balzo")
		end
		G.after(2.6, function()
			if model.Parent then
				S.pose(model, "Jaw", CFrame.new(), 0.25)
				S.say(model, "...ERA COSI' PICCOLO.", Color3.fromRGB(220, 160, 255), 0.8)
			end
			local m0 = ms.at
			local m1 = m0 + dir * 10
			ms.look = dir
			S.anim(0.6, function(a)
				ms.at = m0:Lerp(m1, a)
			end, function()
				for i = 1, #mparts do
					S.fade(mparts[i][1], 0.2)
				end
			end)
			me.speed = speed
		end, "mostro fine")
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
