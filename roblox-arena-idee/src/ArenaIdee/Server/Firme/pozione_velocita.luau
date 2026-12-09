-- POZIONE DI VELOCITA' (stella H, potere): una sorsata e corri come il vento, come sempre. In piu' dalla
-- boccetta schizza una scintilla gialla che va dal nemico e gli disegna attorno una pista ad anello:
-- "3... 2... 1... VIA!". La scintilla gli fa tre giri velocissimi lasciando una scia di luce e a ogni
-- giro lo colpisce di striscio ("ZIP!"); al traguardo spunta la bandiera a scacchi e "RECORD!" lo sbalza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 225, 60)
	local SKY = Color3.fromRGB(120, 210, 255)

	local function race(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local c2 = item.colors[3] or SKY
		local spark = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), cf = CFrame.new(G.pos(u) + UP * 3), color = c, neon = true, life = 3.6 })
		S.say(u.model, "SLURP! VIA COL VENTO!", c, 0.7)
		local st = {}
		S.seq({
			-- la scintilla va dal nemico: pista e conto alla rovescia
			{ 0.2, function()
				if not (u.alive and spark.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				st.P = P
				S.fly(spark, spark.Position, P + Vector3.new(4, 1.5, 0), 0.4, 4)
				S.warn(P, 5, 1.2, c)
				S.show("ring", P, { c = c2, r = 5 })
				S.show("count", P + UP * 4, { n = 3, tx = "VIA!", c = c, c2 = c2, dur = 0.8 })
			end },
			-- tre giri di pista
			{ 1.0, function()
				if not (u.alive and spark.Parent and st.P) then
					return
				end
				local P = st.P
				local lap, trail = 0, 0
				S.loop(function(dt, t)
					if not (u.alive and spark.Parent) then
						return false
					end
					local ang = t * math.pi * 6
					spark.CFrame = CFrame.new(P + Vector3.new(math.cos(ang) * 4, 1.5, math.sin(ang) * 4))
					if t > trail then
						trail = t + 0.1
						local s = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), cf = spark.CFrame, color = c2, neon = true, life = 0.5 })
						S.fade(s, 0.45)
					end
					local n = math.floor(t * 3)
					if n > lap and n <= 3 then
						lap = n
						S.show("label", P + UP * 5, { tx = (n == 3) and "ULTIMO GIRO!" or "ZIP!", c = c, size = 0.8 })
						S.hit(u, P, 4.5, 3 * k, { knock = 4, fx = item.fx, bag = bag })
						if n < 3 then
							S.warn(P, 5, 0.75, c)
						end
					end
					return t < 1.1
				end, 1.2)
			end },
			-- traguardo
			{ 2.25, function()
				if not (u.alive and st.P) then
					return
				end
				local P = st.P
				S.remove(spark)
				local side = Vector3.new(1, 0, 0)
				local pole = S.part({ size = Vector3.new(0.3, 5, 0.3), color = Color3.fromRGB(80, 80, 80), cf = CFrame.new(P + side * 5 + UP * 2.5), life = 1.4 })
				for i = 0, 3 do
					local x, y = i % 2, math.floor(i / 2)
					local col = ((x + y) % 2 == 0) and Color3.new(0.05, 0.05, 0.05) or Color3.new(1, 1, 1)
					local sq = S.part({ size = Vector3.new(1, 1, 0.15), color = col, cf = CFrame.new(P + side * (5.65 + x) + UP * (4.5 - y)), life = 1.4 })
					S.fade(sq, 1.3)
				end
				S.fade(pole, 1.3)
				S.show("label", P + UP * 6, { tx = "RECORD!", c = c, size = 1.3 })
				S.show("confetti", P + UP * 4, { c = c, c2 = c2, n = 20 })
				S.hit(u, P, 5, 6 * k, { knock = 40, up = 10, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			race(ps, item)
		end,
	}
end
