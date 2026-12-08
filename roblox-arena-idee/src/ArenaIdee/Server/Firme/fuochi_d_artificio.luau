-- FUOCHI D'ARTIFICIO (stella C, arma): le stelle normali restano. Al primo colpo e poi uno si' e uno no
-- parte il RAZZONE: sale fischiando sopra il nemico e scoppia disegnando in cielo una figura di scintille
-- (un cuore, la volta dopo una stella). La figura cade intera e si "stampa" per terra attorno al nemico
-- (un cerchietto per ogni scintilla), poi le scintille corrono tutte verso il centro e scoppiano
-- insieme sotto di lui: "OOOH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	-- punti della figura (x, y fra -1 e 1)
	local function shape(heart)
		local pts = {}
		for i = 0, 9 do
			local t = (i / 10) * math.pi * 2
			if heart then
				local x = 16 * math.sin(t) ^ 3
				local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
				pts[#pts + 1] = Vector2.new(x / 17, y / 17)
			else
				local r = (i % 2 == 0) and 1 or 0.45
				pts[#pts + 1] = Vector2.new(math.sin(t) * r, math.cos(t) * r)
			end
		end
		return pts
	end

	local function bigRocket(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cols = item.colors or {}
		local c1 = cols[1] or Color3.fromRGB(255, 60, 60)
		local c2 = cols[3] or Color3.fromRGB(80, 120, 255)
		local aim = S.aim(u, ps.aim, 60)
		local t = G.nearestEnemy(u.team, aim, 14)
		local center = S.ground(t and G.pos(t) or aim)
		local heart = ((w.n or 1) % 4) == 1
		local size = 7 * math.max(1, math.sqrt(item.size or 1))
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local sky = center + UP * 22
		local from = muzzleOf(u)
		local rocket = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), color = c1, neon = true, life = 1 })
		S.say(u.model, "FIIIIUUU!", GOLD, 0.8)
		S.fly(rocket, from, sky, 0.7, 4, function()
			S.remove(rocket)
			S.flash(sky, c1, 6)
			S.show("label", sky, { tx = "OOOH!", c = heart and c1 or GOLD })
			local pts = shape(heart)
			for i = 1, #pts do
				local p = pts[i]
				local inSky = sky + side * p.X * size + UP * p.Y * size
				local land = S.ground(center + side * p.X * size + dir * p.Y * size)
				local spark = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = (i % 2 == 0) and c1 or c2, neon = true, life = 2.4 })
				spark.CFrame = CFrame.new(inSky)
				S.warn(land, 2, 0.9, c1)
				S.seq({
					-- la figura resta un attimo in cielo, poi cade intera
					{ 0.3, function()
						S.fly(spark, inSky, land + UP * 0.5, 0.6, 0, function()
							if not spark.Parent then
								return
							end
							S.fx("pop", { pos = land, r = 1.2, c = spark.Color })
							if u.alive then
								S.hit(u, land + UP * 1.5, 2, 2 * k, { knock = 8, fx = item.fx, bag = w })
							end
							-- poi corre verso il centro
							S.fly(spark, land + UP * 0.5, center + UP * 0.5, 0.45, 1.5, function()
								S.remove(spark)
							end)
						end)
					end },
				})
			end
			S.warn(center, 4, 1.35, GOLD)
			S.seq({
				{ 1.35, function()
					if u.alive then
						S.boom(u, center + UP * 1.5, 4.5, 11 * k, { fx = item.fx, knock = 45, c = GOLD, bag = w })
						S.show("confetti", center + UP * 2, { c = c1, c2 = c2, n = 25 })
					end
				end },
			})
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return bigRocket(ps, item, w)
		end,
	}
end
