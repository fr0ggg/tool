-- RAGNO PALOMBARO (stella N, shield): la campana d'aria che ti protegge resta. In piu' accanto a te arriva
-- il ragno palombaro col suo elmo d'ottone e la pompa a mano: "PUMP! PUMP!", riempie la campana di bolle e
-- la barra della PRESSIONE sale. Sulla campana spunta una valvola che si gira verso il nemico (la striscia
-- e il cerchio sono l'avviso): "VALVOLA APERTA!", e un getto di bolle "PSSSHH!" lo spinge via. L'ultima
-- bollona gli scoppia addosso: "BLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BUBBLE = Color3.fromRGB(190, 235, 255)
	local BRASS = Color3.fromRGB(210, 160, 60)
	local DARK = Color3.fromRGB(50, 45, 60)

	local function pump(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BUBBLE
		local c = G.fxColor(item.fx, cB)
		local me = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local spot = me + side * 4.5
		-- il ragno con l'elmo, la pompa e la valvola
		local cf = S.face(spot + UP * 1, d)
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = DARK, life = L, cf = cf * CFrame.new(0, 0, 0.6) })
		local helmet = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = BRASS, mat = "Metal", life = L, cf = cf * CFrame.new(0, 0.3, -0.7) })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = cB, mat = "Glass", transp = 0.3, life = L, cf = cf * CFrame.new(0, 0.3, -1.45) * CFrame.Angles(0, math.pi / 2, 0) })
		for i = 1, 6 do
			local s = (i % 2 == 0) and 1 or -1
			local z = math.floor((i - 1) / 2) * 0.6 - 0.4
			S.part({ size = Vector3.new(0.2, 0.2, 1.6), color = DARK, life = L, cf = cf * CFrame.new(s * 1, -0.4, z) * CFrame.Angles(0.5, s * 1.3, 0) })
		end
		local base = spot - side * 1.6 + d * 0.5
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.6, 0.6), color = BRASS, mat = "Metal", life = L, cf = CFrame.new(base + UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2) })
		local handle = S.part({ size = Vector3.new(1.6, 0.25, 0.25), color = DARK, life = L })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = BRASS, mat = "Metal", transp = 1, life = L, cf = CFrame.lookAt(me + UP * 2.5 + d * 3.5, me + UP * 2.5 + d * 5) * CFrame.Angles(0, math.pi / 2, 0) })
		S.say(helmet, "PALOMBARO PRONTO!", BRASS, 0.7)
		S.show("meter", me + UP * 2, { tx = "PRESSIONE", c = c, dur = 1.3 })
		S.anim(1.2, function(a)
			if handle.Parent then
				local y = 2.6 - 0.9 * math.abs(math.sin(a * math.pi * 3))
				handle.CFrame = CFrame.new(base + UP * y) * CFrame.Angles(0, math.atan2(-d.X, -d.Z), 0)
			end
		end)
		for i = 1, 3 do
			G.after(i * 0.38, function()
				if not (u.alive and tube.Parent) then
					return
				end
				S.show("label", base + UP * 4, { tx = "PUMP!", c = BRASS, size = 0.6 })
				local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cB, mat = "Glass", transp = 0.4, life = 0.6 })
				S.fly(b, base + UP * 1.5, G.pos(u) + UP * 2, 0.45, 2)
			end, "palombaro pompa")
		end
		-- avviso: striscia di bolle a terra verso il nemico e cerchio su di lui
		local strip = S.part({ size = Vector3.new(4, 0.1, 16), color = c, neon = true, transp = 0.65, life = 1.6, cf = S.face(me + d * 10 + UP * 0.08, d) })
		G.after(0.6, function()
			if u.alive then
				nozzle.Transparency = 0
				S.warn(P, 4, 0.9, c)
				S.say(nozzle, "VALVOLA APERTA!", BRASS, 0.7)
			end
		end, "palombaro valvola")
		G.after(1.5, function()
			S.fade(strip, 0.2)
			if not u.alive then
				return
			end
			local from = G.pos(u) + d * 4
			S.show("label", from + d * 5 + UP * 4, { tx = "PSSSHH!", c = c, size = 1.2 })
			S.fx("cone", { c = c, dir = d, from = from, range = 18 })
			for i = 1, 6 do
				local a = (i - 3.5) * 0.12
				local dd = (d * math.cos(a) + side * math.sin(a))
				local b = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (0.7 + (i % 3) * 0.3), color = cB, mat = "Glass", transp = 0.35, life = 0.7 })
				S.fly(b, from + UP * 2, from + dd * 16 + UP * (1 + i % 3), 0.45, 1, function()
					S.fade(b, 0.15)
				end)
			end
			S.cone(u, G.pos(u), d, 20, 40, 6 * k, { knock = 30, fx = item.fx, bag = bag })
			S.warn(P, 3.5, 0.6, c)
		end, "palombaro getto")
		G.after(2.1, function()
			if not u.alive then
				return
			end
			local T = S.ground(e.alive and (G.pos(e) - P).Magnitude < 8 and G.pos(e) or P)
			S.fx("pop", { c = c, pos = T + UP * 2, r = 3.5 })
			S.show("label", T + UP * 6, { tx = "BLOP!", c = c, size = 1 })
			S.hit(u, P, 3.5, 4 * k, { knock = 6, up = 14, fx = item.fx, bag = bag })
			S.say(helmet, "BLUB BLUB!", BRASS, 0.6)
		end, "palombaro blop")
		G.after(2.6, function()
			S.fade(body, 0.3)
			S.fade(helmet, 0.3)
			S.fade(glass, 0.3)
			S.fade(tube, 0.3)
			S.fade(handle, 0.3)
			S.fade(nozzle, 0.3)
		end, "palombaro fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				pump(ps, item)
			end, "ragno_palombaro")
		end,
	}
end
