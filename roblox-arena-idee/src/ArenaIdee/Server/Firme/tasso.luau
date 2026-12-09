-- TASSO (stella H, summon): il tasso morde e non ha paura di niente come sempre, ma ogni tanto va in
-- LETARGO: si appallottola sotto un mucchio di foglie secche e russa "ZZZ...". Se qualcuno lo colpisce
-- (o dopo un attimo) si sveglia di pessimo umore: "CHI MI HA SVEGLIATO?!", le foglie volano via, sotto il
-- nemico si accende il cerchio e gli piomba addosso con una raffica di graffi. Se l'hanno svegliato a botte e' piu' arrabbiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAVES = { Color3.fromRGB(200, 110, 40), Color3.fromRGB(170, 70, 30), Color3.fromRGB(220, 170, 50) }
	local GREY = Color3.fromRGB(220, 220, 220)

	local function nap(me, t, rec)
		local model = me.model
		if me.napping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 50))
		me.napping = true
		S.hold(me, 3.4)
		local O = S.ground(me.pos)
		-- il mucchio di foglie
		local pile = {}
		for i = 1, 6 do
			local ang = i * math.pi / 3
			local p = O + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.3 + UP * 0.9
			pile[i] = S.part({ shape = "Wedge", size = Vector3.new(1.6, 1.4, 1.8), color = LEAVES[(i % 3) + 1], mat = "Fabric", life = 3,
				cf = CFrame.lookAt(p, O + UP * 2.2) })
		end
		S.say(model, "ZZZ...", GREY, 1)
		S.show("glyphs", O + UP * 3, { tx = "Z", c = GREY, n = 4 })
		S.pose(model, "Tail", CFrame.Angles(math.rad(40), 0, 0), 0.3)
		local woke, angry = false, false
		local stop
		local function wake()
			if woke then
				return
			end
			woke = true
			if stop then
				stop()
			end
			if not (me.alive and model.Parent and S.alive(rec)) then
				me.napping = nil
				return
			end
			S.say(model, angry and "CHI MI HA SVEGLIATO?!" or "BASTA DORMIRE!", c, 1)
			S.pose(model, "Tail", CFrame.Angles(math.rad(-60), 0, 0), 0.15)
			for i = 1, #pile do
				local lf = pile[i]
				if lf.Parent then
					local out = Vector3.new(lf.Position.X - O.X, 0, lf.Position.Z - O.Z)
					S.fly(lf, lf.Position, lf.Position + out * 4 + UP * 2, 0.5, 3, nil, 1)
					S.fade(lf, 0.6)
				end
			end
			local target = (t.alive and t) or S.enemy(me, 30)
			if not target then
				me.napping = nil
				return
			end
			local P = S.ground(G.pos(target))
			local dir = G.flatDir(O, P)
			me.facing = dir
			S.warn(P, 3.5, 0.65, c)
			local per = angry and 4 or 3
			G.after(0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				local to = P - dir * 1.5
				S.anim(0.2, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
					end
				end)
				local SCRATCH = { "GRR!", "GRAAH!", "RRRAH!" }
				for i = 1, 3 do
					G.after(0.2 + (i - 1) * 0.15, function()
						if me.alive and S.alive(rec) then
							S.show("label", P + UP * (4 + i * 0.6), { tx = SCRATCH[i], c = c, size = 0.7 })
							S.show("props", P + UP * 2, { mode = "wedge", c = GREY, n = 4, size = 0.3 })
							S.hit(me, P, 3.5, per * k, { knock = 4, fx = item.fx, bag = rec })
						end
					end, "tasso graffio")
				end
				G.after(0.75, function()
					if me.alive and S.alive(rec) then
						S.show("label", P + UP * 6, { tx = "E STAI ZITTO!", c = c, size = 1 })
						S.hit(me, P, 3.5, 5 * k, { knock = 40, up = 15, fx = item.fx, bag = rec })
					end
					S.pose(model, "Tail", CFrame.new(), 0.2)
					S.release(me)
					me.napping = nil
				end, "tasso calcio")
			end, "tasso risveglio")
		end
		stop = S.onHurt(me, function()
			angry = true
			G.after(0, wake, "tasso svegliato")
		end, 1.3)
		G.after(1.3, wake, "tasso sveglia")
		G.after(3.5, function()
			me.napping = nil
		end, "tasso fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return nap(me, t, rec)
				end,
			}
		end,
	}
end
