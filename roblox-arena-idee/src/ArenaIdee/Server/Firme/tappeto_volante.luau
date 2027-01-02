-- TAPPETO VOLANTE (stella C): il tappeto plana sopra il nemico (cerchio d'avviso sotto di lui), poi gli si
-- AVVOLGE attorno come un involtino: un rotolo ricamato con le frange dorate ("INVOLTINO!"). Il rotolo
-- parte rotolando per terra trascinandosi il nemico e travolgendo chi trova; in fondo si srotola di
-- colpo e il nemico schizza via girando su se stesso: "SROTOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 200, 80)

	local function roll(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local cloth = cols[1] or Color3.fromRGB(130, 20, 40)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 3.6)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		S.say(model, "ZIP ZIP!", c, 0.6)
		S.warn(tp, 3, 0.7, c)
		local from = me.pos
		S.anim(0.7, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(tp, a))
				me.hover = 2 + 3 * math.sin(a * math.pi)
				me.facing = dir
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local caught = {}
			for _, e in ipairs(G.targets(me.team, tp + UP * 1.5, 3)) do
				caught[#caught + 1] = e.u
				S.hitOne(me, e.u, 5 * k, { knock = 0, fx = item.fx, bag = rec })
				S.status(e.u, "stun", 1.8, 1, me)
				S.show("label", e.u, { tx = "INVOLTINO!", c = c })
			end
			if #caught == 0 then
				S.say(model, "MANCATO!", c, 0.6)
				return
			end
			-- il rotolo
			local tube = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 3, 3), color = cloth, mat = "Fabric", life = 2.2 })
			local endA = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.3, 3.3), color = GOLD, life = 2.2 })
			local endB = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.3, 3.3), color = GOLD, life = 2.2 })
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local start = tp
			local seen = {}
			for i = 1, #caught do
				seen[caught[i]] = true
			end
			for i = 1, 3 do
				S.warn(S.ground(start + dir * (i * 4)), 2.5, 0.6, c)
			end
			local prev = start
			S.anim(1.1, function(a)
				local p = S.ground(start + dir * 12 * S.ease.inOut(a)) + UP * 1.5
				local cf = CFrame.lookAt(p, p + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(-a * 14, 0, 0)
				tube.CFrame = cf
				endA.CFrame = cf * CFrame.new(2.3, 0, 0)
				endB.CFrame = cf * CFrame.new(-2.3, 0, 0)
				if me.alive then
					me.pos = S.ground(p)
					me.hover = 4
				end
				for i = 1, #caught do
					local o = caught[i]
					if o.alive then
						local op = G.pos(o)
						G.pull(o, Vector3.new(p.X - op.X, 0, p.Z - op.Z) * 0.6)
					end
				end
				if a > 0.45 then
					S.sweep(me, prev, p, 2, 4 * k, { knock = 35, fx = item.fx, bag = rec }, seen)
				end
				prev = p
			end, function()
				S.remove(tube)
				S.remove(endA)
				S.remove(endB)
				if me.alive then
					me.hover = 3
				end
				if not S.alive(rec) then
					return
				end
				S.show("confetti", prev, { c = cloth, c2 = GOLD, n = 18 })
				for i = 1, #caught do
					local o = caught[i]
					if o.alive then
						G.knock(o, dir * 65 + UP * 35)
						S.hitOne(me, o, 9 * k, { knock = 0, fx = item.fx, bag = rec })
						S.show("label", o, { tx = "SROTOLATO!", c = c })
					end
				end
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3.4,
				fn = function(me, t)
					return roll(me, t, rec)
				end,
			}
		end,
	}
end
