-- DRAGO (stella A): cala dal cielo con una cinematica, ruggisce facendo tremare il terreno,
-- poi combatte da solo: ogni tanto spalanca le fauci e soffia un'ondata di fuoco a ventaglio.
return function(G, S)
	local F = {}
	F.npcCd = 5

	local FIRE = Color3.fromRGB(255, 120, 30)

	-- soffio di fuoco: fauci aperte, tre vampate a ventaglio che bruciano
	local function breath(npc, toward, dmg, fx)
		local model = npc.model
		if not model or not model.Parent then
			return
		end
		local h = S.height(model)
		local from = npc.pos + Vector3.new(0, h * 0.7, 0)
		local dir = Vector3.new(toward.X - from.X, 0, toward.Z - from.Z)
		if dir.Magnitude < 0.1 then
			dir = npc.facing or Vector3.new(0, 0, -1)
		end
		dir = dir.Unit
		local c = G.fxColor(fx, FIRE)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.15)
		S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, 0), 0.2)
		S.say(model, "ROAAAR!", Color3.fromRGB(255, 170, 60), 1)
		for i = 0, 2 do
			S.seq({
				{ 0.15 + i * 0.22, function()
					if not model.Parent then
						return
					end
					local side = (i - 1) * 0.35
					local d = (dir + Vector3.new(-dir.Z, 0, dir.X) * side).Unit
					S.fx("cone", { from = from, dir = d, range = 26, c = c })
					S.cone(npc, from, d, 26, 40, dmg * 0.5, { fx = { fire = true }, burn = 3, knock = 15 })
				end },
			})
		end
		S.seq({
			{ 0.9, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
			end },
		})
	end

	function F.use(u, item, aim, ps)
		local spot = S.aim(u, aim, 24)
		local dir = S.dir(u, aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local h = (item.height or 8) * (item.size or 1)
		-- ombra che si allarga e cinematica: guardi in alto mentre scende
		local shadow = S.part({ size = Vector3.new(0.2, h * 2, h * 2), cf = CFrame.new(S.ground(spot) + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = Color3.new(0, 0, 0), transp = 0.5, life = 1.6 })
		S.anim(1.2, function(a)
			if shadow.Parent then
				shadow.Transparency = 0.85 - 0.4 * a
				shadow.Size = Vector3.new(0.2, h * (0.5 + 1.5 * a), h * (0.5 + 1.5 * a))
			end
		end)
		S.cine(u, {
			title = "IL DRAGO E' ARRIVATO",
			c = Color3.fromRGB(255, 190, 80),
			shots = {
				{ from = G.pos(u) - dir * 6 + Vector3.new(0, 3, 0), at = spot + Vector3.new(0, h * 3, 0), t = 0.9, fov = 70 },
				{ from = spot + side * h * 2 + dir * h + Vector3.new(0, h * 0.4, 0), at = spot + Vector3.new(0, h * 0.6, 0), t = 1.4, fov = 50 },
			},
		})
		S.seq({
			{ 1.0, function()
				local count = math.max(1, math.min(3, item.count or 1))
				for i = 1, count do
					local pos = spot + side * ((i - (count + 1) / 2) * h * 1.2)
					local npc = S.summon(u, item, { pos = pos })
					if npc then
						S.say(npc.model, "ROOOAR!", Color3.fromRGB(255, 150, 50), 1.2)
					end
				end
				S.shake(spot, 2)
				S.hit(u, spot, h * 1.5, item.d * 0.6, { knock = 60, fx = item.fx })
				S.fx("nova", { pos = spot, r = h * 1.8, c = G.fxColor(item.fx, FIRE) })
			end },
		})
	end

	function F.npc(npc, target, dist)
		breath(npc, G.pos(target), npc.dmg or 25, npc.fx or {})
		return 1.2
	end

	return F
end
