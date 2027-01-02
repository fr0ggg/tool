-- PORTA DA CALCIO (stella E, trappola): una porta da calcio cade alle spalle del nemico, girata verso di
-- te, e davanti si accende l'area piccola (cerchio bianco che pulsa). Chi ci resta dentro mezzo secondo
-- viene chiuso in una bolla-pallone e risucchiato in rete: "RETEEE!" con coriandoli. Resta impigliato
-- 1,5 s mentre la rete si gonfia e trema, poi la rete lo rispara fuori come un rinvio ("RINVIO!").
-- Prende al massimo tre "gol".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GRASS = Color3.fromRGB(80, 200, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or WHITE)
			dir = dir or S.dir(u)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 45)
				local gp = t and S.ground(G.pos(t) + G.flatDir(G.pos(u), G.pos(t)) * 5) or S.ground((spot or G.pos(u)) + dir * 10)
				local face = G.flatDir(gp, G.pos(u))
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local goal = S.model(item, { height = 4 })
				S.remove(goal, 9)
				local wob = 0
				S.loop(function(dt, tt)
					if not (S.alive(rec) and goal.Parent) then
						return false
					end
					local drop = math.max(0, 1 - tt / 0.3) * 10
					S.place(goal, S.face(gp + UP * drop, face) * CFrame.Angles(math.sin(tt * 40) * wob, 0, 0))
					return true
				end, 9)
				G.after(0.3, function()
					S.fx("thud", { pos = gp, r = 4 })
					S.say(goal, "PORTA PRONTA!", GRASS, 0.8)
				end, "porta")
				local Z = S.ground(gp + face * 4.5)
				local N = gp - face * 0.6 + UP * 1.6
				local inside, cool, goals = {}, {}, 0
				local nextRing = 0

				local function score(v)
					goals = goals + 1
					cool[v] = G.now() + 3.5
					S.status(v, "glue", 1.6, 1, u)
					local ball = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = WHITE, mat = "Glass", transp = 0.55, cf = CFrame.new(G.pos(v)), life = 2.2 })
					S.ride(v, ball, 1.6)
					S.fly(ball, G.pos(v), N, 0.35, 2, nil, 1)
					S.hitOne(u, v, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					S.show("label", gp + UP * 5, { tx = "RETEEE!", c = c, size = 1.4 })
					S.show("confetti", gp + UP * 3, { c = c, c2 = GRASS, n = 20 })
					wob = 0.06
					G.after(1.6, function()
						wob = 0
						S.unride(v)
						S.remove(ball)
						if not (S.alive(rec) and u.alive and v.alive) then
							return
						end
						S.fx("pop", { pos = N, r = 3, c = c })
						G.knock(v, face * 70 + UP * 40)
						S.hitOne(u, v, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						S.show("label", v, { tx = "RINVIO!", c = GRASS })
					end, "porta")
				end

				S.loop(function(dt, tt)
					if not (S.alive(rec) and u.alive and goal.Parent) or goals >= 3 then
						return false
					end
					if tt >= nextRing then
						nextRing = tt + 1
						S.warn(Z, 4, 1, c)
					end
					if tt < 0.5 then
						return true
					end
					local now = G.now()
					local list = S.targets(u.team, Z, 4)
					local seen = {}
					for i = 1, #list do
						local v = list[i].u
						seen[v] = true
						if not (cool[v] and now < cool[v]) then
							if not inside[v] then
								inside[v] = now
								S.show("label", v, { tx = "?!", c = WHITE })
							elseif now - inside[v] >= 0.5 then
								inside[v] = nil
								score(v)
							end
						end
					end
					for v in pairs(inside) do
						if not seen[v] then
							inside[v] = nil
						end
					end
					return true
				end, 8.5)
			end, "porta")
		end,
	}
end
