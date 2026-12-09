-- SCETTRO (stella H, raggio): il raggio dorato normale resta. Al primo colpo e poi ogni 4 la sfera in
-- cima allo scettro si stacca e sale sopra il nemico come un piccolo sole. A terra si stendono sei raggi
-- di luce pallida a raggiera che girano piano (con il cerchio d'avviso)... poi diventano bianchi e
-- accecanti e fanno un giro velocissimo: "LUCE REALE!", chi e' dentro resta abbagliato. Alla fine la
-- sfera cade giu' con un "DONG!" e rimbalza indietro fino allo scettro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 80)
	local WHITE = Color3.fromRGB(255, 250, 225)

	local function sun(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 50)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 16, ps.aim)
		local R = 7 * math.clamp(item.size or 1, 0.8, 1.4)
		local orb = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = item.colors[2] or c, neon = true, life = 3.2 })
		local spokes = {}
		for i = 1, 6 do
			spokes[i] = S.part({ size = Vector3.new(0.6, 0.12, R), color = c, neon = true, transp = 0.75, life = 3 })
		end
		local from = G.pos(u) + UP * 3
		local top = P + UP * 8
		S.say(u.model, "LUCE!", c, 0.7)
		S.warn(P, R, 1.2, c)
		local ang, phase = 0, "slow"
		S.loop(function(dt, t)
			if not orb.Parent then
				return false
			end
			if t < 0.45 then
				orb.CFrame = CFrame.new(from:Lerp(top, S.ease.out(t / 0.45)))
			elseif phase ~= "drop" then
				orb.CFrame = CFrame.new(top + UP * math.sin(t * 6) * 0.3)
			end
			ang = ang + dt * (phase == "fast" and 16 or 1.5)
			for i = 1, 6 do
				local s = spokes[i]
				if s.Parent then
					local a = ang + i * math.pi / 3
					local dir = Vector3.new(math.cos(a), 0, math.sin(a))
					s.CFrame = S.face(P + UP * 0.15 + dir * R / 2, dir)
				end
			end
			if phase == "slow" and t >= 1.2 then
				phase = "fast"
				for i = 1, 6 do
					spokes[i].Transparency = 0
					spokes[i].Color = WHITE
				end
				if u.alive then
					S.show("label", P + UP * 6, { tx = "LUCE REALE!", c = c, size = 1.2 })
					S.show("flash", P, { c = WHITE, r = R })
					S.hit(u, P, R, 10 * k, { knock = 15, stun = 0.8, fx = item.fx, bag = w })
				end
			elseif phase == "fast" and t >= 1.8 then
				phase = "drop"
				for i = 1, 6 do
					S.fade(spokes[i], 0.3)
				end
				S.warn(P, 3, 0.5, WHITE)
				S.anim(0.5, function(a)
					if orb.Parent then
						orb.CFrame = CFrame.new(top:Lerp(P + UP * 0.8, a * a))
					end
				end, function()
					if not u.alive then
						return
					end
					S.say(P + UP * 2, "DONG!", c, 0.6)
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 3, 4 * k, { knock = 25, up = 20, fx = item.fx, bag = w })
					S.fly(orb, orb.Position, G.pos(u) + UP * 3, 0.5, 5, function()
						S.remove(orb)
					end)
				end)
			end
			return phase ~= "drop"
		end, 3)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 4 == 1 then
				sun(ps, item, w)
			end
		end,
	}
end
