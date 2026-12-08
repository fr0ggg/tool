-- CAVALLO (stella B): entra impennandosi "HIIIIIH!". In battaglia raspa tre volte facendo
-- scintille, la corsia si segna a terra, si impenna e parte al galoppo travolgendo tutto: ogni
-- zoccolata lascia un'impronta a ferro di cavallo che si arroventa (avviso) e scotta chi la pesta.
-- In fondo alla corsa scalcia all'indietro e tre ferri di cavallo volano sui nemici (un cerchio
-- per ciascuno): "CLANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(190, 160, 120)
	local HOT = Color3.fromRGB(255, 120, 40)
	local IRON = Color3.fromRGB(150, 150, 160)

	-- inclina il modello: deg > 0 si impenna (davanti su), deg < 0 scalcia (dietro su)
	local function tilt(me, dur, deg)
		local model = me.model
		local h = math.clamp(me.height or 4, 2, 12)
		S.anim(dur, function(a)
			if not (me.alive and model.Parent) then
				return
			end
			local up = math.sin(a * math.pi)
			local look = me.facing or Vector3.new(0, 0, -1)
			local pivotZ = (deg > 0) and h * 0.4 or -h * 0.4
			local base = S.face(me.pos + UP * (me.hover or 0), look)
			S.place(model, base * CFrame.new(0, 0, pivotZ) * CFrame.Angles(math.rad(deg) * up, 0, 0) * CFrame.new(0, 0, -pivotZ))
		end)
	end

	local function gallop(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, HOT)
		S.hold(me, 3.9)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local len = 24

		-- 1) raspa tre volte e segna la corsia
		for i = 0, 2 do
			S.seq({
				{ i * 0.2, function()
					if me.alive then
						local p = S.ground(me.pos + dir * 1.5)
						S.fx("thud", { pos = p, r = 1.2 })
						S.show("sparkle", p, { c = HOT, n = 5 })
					end
				end },
			})
		end
		for i = 1, 4 do
			S.warn(S.ground(me.pos + dir * (i * 6)), 3, 1.1, c)
		end
		S.seq({
			{ 0.6, function()
				if me.alive and model.Parent then
					tilt(me, 0.5, 50)
					S.say(model, "HIIIIIH!", Color3.new(1, 1, 1), 0.9)
				end
			end },
			-- 2) galoppo con impronte roventi
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("dash", { model = model, c = DUST })
				local from = me.pos
				local prev = from
				local seen = {}
				local printAt = 0
				local prints = {}
				S.anim(0.9, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from + dir * len * S.ease.inOut(a))
					me.pos = p
					me.facing = dir
					S.sweep(me, prev + UP, p + UP, 2.6, 8 * k, { knock = 55, fx = item.fx, bag = rec }, seen)
					prev = p
					if a >= printAt and #prints < 6 then
						printAt = a + 0.16
						local side = Vector3.new(-dir.Z, 0, dir.X) * (((#prints % 2) == 0) and 0.7 or -0.7)
						local at = S.ground(p + side)
						local shoe = S.part({ size = Vector3.new(0.15, 1.6, 1.6), shape = "Cylinder", color = Color3.fromRGB(90, 60, 40), transp = 0.2, life = 3.5, cf = CFrame.new(at + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
						prints[#prints + 1] = { part = shoe, pos = at, born = G.now() }
						S.fx("poof", { pos = at, r = 1, c = DUST })
					end
				end)
				-- le impronte si arroventano dopo 0,5 s e scottano per 2 s (una volta a testa)
				local burned = {}
				S.loop(function(dt, tt)
					if tt > 3.4 or not S.alive(rec) then
						for i = 1, #prints do
							if prints[i].part.Parent then
								S.fade(prints[i].part, 0.4)
							end
						end
						return false
					end
					local now = G.now()
					for i = 1, #prints do
						local pr = prints[i]
						local age = now - pr.born
						if pr.part.Parent then
							if age >= 0.5 and age < 2.5 then
								pr.part.Color = c
								pr.part.Material = Enum.Material.Neon
								local list = G.targets(me.team, pr.pos, 1.6)
								for j = 1, #list do
									local o = list[j].u
									if not burned[o] then
										burned[o] = true
										S.hitOne(me, o, 2 * k, { knock = 5, fx = item.fx, bag = rec })
										S.say(G.pos(o) + UP * 3, "SCOTTA!", c, 0.6)
									end
								end
							elseif age >= 2.5 then
								pr.part.Color = Color3.fromRGB(60, 50, 45)
								pr.part.Material = Enum.Material.Slate
							end
						end
					end
					return true
				end, 4)
			end },
			-- 3) scalcia all'indietro: ferri di cavallo volanti
			{ 2.1, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				tilt(me, 0.45, -35)
				S.pose(model, "LegBL", CFrame.Angles(math.rad(-60), 0, 0), 0.1)
				S.pose(model, "LegBR", CFrame.Angles(math.rad(-60), 0, 0), 0.1)
				S.say(model, "HIH-HIH!", Color3.new(1, 1, 1), 0.7)
				local back = -dir
				local foes = G.targets(me.team, me.pos, 24)
				local base = me.pos + UP * 2 - dir * 1.5
				for i = 1, 3 do
					local land
					local o = foes[i] or foes[1]
					if o and o.u.alive then
						land = S.ground(G.pos(o.u) + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2)
					else
						local ang = math.rad((i - 2) * 25)
						local d = Vector3.new(back.X * math.cos(ang) - back.Z * math.sin(ang), 0, back.X * math.sin(ang) + back.Z * math.cos(ang))
						land = S.ground(me.pos + d * 12)
					end
					S.warn(land, 3, 0.65, IRON)
					local shoe = S.part({ size = Vector3.new(0.35, 1.3, 1.3), shape = "Cylinder", color = IRON, mat = "Metal", life = 2 })
					S.fly(shoe, base, land + UP * 0.4, 0.65, 5, function()
						S.fx("pop", { pos = land, r = 1.5, c = IRON })
						if me.alive and S.alive(rec) then
							local n = S.hit(me, land, 3, 5 * k, { knock = 35, fx = item.fx, bag = rec })
							if n > 0 then
								S.show("label", land + UP * 3, { tx = "CLANG!", c = IRON })
							end
						end
						S.fade(shoe, 0.5)
					end, 3)
				end
			end },
			{ 2.7, function()
				if model.Parent then
					S.pose(model, "LegBL", CFrame.new(), 0.2)
					S.pose(model, "LegBR", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local h = math.clamp(me.height or 4, 2, 12)
					local model = me.model
					local look = me.facing or Vector3.new(0, 0, -1)
					S.anim(0.9, function(a)
						if me.alive and model.Parent then
							local up = math.sin(a * math.pi)
							local base = S.face(me.pos, look)
							S.place(model, base * CFrame.new(0, 0, h * 0.4) * CFrame.Angles(math.rad(55) * up, 0, 0) * CFrame.new(0, 0, -h * 0.4))
						end
					end)
					S.say(model, "HIIIIIIIH!", Color3.new(1, 1, 1), 1.2)
					S.fx("poof", { pos = me.pos, r = 3, c = DUST })
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.6,
				fn = function(me, t)
					return gallop(me, t, rec)
				end,
			}
		end,
	}
end
