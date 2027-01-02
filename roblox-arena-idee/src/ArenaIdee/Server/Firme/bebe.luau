-- BEBE' (stella D, creature): il primo bebe' tira su col naso ("hic... hic...", cerchio d'avviso), poi
-- piange "UEEEEH!" con due fontanelle di lacrime: tre onde sonore spingono via tutti. Subito dopo lancia
-- il biberon come una granata di latte (cerchio d'avviso dove cade): "SPLASH!", pozza che rallenta.
-- Finale: ciuccio in bocca e risatina "HIHI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEAR = Color3.fromRGB(120, 200, 255)
	local MILK = Color3.fromRGB(250, 250, 240)
	local PINK = Color3.fromRGB(255, 160, 200)

	local function tantrum(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		me.busy = true
		S.hold(me, 3)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, TEAR)
		local R = 9 * math.clamp(item.size or 1, 0.8, 1.5)
		local h = math.clamp(me.height or 3, 1.5, 8)
		local home = me.pos
		S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.4)
		S.say(model, "hic... hic...", TEAR, 0.7)
		S.warn(home, R, 0.7, c)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(15), 0, 0), 0.1)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-150), 0, 0), 0.1)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.1)
				S.say(model, "UEEEEH!", TEAR, 1.2)
				-- fontanelle di lacrime
				local f = me.facing or Vector3.new(0, 0, -1)
				local side = Vector3.new(-f.Z, 0, f.X)
				for i = 1, 4 do
					local sgn = (i % 2 == 1) and 1 or -1
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = TEAR, transp = 0.2, life = 1 })
					S.fly(drop, home + UP * h * 0.8, S.ground(home + side * sgn * (2 + i * 0.6)), 0.5 + i * 0.08, 2.5, function()
						S.remove(drop)
					end)
				end
				for i = 1, 3 do
					G.after((i - 1) * 0.15, function()
						S.show("ring", home, { c = TEAR, r = R * (0.6 + i * 0.25) })
					end)
				end
				S.hit(me, home, R, 4 * k, { knock = 60, up = 20, fx = item.fx, bag = rec })
			end },
			-- la granata di latte
			{ 1.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local e = (t.alive and t) or S.enemy(S.owner(rec), 40)
				local lp = S.ground(e and G.pos(e) or (home + (me.facing or Vector3.new(0, 0, -1)) * 8))
				S.warn(lp, 4.5, 0.8, MILK)
				local bottle = S.prop("bottle", "milk", { MILK, PINK }, 1.2)
				S.fly(bottle, home + UP * h, lp + UP * 0.5, 0.8, 7, function()
					S.remove(bottle)
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.boom(me, lp + UP, 4.5, 9 * k, { knock = 15, slow = 2, fx = item.fx, c = MILK, bag = rec })
					S.show("label", lp + UP * 4, { tx = "SPLASH!", c = MILK })
					local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 7, 7), cf = CFrame.new(lp + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = MILK, life = 3 })
					S.fade(puddle, 2.8)
				end, 2)
			end },
			-- ciuccio e risatina
			{ 2.4, function()
				if not (me.alive and model.Parent) then
					me.busy = nil
					return
				end
				S.pose(model, "Head", CFrame.new(), 0.2)
				S.pose(model, "ArmL", CFrame.new(), 0.2)
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				local f = me.facing or Vector3.new(0, 0, -1)
				local dummy = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), cf = CFrame.new(me.pos + UP * h * 0.75 + f * 0.6), color = PINK, life = 1.6 })
				S.fade(dummy, 1.5)
				S.say(model, "HIHI!", PINK, 1)
				S.show("sparkle", model, { c = PINK, n = 6 })
			end },
			{ 3, function()
				me.busy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- solo il primo bebe' fa il capriccio (gli altri piangono come sempre)
			rec.bbLeader = rec.bbLeader or u
			if rec.bbLeader ~= u then
				return
			end
			u.special = {
				every = 8,
				range = 22,
				pause = 2.8,
				next = G.now() + 1,
				fn = function(me, t)
					return tantrum(me, t, rec)
				end,
			}
		end,
	}
end
