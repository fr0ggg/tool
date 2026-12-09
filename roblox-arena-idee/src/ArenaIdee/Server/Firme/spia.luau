-- SPIA (stella D, potere): sparisci come sempre, ma ti resta addosso un cespuglio finto che ti segue
-- ondeggiando. Quando arrivi vicino a un nemico (o alla fine, al piu' vicino) gli si attacca sulla
-- schiena un adesivo rosso che fa "TIC TAC" col conto alla rovescia; la spia fischietta e se ne va,
-- e allo zero l'adesivo fa BOOM (colpisce anche chi gli sta accanto).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local LEAF2 = Color3.fromRGB(40, 110, 45)
	local RED = Color3.fromRGB(255, 60, 50)

	local function backOf(t)
		local look = (t.root and t.root.CFrame.LookVector) or t.facing or Vector3.new(0, 0, -1)
		look = Vector3.new(look.X, 0, look.Z)
		if look.Magnitude < 0.01 then
			look = Vector3.new(0, 0, -1)
		end
		return G.pos(t) + UP * 0.6 - look.Unit * 1.2, look.Unit
	end

	local function sticker(u, item, t, bag)
		local k = S.mul(item)
		local tag = S.part({ size = Vector3.new(1.1, 1.1, 0.2), color = RED, neon = true, life = 4 })
		S.say(tag, "TIC TAC", RED, 1.2)
		S.show("count", t, { n = 3, tx = "BOOM!", c = RED })
		S.say(u.model, "FIU FIU...", Color3.new(1, 1, 1), 1)
		local beep, on = 0, true
		S.anim(3, function(a, dt)
			if not (tag.Parent and t.alive) then
				return
			end
			local p, look = backOf(t)
			tag.CFrame = CFrame.lookAt(p, p - look)
			beep = beep + (dt or 0.03)
			if beep > 0.5 - a * 0.35 then
				beep = 0
				on = not on
				tag.Color = on and RED or Color3.new(1, 1, 1)
			end
		end, function()
			if not tag.Parent then
				return
			end
			local p = tag.Position
			S.remove(tag)
			if u.alive then
				S.boom(u, S.ground(p), 6, 14 * k, { knock = 60, fx = item.fx, bag = bag })
				S.shake(p, 2)
			end
		end)
		-- cerchio d'avviso sotto il nemico nell'ultimo secondo
		S.seq({ { 2.2, function()
			if t.alive then
				S.warn(S.ground(G.pos(t)), 6, 0.8, RED)
			end
		end } })
	end

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local time = math.clamp((item.p and item.p.time) or 6, 3, 7)
		local bush = S.prop("bush", "bush", { LEAF, LEAF2 }, 3.2)
		S.say(u.model, "SHHH...", LEAF, 0.8)
		S.fx("poof", { pos = G.pos(u), r = 2, c = LEAF })
		local done = false
		S.loop(function(dt, t)
			if not (u.alive and u.root and bush.Parent) or t > time then
				if bush.Parent then
					S.fx("poof", { pos = S.cf(bush).Position, r = 2, c = LEAF })
					S.fade(bush, 0.4)
				end
				return false
			end
			local look = S.dir(u)
			local wob = math.sin(t * 9) * 0.12
			S.place(bush, S.face(S.ground(G.pos(u)) + look * 1.2, look) * CFrame.Angles(0, 0, wob))
			if not done and t > 0.3 then
				local e = S.enemy(u, (t > time - 1) and 40 or 16)
				if e then
					done = true
					sticker(u, item, e, bag)
				end
			end
			return true
		end, time + 1)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
