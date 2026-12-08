-- VAMPIRO (stella B): apre il mantello come due ali e si scompone in uno sciame di pipistrelli
-- che svolazza sul nemico piu' forte (cerchio rosso). Lo sciame lo morsica, poi si ricompone alle
-- sue spalle ("SORPRESA!"): un filo rosso li unisce (avviso) e il vampiro gli ruba l'energia,
-- che vola verso di te in sfere rosse e ti cura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 20, 45)
	local BAT = Color3.fromRGB(35, 22, 40)

	-- trasparenza extra (0 = normale, 1 = sparito) su tutto il modello
	local function alpha(model, a)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				local b = d:GetAttribute("VampA0")
				if b == nil then
					b = d.Transparency
					d:SetAttribute("VampA0", b)
				end
				d.Transparency = b + (1 - b) * a
			end
		end
	end

	-- il nemico con piu' vita fra quelli vicini
	local function strongest(me, fallback)
		local best, bestHp = fallback, -1
		local list = G.targets(me.team, me.pos, 35)
		for i = 1, #list do
			local o = list[i].u
			local hp = G.getHp(o)
			if hp and hp > bestHp then
				best, bestHp = o, hp
			end
		end
		return best
	end

	local function swarm(me, t0, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec)) then
			return false
		end
		if me.vampUntil and G.now() < me.vampUntil then
			return false
		end
		local t = strongest(me, t0)
		if not (t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local owner = S.owner(rec)
		me.vampUntil = G.now() + 3.6
		S.hold(me, 3.6)
		local h = math.clamp(me.height or 5, 3, 12)
		local start = me.pos + UP * h * 0.6

		-- 1) il mantello si apre come due ali
		S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(-75)), 0.25)
		S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(75)), 0.25)
		S.say(model, "NOTTE, VIENI!", c, 0.9)

		local bats = {}
		S.seq({
			-- 2) si scompone in pipistrelli
			{ 0.35, function()
				if not (me.alive and model.Parent and t.alive) then
					return
				end
				alpha(model, 1)
				me.untargetable = true
				S.fx("poof", { pos = start, r = 3, c = BAT })
				local tp = G.pos(t)
				S.warn(S.ground(tp), 4, 0.9, c)
				for i = 1, 6 do
					local body = S.part({ size = Vector3.new(0.7, 0.6, 0.7), shape = "Ball", color = BAT, pos = start, life = 3 })
					local wing = S.part({ size = Vector3.new(2.2, 0.1, 0.6), color = BAT, pos = start, life = 3 })
					bats[i] = { body = body, wing = wing, ph = i * 1.1, off = Vector3.new(math.random() - 0.5, math.random() * 0.6, math.random() - 0.5) * 3 }
				end
				-- volo a spirale verso il bersaglio
				S.anim(0.9, function(a)
					local goal = G.pos(t)
					for i = 1, #bats do
						local b = bats[i]
						if b.body.Parent then
							local sw = math.sin(a * math.pi * 3 + b.ph) * 2.5
							local mid = start:Lerp(goal + UP * 2, S.ease.inOut(a))
							local p = mid + b.off * (1 - a * 0.5) + Vector3.new(sw, math.abs(sw) * 0.5, -sw) * (1 - a)
							local flap = math.sin((a * 30) + b.ph) * 0.9
							b.body.CFrame = CFrame.new(p)
							b.wing.CFrame = CFrame.lookAt(p, goal) * CFrame.Angles(0, 0, flap * 0.6)
							b.wing.Size = Vector3.new(1.4 + math.abs(flap), 0.1, 0.6)
						end
					end
				end)
			end },
			-- 3) lo sciame lo morsica e si ricompone alle sue spalle
			{ 1.25, function()
				if not me.alive then
					return
				end
				local tp = G.pos(t)
				if t.alive then
					S.hit(me, tp, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					S.say(tp + UP * 3, "SQUIIT!", c, 0.7)
				end
				local dir = G.flatDir(start, tp)
				me.pos = S.ground(tp + dir * 3.5)
				me.facing = -dir
				me.untargetable = nil
				for i = 1, #bats do
					local b = bats[i]
					if b.body.Parent then
						S.fly(b.body, b.body.Position, me.pos + UP * h * 0.6, 0.2, 1, function()
							S.remove(b.body)
						end)
						S.remove(b.wing)
					end
				end
				S.seq({
					{ 0.2, function()
						if model.Parent then
							alpha(model, 0)
							S.fx("poof", { pos = me.pos + UP * h * 0.5, r = 3, c = BAT })
							S.say(model, "SORPRESA!", c, 1)
						end
					end },
				})
			end },
			-- 4) filo rosso (avviso) e furto d'energia in tre sorsi
			{ 1.5, function()
				if not (me.alive and model.Parent and t.alive) then
					return
				end
				local beam = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, neon = true, transp = 0.6, life = 2 })
				S.warn(S.ground(G.pos(t)), 3, 0.6, c)
				S.anim(1.6, function(a)
					if not (beam.Parent and me.alive and t.alive) then
						return
					end
					local a0 = me.pos + UP * h * 0.6
					local b0 = G.pos(t)
					local len = (b0 - a0).Magnitude
					beam.Size = Vector3.new(0.15 + a * 0.35, 0.15 + a * 0.35, math.max(0.2, len))
					beam.CFrame = CFrame.lookAt((a0 + b0) / 2, b0)
					beam.Transparency = (a < 0.37) and 0.7 or (0.15 + 0.25 * math.sin(a * 40))
				end, function()
					S.remove(beam)
				end)
				for i = 0, 2 do
					S.seq({
						{ 0.6 + i * 0.35, function()
							if not (me.alive and t.alive) or (G.pos(t) - me.pos).Magnitude > 10 then
								return
							end
							S.hitOne(me, t, 4 * k, { knock = 0, bag = rec })
							S.fx("bite", { model = model, pos = G.pos(t) })
							if owner and owner.alive and (rec.vampHeal or 0) < 30 then
								rec.vampHeal = (rec.vampHeal or 0) + 4
								local orb = S.part({ size = Vector3.new(0.9, 0.9, 0.9), shape = "Ball", color = RED, neon = true, pos = G.pos(t), life = 2 })
								S.fly(orb, G.pos(t) + UP, G.pos(owner) + UP, 0.5, 4, function()
									S.remove(orb)
									if owner.alive then
										G.heal(owner, 4, me)
										S.fx("heal", { amt = 4, pos = G.pos(owner) })
									end
								end)
							end
						end },
					})
				end
			end },
			-- 5) chiude il mantello
			{ 3.3, function()
				if model.Parent then
					alpha(model, 0)
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
					if me.alive then
						S.say(model, "DELIZIOSO!", c, 0.9)
					end
				end
				me.untargetable = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.4,
				fn = function(me, t)
					return swarm(me, t, rec)
				end,
			}
		end,
		onEnd = function(rec)
			for _, me in ipairs(rec.units) do
				me.untargetable = nil
			end
		end,
	}
end
