-- BIGA (stella J, mount): la biga corre con le lame sulle ruote come sempre. Ogni tanto il cocchio
-- frena e le due LAME DEI MOZZI girano sempre piu' forte ("ZIIING!"). Poi si staccano: volano ai due lati
-- del nemico e gli girano attorno come due trottole d'oro, in un cerchio che si stringe (il cerchio a
-- terra e' l'avviso). Quando si incontrano al centro: "ZAC! ZAC!". Poi tornano ai mozzi: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)

	local function blades(me, t, rec)
		local model = me.model
		if me.lame or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local gold = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, gold)
		me.lame = true
		me.dash = nil
		S.hold(me, 2.6)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local R0 = 4.5
		local bl = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			bl[i] = { s = s, pos = O + side * (2.2 * s) + UP * 1.4,
				p = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3, 3), color = gold, mat = "Metal", life = 2.7 }),
				tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 2.7 }) }
		end
		local st = { spin = 0, rate = 6 }
		S.loop(function(dt, tt)
			if not (bl[1].p.Parent and me.alive) or tt > 2.6 then
				return false
			end
			st.spin = st.spin + dt * st.rate
			for i = 1, 2 do
				local q = bl[i]
				local cf = CFrame.new(q.pos) * CFrame.Angles(0, st.spin * q.s, 0) * CFrame.Angles(0, 0, math.pi / 2)
				q.p.CFrame = cf
				q.tip.CFrame = cf * CFrame.new(0, 1.4, 0)
			end
			return true
		end, 2.7)
		S.say(model, "ZIIING!", c, 0.6)
		S.anim(0.5, function(a)
			st.rate = 6 + a * 30
		end)
		S.warn(P, R0, 2.05, c)
		-- le lame volano ai lati del nemico
		G.after(0.5, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			for i = 1, 2 do
				local q = bl[i]
				local from, to = q.pos, P + side * (R0 * q.s) + UP * 1.4
				S.anim(0.35, function(a)
					q.pos = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
				end)
			end
		end, "biga volo")
		-- girano attorno stringendo il cerchio
		G.after(0.9, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.anim(1.15, function(a)
				local r = R0 * (1 - a * 0.92)
				local ang = a * math.pi * 3
				for i = 1, 2 do
					local q = bl[i]
					local v = side * math.cos(ang) + d * math.sin(ang)
					q.pos = P + v * (r * q.s) + UP * 1.4
				end
				if math.floor(a * 8) ~= math.floor((a - 0.03) * 8) then
					S.show("sparkle", P + UP, { c = c, n = 3 })
				end
			end)
		end, "biga giro")
		G.after(2.05, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = "ZAC! ZAC!", c = c, size = 1.3 })
			S.hit(me, P, 2.6, 6 * k, { knock = 4, fx = item.fx, bag = rec })
			S.hit(me, P, R0, 5 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
			S.shake(P, 0.6)
			for i = 1, 2 do
				local q = bl[i]
				local from = q.pos
				S.anim(0.4, function(a)
					if me.alive then
						q.pos = from:Lerp(S.ground(me.pos) + side * (2.2 * q.s) + UP * 1.4, a) + UP * (2 * 4 * a * (1 - a))
					end
				end)
			end
		end, "biga zac")
		G.after(2.5, function()
			if me.alive and model.Parent then
				S.say(model, "CLAC!", gold, 0.5)
			end
			for i = 1, 2 do
				S.fade(bl[i].p, 0.15)
				S.fade(bl[i].tip, 0.15)
			end
			me.lame = nil
		end, "biga fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2.4, next = G.now() + 0.4, fn = function(me, t)
				return blades(me, t, rec)
			end }
		end,
	}
end
