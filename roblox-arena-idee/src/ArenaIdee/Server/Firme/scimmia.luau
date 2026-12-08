-- SCIMMIA (stella B): salta di testa in testa sui nemici (cerchietto giallo prima di ogni salto,
-- "BONK!") e da ogni punto da cui salta lascia cadere una buccia di banana: chi la pesta fa un
-- capitombolo. Alla fine scende, si batte il petto "UH! UH! UH!" e fa una gran pernacchia
-- che confonde chi le sta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PEEL = Color3.fromRGB(255, 220, 50)
	local TONGUE = Color3.fromRGB(240, 110, 130)

	-- bucce lasciate a terra: un solo ciclo per idea
	local function peels(me, rec)
		if rec.peelLoop then
			return
		end
		rec.peelLoop = true
		rec.peels = rec.peels or {}
		local k = S.mul(rec.item)
		S.loop(function()
			if not S.alive(rec) then
				for _, p in ipairs(rec.peels) do
					S.remove(p.part)
				end
				rec.peelLoop = nil
				return false
			end
			local now = G.now()
			local keep = {}
			for _, p in ipairs(rec.peels) do
				if p.part.Parent and now < p.dies then
					local list = G.targets(me.team, p.pos, 1.8)
					local t = list[1] and list[1].u
					if t and now >= p.armed then
						S.status(t, "stun", 0.8, 1, me)
						G.knock(t, G.flatDir(p.pos, G.pos(t)) * 20 + UP * 22)
						S.hitOne(me, t, 3 * k, { knock = 0, bag = rec })
						S.say(G.pos(t) + UP * 3, "CAPITOMBOLO!", PEEL, 0.8)
						S.spin(p.part, 2, 0.3)
						S.fade(p.part, 0.4)
					else
						keep[#keep + 1] = p
					end
				else
					S.remove(p.part)
				end
			end
			rec.peels = keep
			return true
		end, 30)
	end

	local function dropPeel(me, rec, at)
		local part = S.part({ size = Vector3.new(0.3, 1.6, 1.6), shape = "Cylinder", color = PEEL, life = 8 })
		part.CFrame = CFrame.new(at + UP * 0.2) * CFrame.Angles(0, math.random() * 6, math.pi / 2)
		rec.peels = rec.peels or {}
		-- si arma dopo 0,5 s (si vede cadere)
		rec.peels[#rec.peels + 1] = { part = part, pos = at, armed = G.now() + 0.5, dies = G.now() + 7 }
		peels(me, rec)
	end

	local function hop(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PEEL)
		S.hold(me, 4.2)
		local foes = G.targets(me.team, me.pos, 28)
		local chain = {}
		for i = 1, 3 do
			local o = foes[((i - 1) % math.max(1, #foes)) + 1]
			chain[i] = (o and o.u) or t
		end
		S.say(model, "UK UK!", c, 0.7)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(150), 0, 0), 0.2)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.2)

		-- 1) tre salti di testa in testa
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.75, function()
					local o = chain[i]
					if not (me.alive and S.alive(rec) and o and o.alive) then
						return
					end
					local land = S.ground(G.pos(o))
					S.warn(land, 2.6, 0.55, c)
					local from = me.pos
					local fromH = me.hover or 0
					dropPeel(me, rec, S.ground(from))
					local headH = math.clamp((o.height or 5), 3, 8)
					S.anim(0.55, function(a)
						if me.alive then
							me.pos = S.ground(from:Lerp(land, a))
							me.hover = fromH + (headH - fromH) * a + 6 * 4 * a * (1 - a)
							me.facing = G.flatDir(from, land)
						end
					end, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						if o.alive and Vector3.new(G.pos(o).X - land.X, 0, G.pos(o).Z - land.Z).Magnitude < 3 then
							S.hitOne(me, o, 4 * k, { knock = 8, fx = item.fx, bag = rec })
							S.show("label", land + UP * (headH + 3), { tx = "BONK!", c = c })
						end
						S.fx("pop", { pos = land + UP * headH, r = 1.5, c = c })
					end)
				end },
			})
		end

		-- 2) scende, si batte il petto e fa la pernacchia
		S.seq({
			{ 2.3, function()
				if not me.alive then
					return
				end
				local from = me.pos
				local side = Vector3.new(-(me.facing or Vector3.new(0, 0, -1)).Z, 0, (me.facing or Vector3.new(0, 0, -1)).X)
				local to = S.ground(from + side * 3)
				local h0 = me.hover or 0
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
						me.hover = h0 * (1 - a)
					end
				end)
			end },
			{ 2.6, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.say(model, "UH! UH! UH!", Color3.fromRGB(200, 150, 100), 1)
				for i = 0, 5 do
					S.seq({
						{ i * 0.12, function()
							if model.Parent then
								local l = (i % 2 == 0) and 60 or 20
								S.pose(model, "ArmL", CFrame.Angles(math.rad(l), 0, math.rad(-30)), 0.08)
								S.pose(model, "ArmR", CFrame.Angles(math.rad(80 - l), 0, math.rad(30)), 0.08)
							end
						end },
					})
				end
				S.fx("pulse", { pos = me.pos, r = 7, c = TONGUE })
			end },
			{ 3.4, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmL", CFrame.new(), 0.2)
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				S.say(model, "PFFFRRRR!", TONGUE, 1)
				local h = math.clamp(me.height or 3, 1.5, 8)
				local look = me.facing or Vector3.new(0, 0, -1)
				local tongue = S.part({ size = Vector3.new(0.5, 0.2, 1.4), color = TONGUE, life = 0.8 })
				tongue.CFrame = S.face(me.pos + UP * h * 0.75 + look * 0.8, look)
				S.fade(tongue, 0.7)
				S.show("glyphs", me.pos + UP * h, { tx = "~", c = TONGUE, n = 6, mode = "burst" })
				local list = G.targets(me.team, me.pos, 7)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, me)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 4,
				fn = function(me, t)
					return hop(me, t, rec)
				end,
			}
		end,
	}
end
