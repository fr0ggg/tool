-- CHIRURGO (stella F, arma): i tagli normali del bisturi restano. Al primo colpo e poi ogni quarto parte
-- l'OPERAZIONE: sopra il nemico si accende la lampada da sala operatoria e a terra si disegna la linea
-- tratteggiata "TAGLIARE QUI". Poi tre tagli precisi a zeta ("ZAC! ZAC! ZAC!") che ti ridanno vita, e
-- per finire i punti di sutura: il nemico resta "CUCITO" a terra per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAMP = Color3.fromRGB(255, 250, 225)
	local STITCH = Color3.fromRGB(30, 40, 50)

	local function operate(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local dir = S.dir(u, ps.aim)
		local t = G.nearestEnemy(u.team, G.pos(u) + dir * 9, 14)
		if not t then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(80, 220, 200))
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(u), tp)
		local side = Vector3.new(-d.Z, 0, d.X)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		S.say(u.model, "BISTURI!", c, 0.8)
		-- la lampada da sala operatoria
		local lamp = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.2, 3.2), cf = CFrame.new(tp + UP * 9) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(200, 205, 210), mat = "Metal", life = 2.2 })
		local bulb = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), cf = CFrame.new(tp + UP * 8.6) * CFrame.Angles(0, 0, math.pi / 2), color = LAMP, neon = true, life = 2.2 })
		S.show("spot", tp, { c = LAMP, r = 3, dur = 1.4 })
		-- la linea tratteggiata "TAGLIARE QUI"
		for i = -2, 2 do
			S.part({ size = Vector3.new(0.25, 0.1, 0.9), cf = S.face(tp + side * i * 1.4 + UP * 0.1, side) * CFrame.Angles(0, math.pi / 2, 0), color = Color3.new(1, 1, 1), neon = true, life = 1.6 })
		end
		S.say(tp + UP * 5, "TAGLIARE QUI", Color3.new(1, 1, 1), 0.8)
		S.warn(tp, 3, 0.7, c)
		-- tre tagli a zeta
		local cuts = {
			{ side * 2 + d * 1, -side * 2 + d * 1 },
			{ -side * 2 + d * 1, side * 2 - d * 1 },
			{ side * 2 - d * 1, -side * 2 - d * 1 },
		}
		for i = 1, 3 do
			S.seq({ { 0.7 + (i - 1) * 0.18, function()
				if not (u.alive and ps.weapon == w) then
					return
				end
				local a, b = tp + cuts[i][1] + UP * 2, tp + cuts[i][2] + UP * 2
				local sl = S.part({ size = Vector3.new(0.15, 0.5, (b - a).Magnitude), cf = CFrame.lookAt((a + b) / 2, b), color = c, neon = true, life = 0.4 })
				S.fade(sl, 0.35)
				S.say(tp + UP * (4 + i), "ZAC!", c, 0.4)
				local n = S.hit(u, tp, 3.2, 4 * k, { knock = 6, fx = item.fx, bag = w })
				if n > 0 then
					G.heal(u, 2 * math.min(k, 1.5), u)
				end
			end } })
		end
		-- i punti di sutura
		S.seq({ { 1.35, function()
			if not (u.alive and ps.weapon == w) then
				return
			end
			for i = -2, 2 do
				S.part({ size = Vector3.new(0.18, 0.12, 1.2), cf = S.face(tp + side * i * 0.8 + UP * 0.12, d) * CFrame.Angles(0, (i % 2 == 0) and 0.6 or -0.6, 0), color = STITCH, life = 1.2 })
			end
			local _, list = S.hit(u, tp, 3.4, 3 * k, { knock = 0, fx = item.fx, bag = w })
			for j = 1, #(list or {}) do
				S.status(list[j].u, "glue", 0.9, 1, u)
				S.show("label", list[j].u, { tx = "CUCITO!", c = c })
			end
			S.fade(lamp, 0.5)
			S.fade(bulb, 0.5)
		end } })
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return operate(ps, item, w)
		end,
	}
end
