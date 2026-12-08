-- CAPITANO PIRATA (stella B): alza la sciabola e grida "ALL'ARREMBAGGIO!". Lancia l'uncino legato
-- a una corda (cerchio dove cadra'): se aggancia qualcuno lo tira a se' ("VIENI QUI, MOZZO!").
-- Poi fischia: un barile cade dietro di lui, una fila di cerchi segna la strada e il barile rotola
-- travolgendo tutta la fila, finche' si sfascia in una pioggia di dobloni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local ROPE = Color3.fromRGB(150, 110, 60)
	local IRON = Color3.fromRGB(120, 120, 130)

	local function board(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local h = math.clamp(me.height or 5, 3, 12)
		S.hold(me, 3.8)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.25)
		S.say(model, "ALL'ARREMBAGGIO!", Color3.fromRGB(255, 90, 70), 1.2)

		local function hand()
			return me.pos + UP * h * 0.65 + (me.facing or Vector3.new(0, 0, -1)) * 1
		end
		local hook = S.part({ size = Vector3.new(0.7, 0.7, 1.3), shape = "Wedge", color = IRON, mat = "Metal", life = 2.2 })
		local rope = S.part({ size = Vector3.new(0.18, 0.18, 1), color = ROPE, mat = "Fabric", life = 2.2 })
		hook.CFrame = CFrame.new(hand())
		local hookAt = function()
			return hook.Position
		end
		-- la corda segue sempre la mano e l'uncino
		S.anim(1.9, function()
			if rope.Parent and hook.Parent and me.alive then
				local a0, b0 = hand(), hookAt()
				local len = math.max(0.3, (b0 - a0).Magnitude)
				rope.Size = Vector3.new(0.18, 0.18, len)
				rope.CFrame = CFrame.lookAt((a0 + b0) / 2, b0)
			end
		end, function()
			S.remove(rope)
			S.remove(hook)
		end)

		-- 1) uncino (avviso 0,6 s)
		local P = S.ground(G.pos(t))
		S.warn(P, 3, 0.6, c)
		S.seq({
			{ 0.15, function()
				if hook.Parent then
					S.fly(hook, hand(), P + UP * 1.5, 0.6, 4, nil, 2)
				end
			end },
			{ 0.8, function()
				if not (me.alive and hook.Parent) then
					return
				end
				S.fx("thud", { pos = P, r = 2 })
				local tp = G.pos(t)
				if t.alive and Vector3.new(tp.X - P.X, 0, tp.Z - P.Z).Magnitude < 4 then
					S.hitOne(me, t, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					S.say(model, "VIENI QUI, MOZZO!", c, 1)
					S.fx("grab", { model = model, target = t.model })
					-- tira a se'
					S.anim(0.5, function(a, dt)
						if not (t.alive and me.alive) then
							return
						end
						local d = me.pos - G.pos(t)
						local flat = Vector3.new(d.X, 0, d.Z)
						if flat.Magnitude > 4 then
							G.pull(t, flat.Unit * math.min(flat.Magnitude - 3.5, 30 * dt))
						end
						if hook.Parent then
							hook.CFrame = CFrame.new(G.pos(t) + UP)
						end
					end)
				else
					S.say(model, "ACCIDENTI!", c, 0.8)
					S.fly(hook, hook.Position, hand(), 0.4, 1)
				end
			end },
		})

		-- 2) barile che rotola sulla fila
		S.seq({
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				S.say(model, "FIIIUUU!", Color3.new(1, 1, 1), 0.7)
				local e = t.alive and t or S.enemy(me, 35)
				local dir = e and G.flatDir(me.pos, G.pos(e)) or (me.facing or Vector3.new(0, 0, -1))
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local start = S.ground(me.pos - dir * 2 + side * 2.5)
				local len = 30
				local barrel = S.prop("barrel", "barrel", { item.colors[2] or ROPE, Color3.fromRGB(90, 90, 95) }, 2.6)
				local r = 1.3
				for i = 1, 4 do
					S.warn(S.ground(start + dir * (i * 7)), 3, 0.9, c)
				end
				S.fly(barrel, start + UP * 10, start + UP * r, 0.35, 0, function()
					S.fx("thud", { pos = start, r = 2.5 })
				end)
				local seen = {}
				S.seq({
					{ 0.9, function()
						if not barrel.Parent then
							return
						end
						local prev = start + UP * r
						S.anim(1.1, function(a)
							if not barrel.Parent then
								return
							end
							local p = S.ground(start + dir * len * a) + UP * r
							S.place(barrel, S.face(p, dir) * CFrame.Angles(-a * len / r, 0, math.pi / 2))
							if S.alive(rec) and me.alive then
								local hit = S.sweep(me, prev, p, 2.4, 8 * k, { knock = 60, fx = item.fx, bag = rec }, seen)
								for i = 1, #hit do
									S.show("label", G.pos(hit[i]) + UP * 3, { tx = "BONK!", c = c })
								end
							end
							prev = p
						end, function()
							if barrel.Parent then
								local p = S.cf(barrel).Position
								S.fx("poof", { pos = p, r = 3, c = ROPE })
								S.fx("coins", { pos = p })
								S.show("props", p, { c = GOLD, n = 8, mode = "cyl" })
								S.fade(barrel, 0.3)
							end
							if me.alive and model.Parent then
								S.say(model, "YO-HO!", c, 0.8)
							end
						end)
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.5,
				fn = function(me, t)
					return board(me, t, rec)
				end,
			}
		end,
	}
end
