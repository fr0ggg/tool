-- MAGO (stella B): alza il bastone e lo batte a terra; attorno a lui si accende un cerchio di sei
-- rune che girano. Le rune si staccano una alla volta e volano sui nemici (cerchio d'avviso sotto
-- ciascuno): chi viene preso si ritrova chiuso in un ranocchio verde e saltella "CRA!" per 4 secondi,
-- piccolo e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FROG = Color3.fromRGB(90, 200, 70)
	local RUNE = Color3.fromRGB(150, 120, 255)

	-- ranocchio attorno al bersaglio: 4 s piccolo, lento e saltellante
	local function frog(me, t, rec, c)
		if not (t and t.alive) or (t.frogUntil and G.now() < t.frogUntil) then
			return
		end
		t.frogUntil = G.now() + 4
		S.status(t, "shrink", 4, 1, me)
		S.status(t, "slow", 4, 0.5, me)
		S.show("smoke", G.pos(t), { c = FROG, n = 6 })
		local body = S.part({ size = Vector3.new(2.6, 1.8, 2.8), shape = "Ball", color = FROG, transp = 0.25, life = 4.5 })
		local eyeL = S.part({ size = Vector3.new(0.8, 0.8, 0.8), shape = "Ball", color = Color3.new(1, 1, 1), life = 4.5 })
		local eyeR = S.part({ size = Vector3.new(0.8, 0.8, 0.8), shape = "Ball", color = Color3.new(1, 1, 1), life = 4.5 })
		local hopAt = 0.5
		S.loop(function(dt, tt)
			if tt >= 4 or not t.alive or not body.Parent then
				if body.Parent then
					S.fx("poof", { pos = body.Position, r = 2, c = FROG })
				end
				S.remove(body)
				S.remove(eyeL)
				S.remove(eyeR)
				return false
			end
			local p = G.pos(t) + UP * 0.2
			local look = t.root and t.root.CFrame.LookVector or Vector3.new(0, 0, -1)
			local cf = S.face(p, look)
			body.CFrame = cf
			eyeL.CFrame = cf * CFrame.new(-0.6, 0.9, -0.8)
			eyeR.CFrame = cf * CFrame.new(0.6, 0.9, -0.8)
			if tt >= hopAt then
				hopAt = tt + 0.9
				S.say(p + UP * 2, "CRA!", FROG, 0.6)
				G.knock(t, Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 16 + UP * 24)
			end
			return true
		end, 5)
	end

	local function runes(me, t0, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RUNE)
		local h = math.clamp(me.height or 5, 3, 12)
		S.hold(me, 3.2)

		-- 1) alza il bastone e lo batte a terra
		S.pose(model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.3)
		S.say(model, "RUNE, SVEGLIATEVI!", c, 1.1)
		local base = me.pos
		local list = {}
		S.seq({
			{ 0.35, function()
				if not me.alive then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-20), 0, 0), 0.12)
				S.fx("pulse", { pos = base, r = 5, c = c })
				S.shake(base, 0.6)
				-- 2) cerchio di rune che gira
				for i = 1, 6 do
					list[i] = S.part({ size = Vector3.new(1, 0.15, 1), color = c, neon = true, life = 3 })
				end
				S.anim(0.9, function(a)
					for i = 1, #list do
						local r = list[i]
						if r.Parent then
							local ang = i / 6 * math.pi * 2 + a * 4
							local p = base + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4.5 + UP * (0.2 + a * 1.6)
							r.CFrame = CFrame.new(p) * CFrame.Angles(0, ang + math.pi / 4, 0)
						end
					end
				end)
			end },
			-- 3) le rune volano sui nemici
			{ 1.25, function()
				if not (me.alive and S.alive(rec)) then
					for i = 1, #list do
						S.remove(list[i])
					end
					return
				end
				local foes = G.targets(me.team, base, 32)
				if #foes == 0 then
					for i = 1, #list do
						if list[i].Parent then
							S.fade(list[i], 0.4)
						end
					end
					return
				end
				local marked = {}
				for i = 1, #list do
					local r = list[i]
					local o = foes[((i - 1) % #foes) + 1].u
					local land = S.ground(G.pos(o))
					if not marked[o] then
						marked[o] = land
						S.warn(land, 3.2, 0.75, c)
					end
					land = marked[o]
					S.seq({
						{ (i - 1) * 0.08, function()
							if not r.Parent then
								return
							end
							S.fly(r, r.Position, land + UP * 2, 0.7, 5, function()
								S.fx("pop", { pos = land + UP * 2, r = 2, c = c })
								S.remove(r)
								local op = G.pos(o)
								if me.alive and o.alive and Vector3.new(op.X - land.X, 0, op.Z - land.Z).Magnitude < 4.5 then
									S.hitOne(me, o, 3 * k, { knock = 0, fx = item.fx, bag = rec })
									frog(me, o, rec, c)
								end
							end, 2)
						end },
					})
				end
			end },
			{ 3.0, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
					if me.alive then
						S.say(model, "CRA CRA! AH AH!", FROG, 0.9)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 32,
				pause = 3,
				fn = function(me, t)
					return runes(me, t, rec)
				end,
			}
		end,
	}
end
