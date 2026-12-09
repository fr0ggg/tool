-- MANTICORA (stella H, summon): la manticora spara i suoi aculei come sempre, ma ogni tanto ruggisce
-- "GRAAAH!", alza la coda da scorpione e scaglia un ARPIONE: un grosso pungiglione legato a un filo viola
-- che si pianta per terra accanto al nemico (cerchio viola d'avviso). Poi tira il filo e si fa trascinare
-- fin li' in un balzo: atterra di peso "ZAMPATA!", schiaccia e avvelena chi c'e' attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VENOM = Color3.fromRGB(170, 60, 220)

	local function harpoon(me, t, rec)
		if me.harp or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or VENOM)
		me.harp = true
		S.hold(me, 2.4)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		me.facing = d
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		S.say(me.model, "GRAAAH!", c, 0.8)
		S.show("ring", me, { c = Color3.fromRGB(230, 140, 50), r = 4 })
		S.pose(me.model, "Tail", CFrame.Angles(math.rad(-70), 0, 0), 0.3)
		S.warn(P, R, 1.6, c)
		local H = S.height(me.model)
		local from = A + UP * (H * 0.9) - d * 1.5
		local sting = S.part({ shape = "Wedge", size = Vector3.new(0.8, 0.8, 2.2), color = c, neon = true, life = 2.4, cf = S.face(from, d) })
		local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = c, neon = true, transp = 0.2, life = 2.4 })
		local tip = from
		-- il pungiglione vola, il filo lo segue
		S.anim(0.45, function(a)
			if sting.Parent then
				tip = from:Lerp(P + UP * 0.6, a) + UP * math.sin(a * math.pi) * 5
				sting.CFrame = CFrame.lookAt(tip, tip + (P - from).Unit)
			end
		end, function()
			S.fx("spikes", { c = c, pos = P, r = 2 })
			S.say(P + UP * 3, "TUNK!", c, 0.5)
		end)
		S.loop(function()
			if not (rope.Parent and me.model and me.model.Parent) then
				return false
			end
			local a = me.pos + UP * (H * 0.8)
			rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, (tip - a).Magnitude))
			rope.CFrame = CFrame.lookAt((a + tip) / 2, tip)
			return true
		end, 2.3)
		-- il balzo lungo il filo
		G.after(0.9, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.say(me.model, "TIRA!", c, 0.4)
			local start = me.pos
			local goal = S.ground(P - d * 2)
			S.anim(0.55, function(a)
				if me.alive then
					me.pos = start:Lerp(goal, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 7
				end
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				me.pos = goal
				S.pose(me.model, "Tail", CFrame.new(), 0.3)
				S.fx("quake", { pos = P, r = R })
				S.fx("cloud", { c = c, pos = P, r = R, time = 1.2 })
				S.show("label", P + UP * 5, { tx = "ZAMPATA!", c = c, size = 1.1 })
				local nn = S.hit(me, P, R, 11 * k, { knock = 30, up = 12, slow = 1.5, fx = item.fx, bag = rec })
				G.report("DBGMANT", tostring(nn) .. " k=" .. tostring(k) .. " sd=" .. tostring(rec.sceneDmg) .. " dist=" .. tostring((G.pos(t) - P).Magnitude) .. " hp=" .. tostring(t.hp))
				S.fade(sting, 0.3)
				S.fade(rope, 0.3)
			end)
		end, "manticora")
		G.after(2.4, function()
			me.harp = nil
		end, "manticora")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 36,
				pause = 1.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return harpoon(me, t, rec)
				end,
			}
		end,
	}
end
