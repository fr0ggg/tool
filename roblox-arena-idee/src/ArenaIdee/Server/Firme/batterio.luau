-- BATTERIO (stella G, evocazione): lo sciame di bacilli contagia come sempre. Ogni tanto un bacillo chiama
-- "RADUNO!": sotto il nemico si accende il cerchio e dal cielo cala una gigantesca piastra di vetro da
-- laboratorio che lo chiude dentro. Li' i batteri si dividono a vista d'occhio, "x2! x4! x8! x16!", finche'
-- la piastra e' piena di verde e il coperchio salta via: "CONTAGIO!", una nuvola che avvelena e rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIME = Color3.fromRGB(150, 230, 60)
	local GLASS = Color3.fromRGB(200, 235, 255)

	local function culture(me, t, rec)
		if not (S.alive(rec) and t and t.alive) then
			return false
		end
		if rec.dishUntil and G.now() < rec.dishUntil then
			return false
		end
		rec.dishUntil = G.now() + 8
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or LIME)
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		-- mira bloccata qui: il cerchio resta fermo fino al CONTAGIO
		local P = S.ground(G.pos(t))
		S.warn(P, R, 1.75, c)
		if me.model then
			S.say(me.model, "RADUNO!", c, 0.8)
		end
		local disc = CFrame.Angles(0, 0, math.rad(90))
		local floor = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), cf = CFrame.new(P + UP * 0.1) * disc, color = GLASS, mat = "Glass", transp = 0.6, life = 2.6 })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2 + 0.4, R * 2 + 0.4), color = GLASS, mat = "Glass", transp = 0.55, life = 2.6 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(2.6, R * 2 + 0.2, R * 2 + 0.2), color = GLASS, mat = "Glass", transp = 0.85, life = 2.6 })
		local lidY = 12
		local flying = false
		local germs = {}
		local spots = {}
		for i = 1, 16 do
			local a = math.random() * math.pi * 2
			local r = math.sqrt(math.random()) * (R - 0.8)
			spots[i] = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		end
		S.loop(function(dt, tt)
			if not lid.Parent then
				return false
			end
			if not flying then
				lid.CFrame = CFrame.new(P + UP * lidY) * disc
			end
			rim.CFrame = CFrame.new(P + UP * math.min(lidY, 1.4)) * disc
			for i = 1, #germs do
				local g = germs[i]
				if g.Parent then
					g.CFrame = CFrame.new(P + spots[i] + UP * (0.5 + math.abs(math.sin(tt * 7 + i)) * 0.4)) * CFrame.Angles(0, tt * 3 + i, 0)
				end
			end
			return tt < 2.5
		end, 2.6)
		-- 1) la piastra cala dal cielo
		S.anim(0.45, function(a)
			lidY = 12 - (12 - 2.6) * S.ease.bounce(a)
		end)
		-- 2) i batteri si dividono: 2, 4, 8, 16
		for step = 1, 4 do
			S.seq({ { 0.45 + step * 0.25, function()
				if not (lid.Parent and S.alive(rec)) then
					return
				end
				local n = math.floor(2 ^ step + 0.5)
				for i = #germs + 1, n do
					germs[i] = S.part({ size = Vector3.new(0.9, 0.45, 0.45), color = c, neon = true, life = 2.3 })
				end
				S.show("label", P + UP * (4 + step * 0.4), { tx = "x" .. n .. "!", c = c, size = 0.6 + step * 0.15 })
			end } })
		end
		-- 3) CONTAGIO: il coperchio salta e la nuvola avvelena
		S.seq({ { 1.75, function()
			if not S.alive(rec) then
				return
			end
			flying = true
			S.fly(lid, lid.Position, P + UP * 9 + Vector3.new(3, 0, 0), 0.5, 3, function()
				S.fade(lid, 0.3)
			end, 1)
			S.show("label", P + UP * 6, { tx = "CONTAGIO!", c = c, size = 1.2 })
			S.fx("cloud", { c = c, pos = P, r = R, time = 1.2 })
			S.hit(me, P, R, 9 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
			for i = 1, #germs do
				S.fade(germs[i], 0.4)
			end
			S.fade(floor, 0.5)
			S.fade(rim, 0.5)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 0.6,
				fn = function(me, t)
					return culture(me, t, rec)
				end,
			}
		end,
	}
end
