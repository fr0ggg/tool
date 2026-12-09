-- FARFALLA (stella D): lo sciame normale resta. Ogni tanto una farfalla si ferma sopra il nemico e
-- sbatte le ali "FRRR FRRR": cade una polverina colorata dentro un cerchio rosa (l'avviso). Chi resta
-- nel cerchio starnutisce tre volte di fila ("ETCIU'!") e ogni starnuto lo spinge indietro. Finale: le
-- altre farfalle arrivano e girano attorno a lui in un vortice arcobaleno che lo abbaglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 210)
	local RAINBOW = {
		Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 240, 80),
		Color3.fromRGB(90, 220, 110), Color3.fromRGB(80, 170, 255), Color3.fromRGB(170, 100, 255),
	}

	local function dust(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		S.hold(me, 3.4)
		me.hover = 6
		S.say(me.model, "FRRR FRRR", c, 1)
		-- ali che sbattono veloci
		local last = -1
		S.anim(1.6, function(a)
			local idx = math.floor(a * 12)
			if idx ~= last and me.model then
				last = idx
				local flip = (idx % 2 == 0) and 1 or -1
				S.pose(me.model, "WingL", CFrame.Angles(0, 0, 0.9 * flip), 0.07)
				S.pose(me.model, "WingR", CFrame.Angles(0, 0, -0.9 * flip), 0.07)
			end
		end)
		local P = S.ground(G.pos(t))
		S.warn(P, 5, 0.8, PINK)
		S.show("sparkle", P + UP * 2, { c = c, n = 14 })
		-- la polverina cade in granelli colorati
		for i = 1, 8 do
			local g = S.part({ size = Vector3.new(0.35, 0.35, 0.35), shape = "Ball", color = RAINBOW[(i - 1) % 6 + 1], neon = true, life = 1.2 })
			local to = P + Vector3.new(math.cos(i * 0.8), 0, math.sin(i * 0.8)) * (1 + (i % 3) * 1.3) + UP * 0.3
			S.fly(g, me.pos + UP * 6, to, 0.75, 1)
		end
		local stung = {}
		S.seq({
			{ 0.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local list = S.targets(me.team, P, 5)
				for i = 1, #list do
					stung[#stung + 1] = list[i].u
				end
			end },
		})
		-- tre starnuti: ognuno spinge indietro
		for n = 1, 3 do
			G.after(0.8 + (n - 1) * 0.45, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				for i = 1, #stung do
					local v = stung[i]
					if v.alive then
						S.say(v.model, n == 3 and "ETCIU'!!!" or "ETCIU'!", Color3.new(1, 1, 1), 0.5)
						S.show("smoke", v, { c = PINK, n = 3 })
						S.hitOne(me, v, 3 * k, { knock = 35, bag = rec })
					end
				end
			end, "starnuti")
		end
		-- finale: vortice arcobaleno attorno al bersaglio
		G.after(2.2, function()
			if not (S.alive(rec) and me.alive and t.alive) then
				return
			end
			local Q = S.ground(G.pos(t))
			S.warn(Q, 5, 0.6, RAINBOW[5])
			S.show("rainbow", Q, { c = PINK, dur = 1.5 })
			local orbs = {}
			for i = 1, 6 do
				orbs[i] = S.part({ size = Vector3.new(0.9, 0.2, 0.9), color = RAINBOW[i], neon = true, life = 1 })
			end
			S.anim(0.6, function(a)
				for i = 1, 6 do
					local ang = a * 12 + i * math.pi / 3
					orbs[i].CFrame = CFrame.new(Q + UP * (1 + a * 2) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (5 - a * 3)) * CFrame.Angles(0, ang, 0.5)
				end
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.flash(Q + UP * 2, PINK, 6)
				local n, list = S.hit(me, Q, 5, 6 * k, { knock = 10, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "blind", 1.5, 1, me)
				end
				if n > 0 then
					S.show("label", Q + UP * 4, { tx = "CHE LUCE!", c = RAINBOW[3] })
				end
			end)
		end, "arcobaleno")
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) or (rec.dustUntil and G.now() < rec.dustUntil) then
						return false
					end
					rec.dustUntil = G.now() + 7
					dust(me, t, rec)
					return true
				end,
			}
		end,
	}
end
