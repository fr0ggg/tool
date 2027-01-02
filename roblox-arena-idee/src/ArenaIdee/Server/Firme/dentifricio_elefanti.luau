-- DENTIFRICIO DEGLI ELEFANTI (stella D, aura): la schiuma normale resta. In piu' davanti a te compare una
-- beuta: due fialette (rosa e gialla) ci versano dentro le loro gocce, parte il conto alla rovescia
-- "3, 2, 1..." e dalla beuta esce un SERPENTE di schiuma a spirale che sale altissimo. Sotto il nemico si
-- accende il cerchio: il serpentone si piega e gli crolla addosso ("SPLOFF!"), seppellendolo sotto una
-- montagnola di schiuma colorata che incolla e fa scivolare chi ci resta dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = { Color3.fromRGB(255, 150, 200), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 225, 90) }

	local function eruption(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local cols = { item.colors[1] or FOAM[1], item.colors[2] or FOAM[2], item.colors[3] or FOAM[3] }
		local dir = S.dir(u, ps.aim)
		local spot = S.ground(G.pos(u) + dir * 4)
		local beaker = S.prop("bottle", "beaker", { Color3.fromRGB(220, 240, 255), cols[1] }, 2.6)
		if beaker then
			S.place(beaker, S.face(spot, dir))
			S.remove(beaker, 3.4)
		end
		-- le due fialette che versano
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			local side = Vector3.new(-dir.Z, 0, dir.X) * s
			local vial = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.5, 0.5), color = (i == 1) and FOAM[1] or FOAM[3], mat = "Glass", transp = 0.2, life = 1.2 })
			S.anim(0.8, function(a)
				if vial.Parent then
					local p = spot + UP * 4 + side * (1.6 - a * 0.6)
					vial.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(dir, s * (math.pi / 2 - a * 2))
				end
			end)
			S.seq({ { 0.35 + i * 0.15, function()
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = vial.Color, neon = true, life = 0.5 })
				S.fly(drop, spot + UP * 4 + side, spot + UP * 2.4, 0.3, 0, function()
					S.remove(drop)
				end)
			end } })
		end
		S.show("count", spot + UP * 3, { n = 3, tx = "FOAM!", c = cols[1], c2 = cols[3], dur = 1.2 })
		local balls, land = {}, nil
		local N = 10
		S.seq({
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				-- mira bloccata: il nemico piu' vicino alla beuta (o 12 studs avanti)
				local o = G.nearestEnemy(u.team, spot, 26)
				land = S.ground(o and G.pos(o) or (spot + dir * 12))
				S.warn(land, 6, 1.05, cols[1])
				S.say(spot + UP * 4, "FSSSHHH!", cols[1], 1)
				-- il serpente di schiuma sale a spirale
				for i = 1, N do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = cols[(i % 3) + 1], mat = "SmoothPlastic", life = 4 })
				end
				S.anim(0.6, function(a)
					for i = 1, N do
						local b = balls[i]
						if b.Parent then
							local y = math.min(a * N, i) / N
							local ang = i * 0.7 + a * 4
							b.Position = spot + UP * (2 + y * 16) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1.2 + y)
						end
					end
				end)
			end },
			{ 1.6, function()
				if not (u.alive and land) then
					for i = 1, #balls do
						S.remove(balls[i])
					end
					return
				end
				-- il serpentone si piega e crolla sul cerchio, dalla testa alla coda
				for i = N, 1, -1 do
					local b = balls[i]
					if b.Parent then
						local off = Vector3.new(math.cos(i * 2.4), 0, math.sin(i * 2.4)) * (i % 4) * 1.1
						S.fly(b, b.Position, land + off + UP * (1 + (i % 3) * 0.8), 0.25 + (N - i) * 0.01, 4)
					end
				end
				S.seq({ { 0.35, function()
					if not u.alive then
						return
					end
					S.show("label", land + UP * 5, { tx = "SPLOFF!", c = cols[1] })
					S.show("props", land + UP * 2, { c = cols[2], n = 8, mode = "ball" })
					local _, list = S.hit(u, land, 6, 9 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "sticky", 2, 1, u)
					end
				end } })
				-- la montagnola resta un po' e fa scivolare, poi si scioglie
				S.loop(function(dt, t)
					if t > 2.2 or not u.alive then
						for i = 1, #balls do
							if balls[i].Parent then
								S.fade(balls[i], 0.4)
							end
						end
						return false
					end
					if t > 0.5 and math.floor(t * 2) ~= math.floor((t - dt) * 2) then
						local list = S.targets(u.team, land, 6)
						for i = 1, #list do
							S.status(list[i].u, "slow", 0.7, 0.5, u)
						end
					end
					return true
				end, 2.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			eruption(ps, item)
		end,
	}
end
