-- YETI (stella B): lo yeti si china e spinge una palla di neve che rotola e cresce davanti a lui, la
-- alza sopra la testa ("HNNGH!") e la scaglia sul cerchio segnato: chi viene preso resta incastrato
-- dentro un pupazzo di neve (palla, testa, carota e occhi di carbone) finche' non si sgretola.
-- Poi si batte il petto e ruggisce: dall'alto scende una mini-valanga di blocchi di neve.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(150, 210, 255)

	-- pupazzo di neve attorno a chi e' incastrato (segue la vittima finche' dura)
	local function snowman(o, time)
		local base = S.part({ shape = "Ball", size = Vector3.new(4.6, 4.6, 4.6), color = SNOW, mat = "Snow", transp = 0.15, life = time + 0.3 })
		local head = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.8, 2.8), color = SNOW, mat = "Snow", life = time + 0.3 })
		local nose = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.35, 0.35), color = Color3.fromRGB(255, 140, 30), life = time + 0.3 })
		local e1 = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(20, 20, 20), life = time + 0.3 })
		local e2 = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(20, 20, 20), life = time + 0.3 })
		local face = Vector3.new(0, 0, -1)
		S.anim(time, function(a)
			if not (o.alive and base.Parent) then
				return
			end
			local g = S.ground(G.pos(o))
			local cf = CFrame.lookAt(g, g + face)
			base.CFrame = cf * CFrame.new(0, 2.1, 0)
			head.CFrame = cf * CFrame.new(0, 5.2, 0)
			nose.CFrame = cf * CFrame.new(0, 5.2, -1.6) * CFrame.Angles(0, math.pi / 2, 0)
			e1.CFrame = cf * CFrame.new(-0.5, 5.7, -1.2)
			e2.CFrame = cf * CFrame.new(0.5, 5.7, -1.2)
		end, function()
			local p = base.Position
			for _, x in ipairs({ base, head, nose, e1, e2 }) do
				S.remove(x)
			end
			S.show("props", p, { c = SNOW, n = 12, mode = "ball" })
			S.fx("poof", { pos = p, r = 3, c = SNOW })
			S.say(p + UP * 3, "POF!", ICE, 0.6)
		end)
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 7, 4, 16)
		local c = G.fxColor(item.fx, ICE)
		me.busy = true
		me.dash = nil
		S.hold(me, 4.2)
		local function done()
			me.busy = nil
			S.release(me)
			if model.Parent then
				for _, j in ipairs({ "ArmL", "ArmR", "Head" }) do
					S.pose(model, j, CFrame.new(), 0.3)
				end
			end
		end
		local f = G.flatDir(me.pos, G.pos(t))
		me.facing = f
		-- 1) si china e fa rotolare la palla che cresce
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-60), 0, 0), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-60), 0, 0), 0.3)
		S.say(model, "HNNGH!", SNOW, 0.8)
		local SB = math.clamp(h * 0.45, 3, 7)
		local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SNOW, mat = "Snow", life = 4 })
		local start = me.pos
		S.anim(0.9, function(a)
			if not (me.alive and ball.Parent) then
				return
			end
			local s = 1 + (SB - 1) * a
			me.pos = S.ground(start + f * (3 * a))
			ball.Size = Vector3.new(s, s, s)
			local p = S.ground(me.pos + f * (h * 0.35 + s * 0.5)) + UP * (s * 0.5)
			ball.CFrame = CFrame.new(p) * CFrame.Angles(-a * 12, 0, 0)
			if math.floor(a * 6) ~= math.floor((a - 0.03) * 6) then
				S.fx("poof", { pos = S.ground(p), r = 1.2, c = SNOW })
			end
		end)
		S.seq({
			-- 2) la alza sopra la testa
			{ 0.95, function()
				if not (me.alive and S.alive(rec)) then
					S.remove(ball)
					done()
					return
				end
				S.pose(model, "ArmL", CFrame.Angles(math.rad(160), 0, 0), 0.3)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.3)
				local from = ball.Position
				S.anim(0.3, function(a)
					if ball.Parent and me.alive then
						ball.CFrame = CFrame.new(from:Lerp(me.pos + UP * (h + SB * 0.4), S.ease.out(a)))
					end
				end)
			end },
			-- 3) mira (cerchio) e lancio
			{ 1.25, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					S.remove(ball)
					done()
					return
				end
				local at = S.ground(G.pos(t))
				S.warn(at, SB * 0.6 + 2, 0.8, c)
				S.say(model, "GRAAAH!", c, 0.7)
				S.seq({ { 0.15, function()
					if not (me.alive and ball.Parent) then
						S.remove(ball)
						return
					end
					S.pose(model, "ArmL", CFrame.Angles(math.rad(-30), 0, 0), 0.15)
					S.pose(model, "ArmR", CFrame.Angles(math.rad(-30), 0, 0), 0.15)
					S.fly(ball, ball.Position, at + UP * (SB * 0.4), 0.65, 6, function()
						S.remove(ball)
						if not S.alive(rec) then
							return
						end
						S.fx("blast", { pos = at, r = SB, c = SNOW })
						S.shake(at, 1.2)
						local _, list = S.hit(me, at, SB * 0.6 + 2, 11 * k, { knock = 0, freeze = 1.8, fx = item.fx, bag = rec })
						if list[1] then
							snowman(list[1].u, 1.8)
							S.show("label", at + UP * 6, { tx = "PUPAZZO!", c = ICE })
						end
						for i = 2, #list do
							S.fx("poof", { pos = G.pos(list[i].u), r = 2, c = SNOW })
						end
					end, 1.5)
				end } })
			end },
			-- 4) si batte il petto e ruggisce: mini-valanga
			{ 2.35, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.2)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(40), 0, math.rad(30)), 0.12)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(40), 0, math.rad(-30)), 0.12)
				S.say(model, "ROOOAAARGH!", c, 1)
				S.show("shake", me.pos, { r = 30, size = 0.8 })
				local center = S.ground(t.alive and G.pos(t) or (me.pos + f * 10))
				local side = Vector3.new(-f.Z, 0, f.X)
				local spots = { center, S.ground(center + side * 5 + f * 2), S.ground(center - side * 5 - f * 2) }
				for i = 1, #spots do
					S.warn(spots[i], 3.5, 0.85, ICE)
				end
				S.show("glyphs", center + UP * 10, { tx = "*", c = SNOW, n = 14, r = 8, dur = 1.2, mode = "rain" })
				S.seq({ { 0.25, function()
					for i = 1, #spots do
						local sp = spots[i]
						local chunk = S.part({ size = Vector3.new(2.6, 2.2, 2.6), cf = CFrame.new(sp + UP * 26) * CFrame.Angles(i, i * 2, 0), color = SNOW, mat = "Snow", life = 2 })
						S.fly(chunk, sp + UP * 26 + side * (i - 2) * 3, sp + UP * 1, 0.6 + i * 0.03, 0, function()
							S.fx("poof", { pos = sp, r = 3, c = SNOW })
							S.fx("thud", { pos = sp, r = 3 })
							S.hit(me, sp, 3.5, 5 * k, { knock = 25, slow = 2, bag = rec })
							S.fade(chunk, 0.4)
						end, 1)
					end
				end } })
			end },
			{ 3.6, done },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.8,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
