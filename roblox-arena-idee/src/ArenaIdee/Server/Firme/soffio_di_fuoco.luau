-- SOFFIO DI FUOCO (stella E, raggio): al posto del getto normale le guance ti si gonfiano come due
-- palloncini rossi ("MMMF!") mentre a terra davanti si accende un ventaglio largo (l'avviso). Poi soffi
-- un fiume di fiamme corto ma larghissimo, a ondate, con le lingue di fuoco che rotolano avanti.
-- Alla fine ti esce una nuvoletta di fumo nero, tossisci "COFF COFF!" e resta una macchia di fuliggine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 60, 40)
	local FIRE = Color3.fromRGB(255, 140, 30)
	local SOOT = Color3.fromRGB(30, 28, 28)

	local function breathe(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[1] or FIRE)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local origin = G.pos(u)
		local range = 14 * math.clamp(item.size or 1, 0.8, 1.4)
		-- 1) le guance che si gonfiano
		local cheeks = {}
		for i = 1, 2 do
			cheeks[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = RED, life = 0.8 })
		end
		S.say(u.model, "MMMF!", RED, 0.7)
		S.anim(0.65, function(a)
			if not (u.alive and u.root) then
				return
			end
			local head = u.root.Position + UP * 1.6 + dir * 0.7
			local s = 0.4 + 1.1 * S.ease.back(a)
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				cheeks[i].Size = Vector3.new(s, s, s)
				cheeks[i].CFrame = CFrame.new(head + side * (sg * (0.5 + s * 0.3)))
			end
		end, function()
			S.remove(cheeks[1])
			S.remove(cheeks[2])
		end)
		for i = 1, 3 do
			S.warn(S.ground(origin + dir * (i * range / 3.5)), 2 + i * 1.6, 0.65, c)
		end
		-- 2) il fiume di fiamme a ondate
		for n = 1, 5 do
			G.after(0.65 + (n - 1) * 0.22, function()
				if not (u.alive and u.root) then
					return
				end
				local from = origin + UP * 1.6
				S.fx("cone", { c = c, dir = dir, from = from, range = range })
				S.cone(u, origin, dir, range, 100, 3 * k, { knock = 10, burn = (n == 5) and 1.5 or nil, fx = item.fx, bag = w })
				local tongue = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = (n % 2 == 0) and FIRE or RED, neon = true, life = 0.6 })
				local sideOff = side * ((n - 3) * 1.6)
				S.fly(tongue, from, S.ground(origin + dir * range + sideOff) + UP, 0.5, 1)
				S.fade(tongue, 0.5)
			end, "fiamme")
		end
		-- 3) fumo nero, tosse e fuliggine
		G.after(1.85, function()
			if not (u.alive and u.root) then
				return
			end
			S.show("smoke", u.root.Position + UP * 2 + dir, { c = SOOT, c2 = Color3.fromRGB(80, 80, 80), n = 6, r = 1.5 })
			S.say(u.model, "COFF COFF!", Color3.fromRGB(180, 180, 180), 1)
			local spot = S.ground(origin + dir * (range * 0.5))
			local soot = S.part({ shape = "Cylinder", size = Vector3.new(0.05, range * 0.8, range * 0.8), color = SOOT, transp = 0.3, life = 3 })
			soot.CFrame = CFrame.new(spot + UP * 0.04) * CFrame.Angles(0, 0, math.rad(90))
			S.fade(soot, 2.8)
		end, "tosse")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			return breathe(ps, item, w)
		end,
	}
end
