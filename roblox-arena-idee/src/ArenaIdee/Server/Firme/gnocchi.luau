-- GNOCCHI (stella F, sparo): le palate di gnocchi normali restano. Al primo colpo e poi ogni sesto,
-- "STENDI!": dalla tua mano si srotola a terra un lungo serpentone di pasta fino al nemico. Un coltello
-- gigante ci salta sopra e lo taglia a tocchetti "TAC! TAC! TAC!" (ogni taglio ha il suo cerchietto).
-- Alla fine i tocchetti saltano tutti insieme sul nemico: "GNOCCHI PRONTI!" e lo fanno saltare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(245, 220, 150)
	local STEEL = Color3.fromRGB(200, 205, 215)

	local function knead(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 90))
		local col = item.colors[1] or DOUGH
		local aimP = S.aim(u, ps.aim, 40)
		local e = G.nearestEnemy(u.team, aimP, 18) or S.enemy(u, 40)
		local p0 = G.pos(u)
		local goal = e and G.pos(e) or aimP
		local dir = G.flatDir(p0, goal)
		local len = math.clamp(Vector3.new(goal.X - p0.X, 0, goal.Z - p0.Z).Magnitude, 8, 28)
		local a0 = S.ground(p0 + dir * 2) + UP * 0.6
		local fin = S.ground(p0 + dir * (2 + len)) + UP * 0.6
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		S.say(u.model, "STENDI!", col, 0.8)
		-- il serpentone si srotola (cilindro lungo la direzione)
		local rot = CFrame.Angles(0, math.pi / 2, 0)
		local snake = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.2, 1.2), cf = CFrame.lookAt(a0, a0 + dir) * rot, color = col, life = 2.6 })
		S.anim(0.4, function(a)
			if snake.Parent then
				local l = math.max(0.2, len * S.ease.out(a))
				local mid = a0 + dir * (l / 2)
				snake.Size = Vector3.new(l, 1.2, 1.2)
				snake.CFrame = CFrame.lookAt(mid, mid + dir) * rot
			end
		end)
		-- il coltello: lama e manico
		local blade = S.part({ size = Vector3.new(0.15, 2, 3), color = STEEL, mat = "Metal", life = 2.4 })
		local handle = S.part({ size = Vector3.new(0.4, 0.6, 1.6), color = Color3.fromRGB(110, 70, 40), life = 2.4 })
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local function knife(at, lift)
			local cf = CFrame.lookAt(at + UP * (1.6 + lift), at + UP * (1.6 + lift) + side)
			if blade.Parent then
				blade.CFrame = cf
				handle.CFrame = cf * CFrame.new(0, 0.6, -2.2)
			end
		end
		knife(a0, 4)
		local cuts = { 0.55, 0.7, 0.85, 1 }
		for i = 1, #cuts do
			local at = S.ground(a0 + dir * (len * cuts[i]))
			S.seq({
				{ 0.2 + i * 0.25, function()
					S.warn(at, 2.6, 0.5, c)
					local from = (i == 1) and a0 or S.ground(a0 + dir * (len * cuts[i - 1]))
					S.anim(0.45, function(a)
						knife(from:Lerp(at, a), 4 * math.sin(a * math.pi) + 2.5 * (1 - a))
					end)
				end },
				{ 0.7 + i * 0.25, function()
					knife(at, -0.8)
					if not u.alive then
						return
					end
					S.show("label", at + UP * 4, { tx = "TAC!", c = STEEL, size = 0.5 })
					S.fx("pop", { pos = at + UP, r = 1.5, c = col })
					S.hit(u, at, 2.6, ((i == #cuts) and 5 or 3) * k, { knock = 4, fx = item.fx, bag = w })
				end },
			})
		end
		-- i tocchetti saltano sul nemico
		local target = S.ground(fin)
		S.seq({
			{ 1.8, function()
				S.remove(blade)
				S.remove(handle)
				S.warn(target, 3.5, 0.6, c)
				S.remove(snake)
				for i = 1, 6 do
					local from = S.ground(a0 + dir * (len * (i - 0.5) / 6)) + UP * 0.6
					local g = S.part({ shape = "Ball", size = Vector3.new(1, 0.8, 1), cf = CFrame.new(from), color = col, life = 1.2 })
					S.fly(g, from, target + Vector3.new(math.random(-10, 10) / 10, 1, math.random(-10, 10) / 10), 0.55, 4 + i * 0.4, function()
						S.remove(g)
					end)
				end
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", target + UP * 5, { tx = "GNOCCHI PRONTI!", c = col })
				S.show("props", target + UP, { c = col, n = 8, mode = "ball" })
				S.hit(u, target, 3.5, 4 * k, { knock = 8, up = 10, fx = item.fx, bag = w })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return knead(ps, item, w)
		end,
	}
end
