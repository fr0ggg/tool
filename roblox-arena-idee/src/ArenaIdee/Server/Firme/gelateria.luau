-- GELATERIA (stella H, aura): l'ondata gelata resta. In piu' dietro di te compaiono tre vaschette di gelato
-- e una paletta lancia una pallina alla volta sul nemico ("FRAGOLA!", "MENTA!", "CREMA!"): ogni pallina che
-- lo prende lo rallenta e gli resta IN TESTA, una sopra l'altra, come una torre traballante. Alla fine dal
-- cielo cade la ciliegina (cerchio rosso): "CON LA CILIEGINA!" e la torre esplode congelandolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NAMES = { "FRAGOLA!", "MENTA!", "CREMA!" }
	local DEF = { Color3.fromRGB(255, 160, 190), Color3.fromRGB(150, 235, 190), Color3.fromRGB(250, 235, 180) }
	local CHERRY = Color3.fromRGB(220, 20, 40)

	local function scoops(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local d = S.dir(u, ps.aim)
		local side = d:Cross(UP).Unit
		local back = S.ground(G.pos(u) - d * 2.5)
		local tower = {}
		local holder
		local done = false
		S.loop(function(dt, t)
			if done then
				return false
			end
			for j = 1, #tower do
				local b = tower[j]
				if b.Parent and holder and holder.alive then
					local sway = math.sin(t * 5 + j) * 0.25 * j
					b.CFrame = CFrame.new(G.pos(holder) + UP * (2.6 + j * 1.4) + side * sway)
				end
			end
			return t < 3.2
		end, 3.3)
		for i = 1, 3 do
			local col = item.colors[i] or DEF[i]
			local tub = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2, 2), color = col, life = 2.4, cf = CFrame.new(back + side * ((i - 2) * 2.2) + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2) })
			S.seq({ { 0.1 + (i - 1) * 0.55, function()
				if not (u.alive and tub.Parent) then
					return
				end
				local e = S.enemy(u, 60)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				S.warn(P, 3.5, 0.6, col)
				S.say(tub, NAMES[i], col, 0.6)
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = col, life = 3.4 })
				S.fly(ball, tub.Position + UP * 1.5, P + UP * 1, 0.6, 7, function()
					if not ball.Parent then
						return
					end
					S.show("props", P + UP, { mode = "ball", c = col, n = 5, r = 3, size = 0.4 })
					local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 4, slow = 1.5 + i, fx = item.fx, bag = bag })
					if list and list[1] then
						holder = holder or list[1].u
						tower[#tower + 1] = ball
						ball.Size = Vector3.new(1.4, 1.2, 1.4)
						S.show("label", P + UP * 6, { tx = "PLOF!", c = col, size = 0.6 + i * 0.15 })
					else
						S.fade(ball, 0.6)
					end
				end, 1)
			end } })
		end
		S.seq({
			{ 1.75, function()
				if not u.alive then
					return
				end
				local e = holder or S.enemy(u, 60)
				if not (e and e.alive) then
					return
				end
				local P = S.ground(G.pos(e))
				S.warn(P, 4.5, 0.65, CHERRY)
				local cherry = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = CHERRY, life = 1.2 })
				S.say(cherry, "E ORA...", CHERRY, 0.5)
				S.anim(0.65, function(a)
					if cherry.Parent then
						cherry.CFrame = CFrame.new(P + UP * (24 * (1 - a * a) + 2))
					end
				end, function()
					S.remove(cherry)
					done = true
					S.show("label", P + UP * 8, { tx = "CON LA CILIEGINA!", c = CHERRY, size = 1.2 })
					S.show("props", P + UP * 3, { mode = "ball", c = DEF[1], c2 = DEF[2], n = 12, r = 6, size = 0.5 })
					S.fx("nova", { c = G.fxColor(item.fx, Color3.fromRGB(190, 240, 255)), pos = P, r = 5 })
					S.hit(u, P, 4.5, 9 * k, { knock = 22, up = 14, freeze = 1, fx = item.fx, bag = bag })
					for j = 1, #tower do
						local b = tower[j]
						if b.Parent then
							local a = j * 2.1
							S.fly(b, b.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5), 0.4, 3, function()
								S.fade(b, 0.4)
							end)
						end
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			scoops(ps, item)
		end,
	}
end
