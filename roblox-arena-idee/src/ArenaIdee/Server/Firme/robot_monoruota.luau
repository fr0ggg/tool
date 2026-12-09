-- ROBOT MONORUOTA (stella N, mount): il robot su una ruota sola carica e lascia la scia d'olio come sempre.
-- Ogni tanto pero' fa "GIRO GIRO!": sfreccia in tondo attorno al nemico e sgocciola un ANELLO D'OLIO
-- (il cerchio e' l'avviso): "SCIVOLONE!", chi c'e' dentro slitta e rallenta. Ma sull'olio scivola anche la
-- sua ruota di scorta, che scappa: "LA MIA RUOTA!". Rotola in tondo dentro l'anello colpendo il nemico e il
-- robot la insegue ("ASPETTA!"), finche' lei taglia per il centro e lui la riacchiappa: "PRESA! CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OIL = Color3.fromRGB(25, 22, 30)
	local SHINE = Color3.fromRGB(255, 230, 60)

	local function ring(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[2] or SHINE
		local c = G.fxColor(item.fx, cS)
		S.hold(me, 3.1)
		local T = S.ground(G.pos(t))
		local R = 5.5
		local O = me.pos
		local a0 = math.atan2(O.Z - T.Z, O.X - T.X)
		S.say(model, "GIRO GIRO!", cS, 0.7)
		S.warn(T, R + 0.5, 1.1, c)
		local drops = {}
		local N = 8
		local from = O
		local start = S.ground(T + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R)
		S.anim(0.2, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(start, a))
			end
		end)
		G.after(0.2, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local placed = 0
			S.anim(0.85, function(a)
				if not me.alive then
					return
				end
				local ang = a0 + a * math.pi * 2
				local p = S.ground(T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
				me.pos = p
				me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
				while placed < math.floor(a * N + 0.001) and placed < N do
					placed = placed + 1
					drops[placed] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.6, 3.6), color = OIL, mat = "Glass", transp = 0.15, life = 2.8, cf = CFrame.new(p + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				end
			end)
		end, "monoruota giro")
		local cW = item.colors[1] or Color3.fromRGB(190, 195, 205)
		local tire = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.4, 2.4), color = Color3.fromRGB(35, 35, 40), life = 3.2, transp = 1 })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1, 1), color = cS, neon = true, life = 3.2, transp = 1 })
		-- la ruota di scorta: wa = angolo sull'anello, wr = raggio, on = visibile
		local ws = { wa = a0, wr = 2.8, on = false, roll = 0, at = nil }
		S.loop(function(dt)
			if not tire.Parent then
				return false
			end
			if ws.on then
				ws.roll = ws.roll + dt * 18
				local p = ws.at or (T + Vector3.new(math.cos(ws.wa), 0, math.sin(ws.wa)) * ws.wr)
				local tan = Vector3.new(-math.sin(ws.wa), 0, math.cos(ws.wa))
				local cf = CFrame.lookAt(p + UP * 1.2, p + UP * 1.2 + tan) * CFrame.Angles(ws.roll, 0, 0)
				tire.CFrame = cf
				hub.CFrame = cf
			end
			return true
		end, 3.2)
		S.seq({
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", T + UP * 6, { tx = "SCIVOLONE!", c = cS, size = 1.2 })
				S.show("sparkle", T + UP, { c = cS, n = 8 })
				local _, list = S.hit(me, T, R + 0.5, 4 * k, { knock = 4, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "slow", 1.8)
				end
				-- la ruota di scorta sulla schiena scivola sull'olio e scappa
				ws.on = true
				ws.at = me.pos
				tire.Transparency = 0
				hub.Transparency = 0
				S.say(model, "LA MIA RUOTA!", cS, 0.8)
				S.warn(T, 3.5, 1.2, c)
				local from = me.pos
				local to = T + Vector3.new(math.cos(a0), 0, math.sin(a0)) * ws.wr
				S.anim(0.3, function(a)
					ws.at = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 2
				end, function()
					ws.at = nil
				end)
			end },
			{ 1.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- due giri dentro l'anello: la ruota rotola, il robot la insegue saltellando
				local seen1, seen2 = {}, {}
				local last = T + Vector3.new(math.cos(ws.wa), 0, math.sin(ws.wa)) * ws.wr + UP
				S.say(model, "ASPETTA! TORNA QUI!", cS, 0.7)
				S.anim(0.9, function(a)
					if not me.alive then
						return
					end
					ws.wa = a0 + a * math.pi * 4
					local now = T + Vector3.new(math.cos(ws.wa), 0, math.sin(ws.wa)) * ws.wr + UP
					S.sweep(me, last, now, 1.6, 3 * k, { knock = 8, fx = item.fx, bag = rec }, a < 0.5 and seen1 or seen2)
					last = now
					local ra = ws.wa - 0.9
					me.pos = S.ground(T + Vector3.new(math.cos(ra), 0, math.sin(ra)) * (R - 0.5))
					me.facing = Vector3.new(-math.sin(ra), 0, math.cos(ra))
				end)
			end },
			{ 1.95, function()
				S.warn(T, 3.5, 0.7, c)
			end },
			{ 2.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- la ruota taglia per il centro e il robot la riacchiappa: PRESA!
				local from = T + Vector3.new(math.cos(ws.wa), 0, math.sin(ws.wa)) * ws.wr
				local goal = me.pos
				S.anim(0.25, function(a)
					ws.at = from:Lerp(goal, a)
				end, function()
					ws.on = false
					tire.Transparency = 1
					hub.Transparency = 1
					S.say(model, "PRESA! CLIC!", cS, 0.6)
				end)
				S.show("label", T + UP * 7, { tx = "TONF-TONF!", c = cW, size = 1.1 })
				S.show("props", T + UP, { mode = "ball", c = OIL, c2 = cS, n = 8, size = 0.4 })
				S.hit(me, T, 3.5, 7 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.9, function()
				for i = 1, #drops do
					S.fade(drops[i], 0.4)
				end
				S.remove(tire)
				S.remove(hub)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 6, range = 26, pause = 3.1, next = G.now() + 0.4, fn = function(me, t)
				return ring(me, t, rec)
			end }
		end,
	}
end
