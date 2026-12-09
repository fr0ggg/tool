-- NEGROMANTE (stella H, summon): lo stregone lancia i suoi raggi oscuri come sempre, ma ogni tanto ruba
-- l'OMBRA al nemico: "LA TUA OMBRA E' MIA!". Un filo verde aggancia l'ombra nera sotto i suoi piedi, la
-- stacca da terra e la tira fino in mano allo stregone, mentre il nemico (ancora legato al filo) rallenta.
-- Poi lo stregone chiude il pugno: "CRUNCH!", l'ombra va in pezzi e il nemico sente tutto il dolore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(20, 15, 30)
	local GREEN = Color3.fromRGB(110, 255, 140)

	local function steal(me, t, rec)
		if me.shade or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GREEN)
		me.shade = true
		S.hold(me, 2.4)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local H = S.height(me.model)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-100), 0, 0), 0.25)
		S.say(me.model, "LA TUA OMBRA E' MIA!", c, 1)
		-- l'ombra: una sagoma piatta sotto il nemico
		local shadow = S.part({ size = Vector3.new(2.6, 0.1, 4), color = DARK, transp = 0.15, life = 2.6, cf = CFrame.new(S.ground(G.pos(t)) + UP * 0.06) })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.1, 1.8), color = DARK, transp = 0.15, life = 2.6 })
		local thread = S.part({ size = Vector3.new(0.18, 0.18, 1), color = c, neon = true, transp = 0.2, life = 2.6 })
		S.warn(S.ground(G.pos(t)), 2.5, 0.8, c)
		local hand = function()
			return me.pos + UP * (H * 0.7) + me.facing * 1.5
		end
		local sp = S.ground(G.pos(t)) + UP * 0.06
		local slowed = false
		S.loop(function(dt, tt)
			if not (S.alive(rec) and me.alive and t.alive and shadow.Parent) or tt > 1.6 then
				return false
			end
			local tp = G.pos(t)
			if tt < 0.6 then
				sp = S.ground(tp) + UP * 0.06
				shadow.CFrame = S.face(sp, me.pos - tp)
			else
				-- l'ombra si alza in piedi e vola verso la mano
				if not slowed then
					slowed = true
					S.status(t, "slow", 1.2, 0.5, me)
					S.show("tint", t, { c = c, dur = 1 })
					S.say(tp + UP * 4, "EHI! LA MIA OMBRA!", Color3.fromRGB(230, 230, 230), 0.8)
				end
				local a = math.min(1, (tt - 0.6) / 0.8)
				sp = sp:Lerp(hand(), a * 0.25)
				shadow.CFrame = CFrame.lookAt(sp, sp + UP) * CFrame.Angles(math.rad(90), 0, 0)
			end
			head.CFrame = shadow.CFrame * CFrame.new(0, 0, -2.6)
			local a, b = hand(), sp
			thread.Size = Vector3.new(0.18, 0.18, math.max(0.2, (b - a).Magnitude))
			thread.CFrame = CFrame.lookAt((a + b) / 2, b)
			return true
		end, 1.7)
		-- il pugno si chiude
		G.after(1.6, function()
			S.fade(thread, 0.3)
			if not (S.alive(rec) and me.alive) then
				S.remove(shadow)
				S.remove(head)
				return
			end
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-60), 0, 0), 0.1)
			S.fx("poof", { c = DARK, pos = hand(), r = 3 })
			S.show("props", hand(), { mode = "wedge", c = DARK, c2 = c, n = 12, r = 3, size = 0.5 })
			S.remove(shadow)
			S.remove(head)
			if t.alive and (G.pos(t) - me.pos).Magnitude < 45 then
				local tp = G.pos(t)
				S.show("label", tp + UP * 4, { tx = "CRUNCH!", c = c, size = 1.1 })
				S.fx("pulse", { c = c, pos = tp, r = 3 })
				S.hitOne(me, t, 13 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
				-- la vita rubata torna allo stregone in sfere verdi
				for i = 1, 3 do
					local orb = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = 1 })
					S.fly(orb, tp + UP * 2, me.pos + UP * (H * 0.6), 0.5 + i * 0.1, 3, function()
						S.remove(orb)
					end)
				end
			end
			G.after(0.3, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				end
			end, "negromante")
		end, "negromante")
		G.after(2.4, function()
			me.shade = nil
		end, "negromante")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 34,
				pause = 1.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return steal(me, t, rec)
				end,
			}
		end,
	}
end
