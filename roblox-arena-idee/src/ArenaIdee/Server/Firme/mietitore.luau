-- MIETITORE (stella D, creatura): la figura incappucciata passa la falce rasoterra in un grande arco e
-- l'erba davanti a lei appassisce (ciuffi marroni): chi ci sta sopra perde le forze e rallenta. Poi
-- capovolge una clessidra sopra il nemico: la sabbia scende con il conto alla rovescia e il cerchio
-- resta acceso; quando la sabbia finisce parte un turbine di foglie secche che spazza via chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WITHER = Color3.fromRGB(130, 95, 50)
	local SAND = Color3.fromRGB(230, 200, 130)
	local GLASS = Color3.fromRGB(210, 230, 240)
	local WOOD = Color3.fromRGB(70, 45, 30)

	local function harvest(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 70, 160))
		local h = math.clamp(me.height or 5, 3, 12)
		S.hold(me, 4.4)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		-- 1) la falce: manico + lama, avviso a ventaglio e poi il giro rasoterra
		local pole = S.part({ size = Vector3.new(0.3, h * 0.9, 0.3), color = WOOD, life = 1.8 })
		local blade = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.8, h * 0.5), color = item.colors[3] or Color3.fromRGB(220, 220, 225), mat = "Metal", life = 1.8 })
		local reach = 8
		for i = -1, 1 do
			local d = (dir + Vector3.new(-dir.Z, 0, dir.X) * i * 0.6).Unit
			S.warn(S.ground(me.pos + d * reach * 0.6), 3, 0.7, WITHER)
		end
		S.say(model, "SSSSH...", GLASS, 0.8)
		S.anim(1.1, function(a)
			if not (me.alive and pole.Parent) then
				return
			end
			local swing = (a < 0.65) and (-1.2 + a * 0.3) or (-1 + (a - 0.65) / 0.35 * 2.4)
			local cf = S.face(me.pos + UP * h * 0.45, dir) * CFrame.Angles(0, swing, 0) * CFrame.new(0, 0, -1.5) * CFrame.Angles(-0.6, 0, 0)
			pole.CFrame = cf
			blade.CFrame = cf * CFrame.new(0, -h * 0.45, -h * 0.25)
		end, function()
			S.fade(pole, 0.3)
			S.fade(blade, 0.3)
			if not (me.alive and S.alive(rec)) then
				return
			end
			-- l'erba appassisce: ciuffi marroni a ventaglio
			for i = -2, 2 do
				local d = (dir + Vector3.new(-dir.Z, 0, dir.X) * i * 0.35).Unit
				S.part({ shape = "Wedge", size = Vector3.new(0.6, 0.8, 1), cf = CFrame.new(S.ground(me.pos + d * reach * 0.7) + UP * 0.4), color = WITHER, life = 2.5 })
			end
			S.cone(me, me.pos, dir, reach + 2, 110, 3 * k, { knock = 5, slow = 2.5, fx = item.fx, bag = rec })
		end)
		-- 2) la clessidra sopra il nemico: mira bloccata al momento del giro
		S.seq({ { 1.3, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				return
			end
			local p = S.ground(G.pos(t))
			local top = p + UP * 9
			local parts = {
				S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3, 3), color = WOOD, life = 2.6 }),
				S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3, 3), color = WOOD, life = 2.6 }),
				S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = GLASS, mat = "Glass", transp = 0.6, life = 2.6 }),
				S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = GLASS, mat = "Glass", transp = 0.6, life = 2.6 }),
			}
			local upper = S.part({ size = Vector3.new(1.6, 1.4, 1.6), color = SAND, mat = "Sand", life = 2.6 })
			local lower = S.part({ size = Vector3.new(1.6, 0.1, 1.6), color = SAND, mat = "Sand", life = 2.6 })
			S.warn(p, 5, 1.8, WITHER)
			S.show("count", top + UP * 3, { n = 3, tx = "!", c = SAND })
			S.say(model, "IL TEMPO...", GLASS, 1)
			S.anim(1.8, function(a)
				local flip = math.min(1, a * 4)
				local base = CFrame.new(top) * CFrame.Angles(0, 0, math.pi * (1 - flip))
				parts[1].CFrame = base * CFrame.new(0, 2.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
				parts[2].CFrame = base * CFrame.new(0, -2.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
				parts[3].CFrame = base * CFrame.new(0, 1.2, 0)
				parts[4].CFrame = base * CFrame.new(0, -1.2, 0)
				local s = (flip < 1) and 0 or (a - 0.25) / 0.75
				upper.Size = Vector3.new(1.6, math.max(0.1, 1.4 * (1 - s)), 1.6)
				lower.Size = Vector3.new(1.6, math.max(0.1, 1.4 * s), 1.6)
				upper.CFrame = base * CFrame.new(0, 0.6 + upper.Size.Y / 2 - 0.2, 0)
				lower.CFrame = base * CFrame.new(0, -1.9 + lower.Size.Y / 2, 0)
			end, function()
				for i = 1, 4 do
					S.fade(parts[i], 0.3)
				end
				S.fade(upper, 0.3)
				S.fade(lower, 0.3)
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- 3) il turbine di foglie secche
				S.fx("vortex", { pos = p, r = 5, c = WITHER, time = 1 })
				S.show("props", p + UP * 2, { mode = "wedge", c = WITHER, c2 = Color3.fromRGB(200, 120, 40), n = 14, r = 6, size = 0.5 })
				S.show("label", p + UP * 6, { tx = "TEMPO SCADUTO!", c = SAND })
				S.hit(me, p, 5, 10 * k, { knock = 55, up = 35, fx = item.fx, bag = rec })
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7.5,
				range = 24,
				pause = 3.4,
				fn = function(me, t)
					return harvest(me, t, rec)
				end,
			}
		end,
	}
end
