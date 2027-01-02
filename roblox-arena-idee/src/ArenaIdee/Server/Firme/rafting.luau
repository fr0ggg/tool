-- RAFTING (stella K, mount): il gommone da rafting carica giu' per le rapide come sempre. Ogni tanto sotto
-- il nemico si apre un MULINELLO d'acqua che gira con la schiuma bianca (l'avviso). I tre amici col casco
-- gridano "MULINELLOOO!" e il gommone ci finisce dentro: gira tutto attorno al nemico, e a ogni giro le
-- pagaie lo schizzano, "SPLASH!". Poi "FUORI!": il mulinello sputa uno zampillo che lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 150, 230)
	local FOAM = Color3.fromRGB(240, 250, 255)
	local OAR = Color3.fromRGB(40, 40, 45)
	local CHEER = { "MULINELLOOO!", "PAGAIATE!", "TENETEVI!" }

	local function whirl(me, t, rec)
		local model = me.model
		if me.giro or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local helmet = item.colors[2] or Color3.fromRGB(220, 40, 40)
		local c = G.fxColor(item.fx, WATER)
		me.giro = true
		me.dash = nil
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local R = 5.5
		local life = 3.2
		-- il mulinello: acqua che gira e quattro ciuffi di schiuma
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2.4, R * 2.4), color = c, transp = 0.35, life = life,
			cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		local foam = {}
		for i = 1, 4 do
			foam[i] = S.part({ size = Vector3.new(0.3, 0.2, 2.2), color = FOAM, life = life })
		end
		-- l'equipaggio: tre caschi con le pagaie
		local crew = {}
		for i = 1, 3 do
			crew[i] = { h = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = helmet, life = life }),
				o = S.part({ size = Vector3.new(0.2, 3, 0.5), color = OAR, life = life }) }
		end
		local st = { up = 0 }
		S.loop(function(dt, tt)
			if not (pool.Parent and me.alive) then
				return false
			end
			for i = 1, 4 do
				local a = -tt * 4 + i * math.pi / 2
				local r = R * (0.35 + 0.15 * i)
				local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * 0.2
				foam[i].CFrame = CFrame.lookAt(q, q + Vector3.new(math.sin(a), 0, -math.cos(a)))
			end
			local g = S.ground(me.pos)
			local f = me.facing or d
			local side = Vector3.new(-f.Z, 0, f.X)
			for i = 1, 3 do
				local sgn = (i == 2) and -1 or 1
				local hp = g + f * (1.4 - (i - 1) * 1.4) + side * (0.9 * sgn) + UP * (2.4 + math.abs(math.sin(tt * 8 + i)) * 0.25)
				crew[i].h.CFrame = CFrame.new(hp)
				local stroke = math.sin(tt * 10 + i * 1.3) * 0.7
				crew[i].o.CFrame = CFrame.new(hp + side * (1.2 * sgn) - UP * 0.6) * CFrame.lookAt(Vector3.new(), f) * CFrame.Angles(stroke, 0, -0.5 * sgn + st.up * 2.2 * sgn)
			end
			return tt < life
		end, life)
		for i = 1, 3 do
			G.after((i - 1) * 0.22, function()
				if me.alive and S.alive(rec) then
					S.say(crew[i].h, CHEER[i], (i == 1) and c or helmet, 0.5)
				end
			end, "rafting grido")
		end
		S.warn(P, R, 0.95, c)
		-- il gommone scivola nel mulinello, poi gira attorno al nemico
		local O = S.ground(me.pos)
		local a0 = math.atan2((O - P).Z, (O - P).X)
		local start = P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R
		S.anim(0.5, function(a)
			if me.alive then
				me.pos = S.ground(O:Lerp(start, a))
				me.facing = d
			end
		end, function()
			S.anim(1.7, function(a)
				if not me.alive then
					return
				end
				local ang = a0 + a * math.pi * 3
				me.pos = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
				me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			end)
		end)
		for i = 0, 2 do
			G.after(1.0 + i * 0.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = FOAM, size = 0.8 + i * 0.15 })
				S.show("props", me.pos + UP * 2, { c = c, c2 = FOAM, n = 6, mode = "ball" })
				S.hit(me, P, R, 2.5 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
			end, "rafting schizzo")
		end
		S.seq({
			{ 2.05, function()
				if S.alive(rec) then
					S.warn(P, 3.6, 0.6, FOAM)
				end
			end },
			{ 2.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.up = 1
				S.say(crew[1].h, "FUORI!", c, 0.5)
				S.fx("geyser", { c = c, pos = P, r = 3.6 })
				S.show("label", P + UP * 8, { tx = "ZAMPILLO!", c = c, size = 1.3 })
				S.hit(me, P, 3.6, 7 * k, { knock = 10, up = 26, fx = item.fx, bag = rec })
				S.fade(pool, 0.5)
				for i = 1, 4 do
					S.fade(foam[i], 0.4)
				end
			end },
			{ 3.0, function()
				for i = 1, 3 do
					S.fade(crew[i].h, 0.3)
					S.fade(crew[i].o, 0.3)
				end
			end },
			{ 3.3, function()
				me.giro = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 3.1, next = G.now() + 0.4, fn = function(me, t)
				return whirl(me, t, rec)
			end }
		end,
	}
end
