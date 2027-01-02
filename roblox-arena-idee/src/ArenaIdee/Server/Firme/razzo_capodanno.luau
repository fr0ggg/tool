-- RAZZO DI CAPODANNO (stella G, arma): i razzetti normali restano. Al primo colpo e poi ogni 4 posi a
-- terra una cassetta con quattro razzi ("CONTO ALLA ROVESCIA!") e sopra il nemico parte il conto "3, 2, 1".
-- I razzi partono uno alla volta fischiando ("FIIIU!"): i primi tre cadono attorno a lui, ognuno sul suo
-- cerchio d'avviso, e l'ultimo, il piu' grosso, gli piomba proprio in testa allo scadere: "AUGURI!", con
-- fuochi d'artificio e coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 50)
	local GOLDC = Color3.fromRGB(255, 200, 60)
	local BLUE = Color3.fromRGB(60, 110, 240)

	local function party(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cols = { item.colors[1] or RED, item.colors[2] or GOLDC, item.colors[3] or BLUE }
		local fxc = G.fxColor(item.fx, cols[2])
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 45), 14) or S.enemy(u, 40)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 16, ps.aim)
		local face = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-face.Z, 0, face.X)
		local base = S.ground(G.pos(u) + side * 2.5)
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		-- la cassetta con i quattro razzi in piedi
		local box = S.part({ size = Vector3.new(2.2, 1, 2.2), cf = S.face(base + UP * 0.5, face), color = Color3.fromRGB(120, 80, 45), mat = "WoodPlanks", life = 3 })
		local rockets = {}
		for i = 1, 4 do
			local big = (i == 4)
			local off = big and Vector3.new() or Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.65
			rockets[i] = S.part({ shape = "Cylinder", size = Vector3.new(big and 2 or 1.3, big and 0.7 or 0.45, big and 0.7 or 0.45), cf = CFrame.new(base + UP * (big and 2 or 1.6) + off) * CFrame.Angles(0, 0, math.pi / 2), color = cols[(i - 1) % 3 + 1], life = 3.2 })
		end
		S.say(box, "CONTO ALLA ROVESCIA!", cols[2], 1)
		S.show("count", P + UP * 3, { n = 3, tx = "AUGURI!", c = cols[1], c2 = cols[2], dur = 2.2 })
		local function launch(i, at, dmg, R)
			local r = rockets[i]
			if not (r and r.Parent and u.alive) then
				return
			end
			S.warn(at, R, 0.8, fxc)
			S.say(r, "FIIIU!", cols[2], 0.6)
			local from = r.Position
			local function pt(a)
				return from:Lerp(at, a) + UP * (16 * 4 * a * (1 - a))
			end
			S.anim(0.8, function(a)
				if r.Parent then
					local p, q = pt(a), pt(math.min(1, a + 0.03))
					if (q - p).Magnitude > 0.01 then
						r.CFrame = CFrame.lookAt(p, q) * CFrame.Angles(0, math.pi / 2, 0)
					end
					if math.random() < 0.4 then
						S.fx("drop", { pos = p, c = cols[2] })
					end
				end
			end, function()
				S.remove(r)
				if not u.alive then
					return
				end
				S.fx("blast", { c = r.Color, pos = at, r = R })
				S.hit(u, at, R, dmg * k, { knock = 15 + R * 3, up = 6, fx = item.fx, bag = w })
				if i == 4 then
					S.show("firework", at, { c = cols[1], c2 = cols[3], n = 5, r = 8 })
					S.show("confetti", at + UP * 4, { c = cols[2], c2 = cols[1], n = 20 })
				end
			end)
		end
		S.seq({
			{ 0.4, function() launch(1, P + side * 3.2, 4, 3) end },
			{ 0.8, function() launch(2, P - side * 3.2, 4, 3) end },
			{ 1.2, function() launch(3, P + face * 3.2, 4, 3) end },
			{ 1.6, function() launch(4, P, 10, 5) end },
			{ 2.6, function() S.fade(box, 0.4) end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return party(ps, item, w)
		end,
	}
end
