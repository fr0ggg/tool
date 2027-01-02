-- ZUCCA ESPLOSIVA (stella E, bomba): la zucca intagliata rotola verso il nemico ridacchiando "IH IH IH!"
-- e la candela dentro le accende gli occhi sempre di piu': gialli, arancioni... ROSSI (cerchio
-- d'avviso). Scoppia in un BOOM di fuoco e i semi schizzano fuori come palline da flipper: ognuno
-- rimbalza tre volte in punti gia' segnati a terra, "DING! DING! DING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 20)
	local CANDLE = Color3.fromRGB(255, 230, 90)
	local RED = Color3.fromRGB(255, 40, 30)
	local SEED = Color3.fromRGB(250, 240, 200)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local H = 2.4 * math.clamp(item.size or 1, 0.7, 1.6)
		local pumpkin = S.model(item, { height = H })
		local pos, face, roll = S.ground(spot), dir, 0
		S.place(pumpkin, S.face(pos, face))
		S.remove(pumpkin, 2.2)
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(H * 0.2, H * 0.2, H * 0.2), color = CANDLE, neon = true, life = 2.2 })
		end
		local heat = 0
		S.loop(function(dt)
			if not pumpkin.Parent then
				return false
			end
			local cf = S.face(pos, face) * CFrame.Angles(0, math.sin(roll) * 0.3, 0)
			S.place(pumpkin, cf)
			local side = Vector3.new(-face.Z, 0, face.X)
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				eyes[i].CFrame = CFrame.new(pos + UP * (H * 0.6) + face * (H * 0.45) + side * (sg * H * 0.18))
				eyes[i].Color = heat < 0.5 and CANDLE:Lerp(ORANGE, heat * 2) or ORANGE:Lerp(RED, (heat - 0.5) * 2)
			end
			return true
		end, 2.3)
		S.say(pumpkin, "IH IH IH!", c, 1)
		local goal = pos
		S.seq({
			{ 0.2, function()
				local t = u.alive and S.enemy(u, 40)
				goal = S.ground(t and G.pos(t) or (spot + dir * 10))
				if (goal - pos).Magnitude > 1 then
					face = G.flatDir(pos, goal)
				end
				local from = pos
				S.anim(0.9, function(a)
					pos = S.ground(from:Lerp(goal, a))
					roll = roll + 0.4
					heat = a * 0.6
				end)
			end },
			{ 1.1, function()
				S.warn(goal, 4.5, 0.75, RED)
				S.say(pumpkin, "IH IH... !!", RED, 0.7)
				S.anim(0.75, function(a)
					heat = 0.6 + 0.4 * a
				end)
			end },
			{ 1.85, function()
				S.remove(pumpkin)
				for i = 1, 2 do
					S.remove(eyes[i])
				end
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.boom(u, goal + UP, 4.5, 10 * k, { knock = 40, up = 15, fx = item.fx, bag = rec, c = c })
				S.show("props", goal + UP * 1.5, { mode = "wedge", c = ORANGE, c2 = Color3.fromRGB(40, 110, 40), n = 10, r = 5 })
				-- i semi flipper: punti di rimbalzo decisi e segnati subito
				local n = math.clamp(3 + (item.count or 1), 4, 7)
				for s = 1, n do
					local a = s * math.pi * 2 / n + math.random() * 0.5
					local d = Vector3.new(math.cos(a), 0, math.sin(a))
					local pts, p = {}, goal
					for b = 1, 3 do
						p = S.ground(p + d * (4 + b))
						pts[b] = p
						S.warn(p, 1.8, 0.55 + (b - 1) * 0.25, SEED)
						d = Vector3.new(-d.Z, 0, d.X) * ((b % 2 == 0) and 1 or -1)
					end
					local seed = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.35, 0.6), color = SEED, life = 2 })
					local function hop(b, from)
						if b > 3 or not (u.alive and S.alive(rec)) then
							S.remove(seed)
							return
						end
						S.fly(seed, from, pts[b] + UP * 0.3, 0.25, 2, function()
							S.hit(u, pts[b], 1.8, 2 * k, { knock = 14, fx = item.fx, bag = rec })
							if s == 1 then
								S.show("label", pts[b] + UP * 2, { tx = "DING!", c = SEED, size = 0.6 })
							end
							hop(b + 1, pts[b] + UP * 0.3)
						end)
					end
					seed.CFrame = CFrame.new(goal + UP)
					G.after(0.3, function()
						hop(1, goal + UP)
					end, "semi")
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 4
			rec.expires = G.now() + 4
			run(rec, spot, dir or S.dir(u))
		end,
	}
end
