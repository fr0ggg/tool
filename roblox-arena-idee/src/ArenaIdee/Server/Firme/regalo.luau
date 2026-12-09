-- REGALO (stella C, bomba): il pacco cade davanti a te, saltella impaziente ("PER CHI SARA'?") e si
-- scarta da solo: le quattro pareti di carta volano via come petali. Dentro c'e' una sorpresa a caso:
--  PUPAZZO: una testa da clown su una molla sbuca, ride "AH-AH-AH!" e sputa un ventaglio di bolle matte;
--  RAZZO:   un razzetto a strisce si alza, punta il nemico (cerchio d'avviso) e ci piomba sopra;
--  CORIANDOLI: un cannone di coriandoli spara in aria tre palline-bomba che cadono e scoppiano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.new(1, 1, 1)

	local function clown(rec, u, base, dir, k, c, item)
		local spring = {}
		for i = 1, 5 do
			spring[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.2, 1.2), color = (i % 2 == 0) and WHITE or c, mat = "Metal", life = 3 })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = Color3.fromRGB(255, 230, 210), life = 3 })
		local nose = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(255, 40, 40), life = 3 })
		S.anim(2.4, function(a, dt)
			if not head.Parent then
				return
			end
			local hgt = 1 + 4 * S.ease.elastic(math.min(1, a * 3))
			local sway = math.sin(a * 18) * 0.8 * (1 - a)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			for i = 1, 5 do
				local f = i / 6
				spring[i].CFrame = CFrame.new(base + UP * (hgt * f) + side * sway * f) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local hp = base + UP * (hgt + 1) + side * sway
			head.CFrame = S.face(hp, dir)
			nose.CFrame = S.face(hp, dir) * CFrame.new(0, 0, -1.05)
		end)
		S.say(head, "AH-AH-AH!", c, 1)
		S.warn(S.ground(base + dir * 6), 5, 0.7, c)
		G.after(0.7, function()
			if not (S.alive(rec) and u.alive and head.Parent) then
				return
			end
			S.fx("cone", { from = head.Position, dir = dir, range = 11, c = c })
			S.show("glyphs", head.Position, { tx = "?!", c = c, n = 8, r = 6, mode = "burst" })
			S.cone(u, base, dir, 11, 70, 10 * k, { knock = 15, fx = item.fx, bag = rec })
			local list = G.targets(u.team, base + dir * 6, 6)
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.5, 1, u)
			end
		end, "pupazzo")
	end

	local function rocket(rec, u, base, dir, k, c, item)
		local e = S.enemy(u, 40)
		local tp = S.ground(e and G.pos(e) or (base + dir * 14))
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.9, 0.9), color = c, life = 3 })
		local cone = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = WHITE, life = 3 })
		local top = base + UP * 10
		S.say(base + UP * 3, "FIUUU!", c, 0.8)
		S.warn(tp, 4, 1.1, c)
		S.anim(0.6, function(a)
			if body.Parent then
				local p = base:Lerp(top, S.ease.out(a)) + UP
				body.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 10, math.pi / 2)
				cone.CFrame = CFrame.new(p + UP * 1.3)
				S.fx("jump", { pos = p - UP * 1.4 })
			end
		end, function()
			S.anim(0.5, function(a)
				if body.Parent then
					local p = top:Lerp(tp + UP, a * a)
					local d = (tp - top).Unit
					body.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
					cone.CFrame = CFrame.new(p + d * 1.3)
				end
			end, function()
				S.remove(body)
				S.remove(cone)
				if S.alive(rec) and u.alive then
					S.boom(u, tp, 4, 13 * k, { knock = 40, fx = item.fx, c = c, bag = rec })
					S.show("firework", tp, { c = c, n = 3 })
				end
			end)
		end)
	end

	local function confetti(rec, u, base, dir, k, c, item)
		S.show("confetti", base + UP * 3, { c = c, c2 = item.colors[2], n = 40 })
		S.say(base + UP * 3, "AUGURI!", c, 1)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local e = S.enemy(u, 30)
		local center = e and G.pos(e) or (base + dir * 8)
		for i = 1, 3 do
			local land = S.ground(center + side * ((i - 2) * 3.5) + dir * ((i == 2) and 0 or -1.5))
			local ball = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = (i % 2 == 0) and c or WHITE, life = 3 })
			S.warn(land, 3, 1.0, c)
			S.fly(ball, base + UP * 2, land + UP * 0.6, 1.0, 9, function()
				S.remove(ball)
				if S.alive(rec) and u.alive then
					S.fx("pop", { pos = land, r = 3, c = c })
					S.show("confetti", land, { c = c, n = 12 })
					S.hit(u, land, 3, 7 * k, { knock = 20, fx = item.fx, bag = rec })
				end
			end, 2)
		end
	end

	local SURPRISES = { clown, rocket, confetti }

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or Color3.fromRGB(230, 40, 50)
		local ribbon = item.colors[2] or Color3.fromRGB(255, 205, 60)
		local base = S.ground(spot)
		local box = S.model(item, { height = 2.2 })
		local look = S.face(base, -dir)
		S.place(box, look)
		S.say(box, "PER CHI SARA'?", ribbon, 1)
		-- saltella impaziente
		S.anim(1.0, function(a)
			if box.Parent then
				S.place(box, look * CFrame.new(0, math.abs(math.sin(a * math.pi * 3)) * 1.2, 0) * CFrame.Angles(0, math.sin(a * 20) * 0.2, 0))
			end
		end, function()
			if not (S.alive(rec) and u and u.alive) then
				S.remove(box)
				return
			end
			-- si scarta: quattro pareti volano via
			S.remove(box)
			S.fx("poof", { pos = base + UP, r = 2.5, c = ribbon })
			for i = 1, 4 do
				local ang = i * math.pi / 2
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				local wall = S.part({ size = Vector3.new(2.2, 2.2, 0.15), color = (i % 2 == 0) and ribbon or c, life = 1.6 })
				S.fly(wall, base + UP * 1.1 + out, S.ground(base + out * 6) + UP * 0.2, 0.7, 4, function()
					S.fade(wall, 0.4)
				end, 1)
			end
			local pick = SURPRISES[math.random(1, #SURPRISES)]
			S.show("label", base + UP * 2, { tx = "SORPRESA!", c = ribbon })
			pick(rec, u, base, dir, k, c, item)
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			dir = dir or S.dir(S.owner(rec))
			dir = Vector3.new(dir.X, 0, dir.Z)
			if dir.Magnitude < 0.01 then
				dir = Vector3.new(0, 0, -1)
			end
			run(rec, spot, dir.Unit)
		end,
	}
end
