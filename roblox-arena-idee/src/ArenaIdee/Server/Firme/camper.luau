-- CAMPER (stella E, costruzione): il camper arriva di lato e parcheggia davanti a te ("BIP BIP... PAAP!").
-- Si apre la portiera e si srotola il tendalino a righe: sotto il tendalino tu e gli amici vi curate un po'
-- alla volta. Sul tetto il barbecue sfrigola ("SFRIIIZ!"): tre volte soffia una palla di fumo sul nemico
-- piu' vicino (cerchio grigio 0,6 s prima) e chi ci resta dentro tossisce "COF COF!" e rallenta.
-- Alla fine il tendalino si richiude e il camper riparte ("BRUUUM!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(165, 165, 170)
	local ORANGE = Color3.fromRGB(240, 125, 40)
	local CREAM = Color3.fromRGB(250, 244, 228)
	local GREEN = Color3.fromRGB(90, 220, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9.5
			rec.expires = G.now() + 9.5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, SMOKE)
			dir = dir or S.dir(u)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local at = S.ground(spot or (G.pos(u) + dir * 8))
			local H = 6
			local van = S.model(item, { height = H })
			S.remove(van, 9.5)
			local pos = at + side * 14
			local ang, dAng = 0, 0
			local strips = {}
			for i = 1, 3 do
				strips[i] = S.part({ size = Vector3.new(0.15, 1.4, 6), color = (i == 2) and CREAM or ORANGE, life = 9.5 })
			end
			local door = S.part({ size = Vector3.new(0.15, 3, 1.5), color = item.colors[2] or CREAM, life = 9.5 })
			local grill = S.part({ size = Vector3.new(1.6, 0.8, 1), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = 9.5 })
			local coal = S.part({ size = Vector3.new(1.4, 0.1, 0.8), color = Color3.fromRGB(255, 110, 40), neon = true, life = 9.5 })
			-- tutto segue il camper (anche quando riparte)
			S.loop(function(dt, t)
				if not (S.alive(rec) and van.Parent) then
					return false
				end
				local base = CFrame.lookAt(pos, pos + side) -- +X locale = verso di te
				S.place(van, base)
				local hinge = base * CFrame.new(1.7, H * 0.78, 0)
				for i = 1, 3 do
					strips[i].CFrame = hinge * CFrame.Angles(0, 0, ang) * CFrame.new(0, -(i - 0.5) * 1.4, 0)
				end
				door.CFrame = base * CFrame.new(1.75, 1.6, 2.2) * CFrame.Angles(0, dAng, 0) * CFrame.new(0, 0, 0.75)
				grill.CFrame = base * CFrame.new(0, H + 0.4, -1.5)
				coal.CFrame = grill.CFrame * CFrame.new(0, 0.42 + math.sin(t * 20) * 0.03, 0)
				return true
			end, 9.5)
			S.say(van, "BIP BIP...", CREAM, 0.8)
			S.anim(0.9, function(a)
				pos = (at + side * 14):Lerp(at, S.ease.out(a))
			end)

			local function puff()
				if not (S.alive(rec) and u.alive and grill.Parent) then
					return
				end
				local t = S.enemy(u, 32)
				if not t then
					return
				end
				local P = S.ground(G.pos(t))
				S.say(grill, "SFRIIIZ!", ORANGE, 0.6)
				S.warn(P, 4, 0.65, c)
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, transp = 0.35, life = 2 })
				S.fly(ball, grill.Position + UP, P + UP * 1.5, 0.6, 5, function()
					S.remove(ball)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("cloud", { pos = P + UP, r = 4, c = c, time = 1.2 })
					local _, list = S.hit(u, P, 4, 5 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.show("label", list[i].u, { tx = "COF COF!", c = SMOKE })
					end
				end)
			end

			local function care(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local zone = S.ground(pos - dir * 4.5)
				local list = G.allies(u.team, zone, 4.5)
				for i = 1, #list do
					G.heal(list[i].u, 4 * math.min(k, 1.5), u)
				end
				if n % 2 == 1 then
					S.show("ring", zone, { c = GREEN, r = 4.5, dur = 0.8 })
				end
				S.show("smoke", grill.Position + UP, { c = SMOKE, n = 3, dur = 0.8 })
			end

			local steps = {
				{ 0.9, function()
					S.say(van, "PAAP!", ORANGE, 0.7)
					S.fx("thud", { pos = at, r = 4 })
					S.anim(0.6, function(a)
						dAng = 1.6 * S.ease.back(a)
						ang = 1.75 * S.ease.out(a)
					end)
				end },
				{ 1.3, puff }, { 3.0, puff }, { 4.7, puff },
				{ 8.0, function()
					S.say(van, "BRUUUM!", CREAM, 0.8)
					S.anim(0.4, function(a)
						dAng = 1.6 * (1 - a)
						ang = 1.75 * (1 - a)
					end)
					S.anim(1.2, function(a)
						pos = at:Lerp(at - side * 18, a * a)
					end)
					S.fade(van, 1.4)
				end },
			}
			for n = 1, 7 do
				steps[#steps + 1] = { 1 + n, function()
					care(n)
				end }
			end
			S.seq(steps)
		end,
	}
end
