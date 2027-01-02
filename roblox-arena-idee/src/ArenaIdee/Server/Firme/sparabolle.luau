-- SPARABOLLE (stella D, arma): spara le sue bollicine come sempre, ma ogni 6 colpi (e al secondo)
-- soffia una BOLLONA arcobaleno lenta e ben visibile (con il cerchio dove sta andando). Se tocca un
-- nemico lo chiude dentro "BLOB!" e se lo porta su in alto mentre lui scalcia; dopo un po' la bolla
-- scoppia "PLOF!" in una pioggia di goccioline colorate e il nemico ricade giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function bigBubble(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) or w.bubbleOn then
			return
		end
		w.bubbleOn = true
		local k = S.mul(item)
		local cols = { item.colors[1] or Color3.fromRGB(255, 150, 200), item.colors[2] or Color3.fromRGB(140, 220, 255), item.colors[3] or Color3.fromRGB(255, 240, 120) }
		local R = 2.4 * math.clamp(item.size or 1, 0.8, 1.5)
		local from = (G.muzzle and G.muzzle(u)) or (G.pos(u) + UP * 1.5)
		if typeof(from) ~= "Vector3" or (from - G.pos(u)).Magnitude > 8 then
			from = G.pos(u) + UP * 1.5
		end
		local aim = S.aim(u, ps.aim, 40)
		local dir = aim - from
		dir = Vector3.new(dir.X, 0, dir.Z)
		if dir.Magnitude < 0.1 then
			dir = S.dir(u, ps.aim)
		end
		dir = dir.Unit
		local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), cf = CFrame.new(from), color = cols[2], mat = "Glass", transp = 0.55, life = 5 })
		local shine = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.new(1, 1, 1), neon = true, life = 5 })
		S.warn(S.ground(from + dir * 14), R + 1, 0.8, cols[1])
		S.say(ball, "BLUB...", cols[1], 0.6)
		local pos = from
		local caught = nil
		local seen = {}
		local tAlive = 0
		local function finish()
			w.bubbleOn = false
			if ball.Parent then
				S.show("confetti", ball.Position, { c = cols[1], c2 = cols[3], n = 16 })
				S.fx("pop", { pos = ball.Position, r = R * 1.5, c = cols[2] })
				S.remove(ball)
			end
			S.remove(shine)
		end
		S.loop(function(dt)
			tAlive = tAlive + dt
			if not (ball.Parent and u.alive) then
				finish()
				return false
			end
			if not caught then
				local nxt = pos + dir * 14 * dt + UP * math.sin(tAlive * 4) * 0.05
				-- dopo 0,5 s di volo lento (si vede arrivare) puo' catturare
				if tAlive > 0.5 then
					local hit = S.sweep(u, pos, nxt, R, 3 * k, { knock = 0, fx = item.fx, bag = w }, seen)
					if hit[1] then
						caught = hit[1]
						tAlive = 0
						S.status(caught, "lift", 1.6, 1, u)
						S.show("label", G.pos(caught) + UP * 4, { tx = "BLOB!", c = cols[2] })
					end
				end
				pos = nxt
				if tAlive > 2.6 then
					finish()
					return false
				end
			else
				if not caught.alive then
					finish()
					return false
				end
				-- sale con il nemico dentro, ondeggiando
				pos = G.pos(caught) + UP * (0.5 + math.min(tAlive, 1.6) * 0.4) + Vector3.new(math.sin(tAlive * 7) * 0.3, 0, 0)
				if tAlive >= 1.6 then
					S.show("label", pos + UP * 3, { tx = "PLOF!", c = cols[3] })
					S.hitOne(u, caught, 8 * k, { knock = 5, fx = item.fx, bag = w })
					finish()
					return false
				end
			end
			ball.CFrame = CFrame.new(pos)
			shine.CFrame = CFrame.new(pos + Vector3.new(-R * 0.45, R * 0.5, -R * 0.3))
			ball.Color = cols[1 + math.floor(tAlive * 3) % 3]
			return true
		end, 5)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			local n = w.n or 1
			if n == 2 or n % 6 == 0 then
				bigBubble(ps, item, w)
			end
		end,
	}
end
