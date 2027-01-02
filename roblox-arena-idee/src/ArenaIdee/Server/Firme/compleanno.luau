-- COMPLEANNO (stella F, potere): la cura e i regali di forza per il gruppo restano. In piu' davanti a
-- te compare una torta a due piani con cinque candeline accese che tremolano: "TANTI AUGURI!". Esprimi
-- un desiderio (sul nemico si accendono cinque cerchi a ventaglio) e poi "FFFUUU!": soffi forte, le
-- fiammelle si staccano dalle candeline e volano come razzetti, scoppiando sui cerchi in fuochi d'artificio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAME = Color3.fromRGB(255, 170, 40)
	local PINK = Color3.fromRGB(255, 150, 200)
	local SKY = Color3.fromRGB(130, 200, 255)

	local function party(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = item.colors
		local foe = S.enemy(u, 40)
		local dir = foe and G.flatDir(G.pos(u), G.pos(foe)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local C = S.ground(G.pos(u) + dir * 3)
		local P = foe and S.ground(G.pos(foe)) or S.ground(C + dir * 14)
		-- la torta a due piani con le candeline
		local low = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3.4, 3.4), cf = CFrame.new(C + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2), color = cols[1] or PINK, life = 2.6 })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.2, 2.2), cf = CFrame.new(C + UP * 1.7) * CFrame.Angles(0, 0, math.pi / 2), color = cols[2] or SKY, life = 2.6 })
		S.fx("spawn", { pos = C, r = 3, c = cols[3] or FLAME })
		local flames = {}
		for i = 1, 5 do
			local a = i * math.pi * 2 / 5
			local base = C + UP * 2.6 + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.75
			S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.2, 0.2), cf = CFrame.new(base) * CFrame.Angles(0, 0, math.pi / 2), color = (i % 2 == 0) and PINK or SKY, life = 2.6 })
			flames[i] = { S.part({ shape = "Ball", size = Vector3.new(0.35, 0.55, 0.35), color = FLAME, neon = true, life = 2.6 }), base + UP * 0.75 }
		end
		local blown = false
		S.loop(function(dt, t)
			if blown or not low.Parent then
				return false
			end
			for i = 1, 5 do
				local f = flames[i]
				if f[1].Parent then
					f[1].CFrame = CFrame.new(f[2] + Vector3.new(math.sin(t * 13 + i) * 0.06, 0, 0))
					f[1].Size = Vector3.new(0.35, 0.5 + math.sin(t * 17 + i) * 0.1, 0.35)
				end
			end
			return true
		end, 3)
		S.say(u.model, "TANTI AUGURI!", cols[3] or FLAME, 1)
		S.show("confetti", C + UP * 3, { c = cols[1], c2 = cols[2], n = 12 })
		-- i cinque cerchi a ventaglio sul nemico (il desiderio)
		local spots = {}
		for i = 1, 5 do
			spots[i] = S.ground(P + side * ((i - 3) * 2.2) + dir * (math.abs(i - 3) * -0.8))
		end
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.say(C + UP * 4, "...UN DESIDERIO...", PINK, 0.7)
				for i = 1, 5 do
					S.warn(spots[i], 2.6, 0.8, FLAME)
				end
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				blown = true
				S.say(u.model, "FFFUUU!", SKY, 0.7)
				S.fx("cone", { from = C + UP * 2, dir = dir, range = 6, c = SKY })
				for i = 1, 5 do
					local f = flames[i]
					S.fly(f[1], f[1].Position, spots[i] + UP * 0.5, 0.4, 5, function()
						S.remove(f[1])
						if not u.alive then
							return
						end
						S.show("firework", spots[i], { c = FLAME, c2 = cols[i % 3 + 1], n = 1 })
						S.hit(u, spots[i], 2.6, 3 * k, { knock = 15, up = 4, fx = item.fx, bag = bag })
					end)
				end
			end },
			{ 1.9, function()
				S.show("smoke", C + UP * 2.5, { c = Color3.fromRGB(200, 200, 200), n = 4 })
				S.fade(low, 0.5)
				S.fade(top, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			party(ps, item)
		end,
	}
end
