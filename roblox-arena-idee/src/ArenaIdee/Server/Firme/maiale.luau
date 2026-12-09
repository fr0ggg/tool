-- MAIALE (stella B): si rotola felice "OINK OINK!" e attorno a lui si allarga una pozza di fango
-- scivoloso: chi ci mette piede scivola e barcolla. Poi abbassa il muso, raspa (fila di cerchi a
-- terra) e carica a testa bassa "OINK!": chi prende vola via come un birillo e travolge chi gli sta
-- vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(105, 70, 40)
	local PINK = Color3.fromRGB(255, 160, 180)

	local function mudPool(me, rec, at, r)
		local pool = S.part({ size = Vector3.new(0.3, 0.5, 0.5), shape = "Cylinder", color = MUD, mat = "Mud", life = 7, cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		S.anim(0.8, function(a)
			if pool.Parent then
				pool.Size = Vector3.new(0.3, r * 2 * S.ease.out(a), r * 2 * S.ease.out(a))
			end
		end)
		local slipped = {}
		S.loop(function(dt, tt)
			if tt > 6 or not S.alive(rec) or not pool.Parent then
				if pool.Parent then
					S.fade(pool, 0.6)
				end
				return false
			end
			if tt < 0.6 then
				return true
			end
			local list = G.targets(me.team, at, r)
			local now = G.now()
			for i = 1, #list do
				local o = list[i].u
				S.status(o, "slow", 0.5, 0.5, me)
				if not slipped[o] or now - slipped[o] > 1.5 then
					slipped[o] = now
					local d = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
					if d.Magnitude < 0.05 then
						d = Vector3.new(1, 0, 0)
					end
					G.knock(o, d.Unit * 28 + UP * 6)
					S.say(G.pos(o) + UP * 3, "SCIVOLO!", MUD, 0.7)
					S.fx("poof", { pos = S.ground(G.pos(o)), r = 1.5, c = MUD })
				end
			end
			return true
		end, 7)
	end

	local function charge(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local h = math.clamp(me.height or 3, 1.5, 10)
		S.hold(me, 3.4)
		local start = me.pos

		-- 1) si rotola nel fango
		S.say(model, "OINK OINK!", PINK, 1)
		mudPool(me, rec, start, 6 * math.sqrt(math.clamp(item.size or 1, 0.7, 2)))
		local face0 = me.facing or Vector3.new(0, 0, -1)
		S.anim(0.8, function(a)
			if me.alive and model.Parent then
				local center = me.pos + UP * h * 0.5
				S.place(model, S.face(center, face0) * CFrame.Angles(0, 0, a * math.pi * 4) * CFrame.new(0, -h * 0.5, 0))
				if math.random() < 0.25 then
					S.fx("poof", { pos = me.pos, r = 1.5, c = MUD })
				end
			end
		end)

		-- 2) raspa e mira (avviso lungo la corsa)
		local len = 22
		local dir
		S.seq({
			{ 0.9, function()
				if not (me.alive and model.Parent) then
					return
				end
				local goal = t.alive and G.pos(t) or (me.pos + face0 * 10)
				dir = G.flatDir(me.pos, goal)
				me.facing = dir
				S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.2)
				for i = 1, 4 do
					S.warn(S.ground(me.pos + dir * (i * 5.5)), 2.8, 0.7, c)
				end
				for i = 0, 2 do
					S.seq({
						{ i * 0.2, function()
							S.fx("poof", { pos = me.pos - dir * h * 0.4, r = 1, c = MUD })
						end },
					})
				end
			end },
			-- 3) carica a testa bassa
			{ 1.6, function()
				if not (me.alive and dir and S.alive(rec)) then
					return
				end
				S.say(model, "OINK!", PINK, 0.8)
				S.fx("dash", { model = model, c = c })
				local from = me.pos
				local prev = from
				local seen = {}
				S.anim(0.8, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from + dir * len * a)
					me.pos = p
					me.facing = dir
					local hit = S.sweep(me, prev + UP, p + UP, 2.4, 7 * k, { knock = 55, stun = 0.5, fx = item.fx, bag = rec }, seen)
					for i = 1, #hit do
						local o = hit[i]
						S.show("label", G.pos(o) + UP * 3, { tx = "OINK! TUTTI GIU'!", c = c })
						-- birilli: chi e' vicino viene travolto
						local at = G.pos(o)
						S.seq({
							{ 0.25, function()
								if not S.alive(rec) then
									return
								end
								local near = G.targets(me.team, at, 6)
								for j = 1, #near do
									local n = near[j].u
									if not seen[n] then
										seen[n] = true
										S.hitOne(me, n, 4 * k, { knock = 40, bag = rec })
										S.say(G.pos(n) + UP * 3, "BIRILLO!", c, 0.7)
									end
								end
							end },
						})
					end
					prev = p
				end, function()
					if model.Parent then
						S.pose(model, "Head", CFrame.new(), 0.2)
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 26,
				pause = 3.2,
				fn = function(me, t)
					return charge(me, t, rec)
				end,
			}
		end,
	}
end
