-- CASSAFORTE (stella E, dal cielo): la cassaforte piomba sul nemico dentro il cerchio e si pianta a
-- terra "CLANG!". Poi la ruota della combinazione gira da sola "CLIC... CLIC... CLIC!": a ogni scatto
-- una freccia dorata a terra indica una direzione diversa (l'avviso) e dalla cassaforte parte un getto
-- di monete da quella parte. Alla fine lo sportello si apre di colpo... ed e' vuota: "VUOTA?!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local STEEL = Color3.fromRGB(70, 75, 85)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[2] or GOLD)
		local H = 4 * math.clamp(item.size or 1, 0.8, 1.5)
		local safe = S.model(item, { height = H })
		local land, face = S.ground(spot), dir
		S.place(safe, CFrame.new(spot + UP * 60))
		S.seq({
			-- sceglie il bersaglio dopo l'entrata e blocca il punto
			{ 0.2, function()
				local t = u.alive and S.enemy(u, 45)
				land = S.ground(t and G.pos(t) or spot)
				face = G.flatDir(land, G.pos(u))
				S.warn(land, 4.5, 0.85, c)
				S.fly(safe, land + UP * 40, land, 0.85, 0, nil)
			end },
			{ 1.05, function()
				if not (S.alive(rec) and u.alive and safe.Parent) then
					return
				end
				S.place(safe, S.face(land, face))
				S.hit(u, land, 4.5, 11 * k, { knock = 35, stun = 0.5, fx = item.fx, bag = rec })
				S.fx("crater", { pos = land, r = 4 })
				S.show("label", land + UP * (H + 2), { tx = "CLANG!", c = STEEL, size = 1.3 })
				S.shake(land, 2)
			end },
		})
		-- la ruota della combinazione e i tre getti di monete
		local dial
		G.after(1.2, function()
			if not (safe.Parent and S.alive(rec)) then
				return
			end
			dial = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = c, neon = true, life = 4 })
			S.loop(function(dt, t)
				if not (dial.Parent and safe.Parent) then
					return false
				end
				local cf = S.cf(safe)
				dial.CFrame = cf * CFrame.new(0, H * 0.55, -H * 0.55) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(t * 8, 0, 0)
				return true
			end, 4)
		end, "ruota")
		for i = 1, 3 do
			G.after(0.9 + i * 0.6, function()
				if not (u.alive and S.alive(rec) and safe.Parent) then
					return
				end
				local o = G.nearestEnemy(u.team, land, 30)
				local base = o and G.flatDir(land, G.pos(o)) or face
				local ang = (i - 1) * math.pi * 2 / 3
				local ca, sa = math.cos(ang), math.sin(ang)
				local d = Vector3.new(base.X * ca - base.Z * sa, 0, base.X * sa + base.Z * ca)
				local from = land + d * (H * 0.6)
				local to = S.ground(from + d * 14)
				S.show("label", land + UP * (H + 1.5), { tx = "CLIC!", c = c, size = 0.8 })
				local arrow = S.part({ shape = "Wedge", size = Vector3.new(2, 0.3, 3), color = c, neon = true, life = 0.9 })
				arrow.CFrame = S.face(from + d * 2 + UP * 0.2, d)
				for j = 1, 2 do
					S.warn(S.ground(from:Lerp(to, j / 2)), 2.5, 0.55, c)
				end
				G.after(0.55, function()
					if not (u.alive and S.alive(rec)) then
						return
					end
					S.line(u, from + UP, to + UP, 2.2, 5 * k, { knock = 30, fx = item.fx, bag = rec })
					S.fx("coins", { pos = from + UP * 2 })
					S.show("props", from:Lerp(to, 0.5) + UP * 1.5, { mode = "cyl", c = GOLD, c2 = c, n = 10, r = 5, size = 0.4 })
					S.fx("line", { from = from + UP, to = to + UP, c = GOLD, w = 1.2 })
				end, "monete")
			end, "scatto")
		end
		-- lo sportello si apre: e' vuota!
		G.after(3.6, function()
			if not (safe.Parent and S.alive(rec)) then
				return
			end
			local door = S.lid(safe, { size = Vector3.new(H * 0.8, H * 0.8, 0.2), pos = Vector3.new(0, H * 0.5, -H * 0.56), hinge = Vector3.new(-H * 0.4, 0, 0), axis = "y", color = STEEL, mat = "Metal" })
			door:open(0.3, 120)
			S.say(safe, "VUOTA?!", GOLD, 1.2)
			S.show("glyphs", S.cf(safe).Position + UP * H * 0.5 + face * H * 0.6, { tx = "~", c = Color3.fromRGB(200, 200, 200), n = 4, mode = "rise" })
			G.after(1, function()
				if safe.Parent then
					S.fade(safe, 0.5)
				end
			end, "via")
		end, "sportello")
		S.remove(safe, 5.4)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			run(rec, spot, dir or S.dir(u))
		end,
	}
end
