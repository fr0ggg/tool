-- POZIONE (stella C, potere): oltre alla rigenerazione normale, la boccetta ti compare sopra la testa
-- e si inclina ("GLU GLU..."). Quattro bolle colorate ti girano attorno sempre piu' piano, come una
-- ruota della fortuna: quella che resta decide l'effetto a caso.
--   rossa  GIGANTE!     diventi enorme e fai due pestoni (cerchi d'avviso prima)
--   verde  MINUSCOLO!   diventi piccolo e veloce e lanci tre mini-boccette sui nemici
--   gialla VELOCISSIMO! corri come un fulmine; alla fine una scia gialla fino al nemico e "ZOOM!"
--   viola  INVISIBILE!  sparisci in una nuvola viola e ricompari alle spalle del nemico: "BU!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LUCK = {
		{ tx = "GIGANTE!", c = Color3.fromRGB(255, 70, 60) },
		{ tx = "MINUSCOLO!", c = Color3.fromRGB(80, 230, 110) },
		{ tx = "VELOCISSIMO!", c = Color3.fromRGB(255, 220, 50) },
		{ tx = "INVISIBILE!", c = Color3.fromRGB(170, 90, 255) },
	}

	local function scaleMe(u, f, time)
		if not (u.player and u.model) then
			return
		end
		local char = u.model
		local base = char:GetAttribute("BaseScale") or 1
		pcall(function()
			char:ScaleTo(base * f)
		end)
		G.after(time, function()
			if char.Parent then
				pcall(function()
					char:ScaleTo(base)
				end)
			end
		end)
	end

	-- colpo con avviso: cerchio subito, danno dopo "t" secondi nello stesso punto
	local function warned(u, bag, p, r, t, dmg, c, item, label)
		S.warn(p, r, t, c)
		G.after(t, function()
			if u.alive then
				S.fx("pop", { pos = p, r = r, c = c })
				if label then
					S.show("label", p + UP * 3, { tx = label, c = c })
				end
				S.hit(u, p + UP, r, dmg, { fx = item.fx, knock = 40, bag = bag })
			end
		end)
	end

	local function effect(u, item, bag, n, k)
		local L = LUCK[n]
		local c = L.c
		S.show("label", u, { tx = L.tx, c = c })
		S.show("sparkle", u, { c = c, n = 16 })
		if n == 1 then
			scaleMe(u, 1.9, 4)
			G.buff(u, "power", 1.3, 4)
			for i = 1, 2 do
				G.after(0.4 + (i - 1) * 1.3, function()
					if u.alive then
						S.say(u.model, "BUM...", c, 0.7)
						warned(u, bag, S.ground(G.pos(u)), 9, 0.8, (11 - i * 2) * k, c, item, "BUM!")
						G.after(0.8, function()
							S.fx("quake", { pos = G.pos(u), r = 10 })
						end)
					end
				end)
			end
		elseif n == 2 then
			scaleMe(u, 0.5, 4)
			G.buff(u, "speed", 1.5, 4)
			for i = 1, 3 do
				G.after(0.4 + (i - 1) * 0.5, function()
					local foes = G.targets(u.team, G.pos(u), 40)
					local f = foes[((i - 1) % math.max(1, #foes)) + 1]
					if not (u.alive and f) then
						return
					end
					local p = S.ground(G.pos(f.u))
					S.warn(p, 3.5, 0.7, c)
					local b = S.model(item, { height = 1 })
					S.fly(b, G.pos(u) + UP * 2, p + UP * 0.5, 0.7, 6, function()
						S.remove(b)
						S.fx("pop", { pos = p, r = 3.5, c = c })
						if u.alive then
							S.hit(u, p + UP, 3.5, 5 * k, { fx = item.fx, knock = 20, slow = 1.5, bag = bag })
						end
					end, 2)
				end)
			end
		elseif n == 3 then
			G.buff(u, "speed", 1.9, 3.5)
			local trail = 0
			S.loop(function(dt, t)
				if not u.alive then
					return false
				end
				if t > trail then
					trail = t + 0.2
					local s = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), cf = CFrame.new(G.pos(u)), color = c, neon = true, life = 0.6 })
					S.fade(s, 0.55)
				end
				return t < 2.8
			end, 3)
			-- finale: scia luminosa (avviso) fino al nemico e scatto lungo la scia
			G.after(2.6, function()
				if not (u.alive and u.root) then
					return
				end
				local from = S.ground(G.pos(u))
				local f = S.enemy(u, 35)
				local p = f and S.ground(G.pos(f)) or S.front(u, 20)
				S.say(u.model, "PRONTI... ZOOM!", c, 0.8)
				S.show("beamto", p, { from = from, c = c, size = 0.3, dur = 0.7 })
				S.warn(p, 4, 0.7, c)
				G.after(0.7, function()
					if not (u.alive and u.root) then
						return
					end
					local d = Vector3.new(p.X - G.pos(u).X, 0, p.Z - G.pos(u).Z)
					G.motion(u, "dash", d / 0.25, 0.25)
					S.fx("dash", { model = u.model, c = c })
					S.show("label", p + UP * 3, { tx = "ZOOM!", c = c })
					S.line(u, from + UP, p + UP, 3, 9 * k, { fx = item.fx, knock = 45, bag = bag })
				end)
			end)
		else
			G.buff(u, "invis", 1, 2.9)
			S.show("smoke", G.pos(u), { c = c, n = 10, r = 3 })
			S.say(G.pos(u) + UP * 2, "DOVE SONO?", c, 1.2)
			-- ricompari alle spalle del nemico: il cerchio viola dice dove
			G.after(2.2, function()
				if not (u.alive and u.root) then
					return
				end
				local f = S.enemy(u, 35)
				local p = S.ground(G.pos(u))
				if f then
					p = S.ground(G.pos(f) + G.flatDir(G.pos(u), G.pos(f)) * 4)
					S.show("label", f, { tx = "?", c = c })
				end
				S.warn(p, 6, 0.7, c)
				G.after(0.7, function()
					if not (u.alive and u.root) then
						return
					end
					if f and f.alive then
						S.fx("blink", { from = u.root.Position, to = p + UP * 3, c = c })
						u.root.CFrame = CFrame.lookAt(p + UP * 3, Vector3.new(G.pos(f).X, p.Y + 3, G.pos(f).Z))
					end
					S.show("confetti", p, { c = c, n = 14 })
					S.say(u.model, "BU!", c, 1)
					S.hit(u, p + UP, 6, 9 * k, { fx = item.fx, knock = 35, stun = 0.8, bag = bag })
				end)
			end)
		end
	end

	local function drink(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local n = math.random(1, 4)
		-- la boccetta si inclina sopra la testa
		local bottle = S.model(item, { height = 1.8 })
		S.say(u.model, "GLU GLU...", item.colors[1], 0.8)
		S.anim(0.7, function(a)
			if bottle.Parent and u.alive and u.root then
				S.place(bottle, CFrame.new(u.root.Position + UP * 4) * CFrame.Angles(0, 0, math.rad(150 * a)))
			end
		end, function()
			S.remove(bottle)
		end)
		-- la ruota delle bolle
		local balls = {}
		for i = 1, 4 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LUCK[i].c, neon = true, life = 2 })
		end
		local turn = math.random() * 6
		S.anim(1.2, function(a)
			if not (u.alive and u.root) then
				return
			end
			turn = turn + (1 - a) * 0.5
			for i = 1, 4 do
				local ang = turn + i * math.pi / 2
				balls[i].CFrame = CFrame.new(u.root.Position + Vector3.new(math.cos(ang) * 3, 1, math.sin(ang) * 3))
			end
		end, function()
			for i = 1, 4 do
				if i ~= n then
					S.remove(balls[i])
				end
			end
			S.anim(0.3, function(a)
				if balls[n].Parent and u.root then
					balls[n].CFrame = CFrame.new(u.root.Position + UP * (1 + a * 3))
					balls[n].Size = Vector3.new(1, 1, 1) * (1 + a)
				end
			end, function()
				if balls[n].Parent then
					S.fx("pop", { pos = balls[n].Position, r = 3, c = LUCK[n].c })
				end
				S.remove(balls[n])
				if u.alive then
					effect(u, item, bag, n, k)
				end
			end)
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			drink(ps, item)
		end,
	}
end
