-- TROLL (stella C): il troll si china, strappa dal terreno un pezzo di ponte di legno (assi e corde)
-- e se lo carica sopra la testa: "PONTE MIO!". Davanti a lui si segna il cerchio, poi la clava-ponte
-- cala con un "STOCK!" che fa decollare chi c'e' sotto. Il troll si piega dalle risate
-- ("UAH AH AH!"): la risata fa tremare il terreno a ondate. Alla fine il ponte si spacca in assi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local ROPE = Color3.fromRGB(205, 180, 120)
	local MOSS = Color3.fromRGB(110, 150, 70)

	local function smash(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MOSS)
		local h = math.clamp(me.height or 7, 4, 16)
		S.hold(me, 3.2)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local side = Vector3.new(-dir.Z, 0, dir.X)

		-- 1) strappa il pezzo di ponte (asse lunga + due corde)
		local len = h * 0.9
		local plank = S.part({ size = Vector3.new(len * 0.35, 0.5, len), color = WOOD, mat = "WoodPlanks", life = 3.4 })
		local ropes = {
			S.part({ size = Vector3.new(0.2, 0.2, len), color = ROPE, life = 3.4 }),
			S.part({ size = Vector3.new(0.2, 0.2, len), color = ROPE, life = 3.4 }),
		}
		local up = S.ground(me.pos + side * 2.5)
		S.fx("uproot", { pos = up, r = 3 })
		S.say(model, "PONTE MIO!", MOSS, 1)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.4)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(160), 0, 0), 0.4)
		local swing = 0 -- 0 = sopra la testa, 1 = abbattuto davanti
		local function place()
			if not (plank.Parent and me.alive) then
				return
			end
			local pivot = me.pos + UP * h * 0.95
			local base = S.face(pivot, dir) * CFrame.Angles(math.rad(80 - 170 * swing), 0, 0) * CFrame.new(0, 0, -len * 0.5)
			plank.CFrame = base
			ropes[1].CFrame = base * CFrame.new(len * 0.17, 0.35, 0)
			ropes[2].CFrame = base * CFrame.new(-len * 0.17, 0.35, 0)
		end
		S.anim(0.5, function(a)
			if plank.Parent then
				local cf = CFrame.new(up:Lerp(me.pos + UP * h, a))
				plank.CFrame = cf
				ropes[1].CFrame = cf
				ropes[2].CFrame = cf
			end
		end, place)
		local hitAt = S.ground(me.pos + dir * len * 0.9)
		S.warn(hitAt, 5, 0.9, c)

		S.seq({
			{ 0.55, function()
				S.anim(0.35, function()
					place()
				end)
			end },
			-- 2) la clava cala: decollo!
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.18, function(a)
					swing = S.ease.out(a)
					place()
				end, function()
					S.fx("crater", { pos = hitAt, r = 4 })
					S.show("label", hitAt + UP * 4, { tx = "STOCK!", c = WOOD })
					S.hit(me, hitAt, 5, 11 * k, { knock = 20, up = 75, fx = item.fx, bag = rec })
				end)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(30), 0, 0), 0.18)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(30), 0, 0), 0.18)
			end },
			-- 3) risata che fa tremare la terra (tre ondate, la prima avvisata)
			{ 1.4, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.say(model, "UAH AH AH!", MOSS, 1.4)
				S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.2)
				S.warn(S.ground(me.pos), 9, 1.3, c)
			end },
			{ 2.0, function()
				for i = 0, 2 do
					G.after(i * 0.3, function()
						if me.alive and S.alive(rec) then
							local g = S.ground(me.pos)
							S.shake(g, 1.5)
							S.fx("quake", { pos = g, r = 9 })
							S.hit(me, g, 9, 2 * k, { knock = 25, bag = rec })
						end
					end, "risata")
				end
			end },
			-- 4) il ponte si spacca
			{ 2.9, function()
				if plank.Parent then
					S.show("props", plank.Position, { c = WOOD, n = 6, mode = "wedge" })
					S.remove(plank)
					S.remove(ropes[1])
					S.remove(ropes[2])
				end
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "Head", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 18,
				pause = 3,
				fn = function(me, t)
					return smash(me, t, rec)
				end,
			}
		end,
	}
end
