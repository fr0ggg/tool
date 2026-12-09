-- COPERTA (stella E, potere): prima di diventare un fantasma ti infili sotto la coperta e diventi un fagotto
-- col nodo in cima che rotola dietro a te: sei lento ma i colpi quasi non ti fanno niente ("CALDUCCIO...").
-- Poi il fagotto trema, davanti a te si accende il cerchio e... "BU!": la coperta vola via e chi ti stava
-- davanti si spaventa ("AAAH!"), indietreggia di corsa e resta lento. Dopo resti fantasma come sempre.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(150, 200, 255)
	local WHITE = Color3.fromRGB(245, 245, 250)

	local function bundle(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or WHITE
		local c2 = G.fxColor(item.fx, item.colors[2] or SKY)
		local DUR = 2.2
		local R = 2.6 * math.clamp(item.size or 1, 0.8, 1.3)
		local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 1.8, R * 2), color = c, mat = "Fabric", life = DUR + 1 })
		local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 1.9, R * 1.9), color = c2, mat = "Fabric", life = DUR + 1 })
		local knot = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c2, mat = "Fabric", life = DUR + 1 })
		-- fagotto: lento ma corazzato
		G.buff(u, "speed", 0.7, DUR)
		G.buff(u, "armor", 0.75, DUR)
		S.say(u.model, "CALDUCCIO...", c2, 1)
		S.show("glyphs", u, { tx = "z", c = c2, n = 4, mode = "rise", dur = 1.4 })
		local roll, last, shake = 0, G.pos(u), 0
		S.loop(function(dt, t)
			if not (u.alive and u.root and ball.Parent) or t > DUR then
				return false
			end
			local p = G.pos(u)
			roll = roll + (Vector3.new(p.X - last.X, 0, p.Z - last.Z)).Magnitude / R
			last = p
			local wob = math.sin(t * 40) * shake
			local cf = S.face(p - UP * 0.6, u.root.CFrame.LookVector) * CFrame.Angles(0, 0, wob)
			ball.CFrame = cf * CFrame.Angles(-roll, 0, 0)
			stripe.CFrame = cf * CFrame.Angles(-roll, 0, 0)
			knot.CFrame = cf * CFrame.new(0, R * 0.95, 0)
			return true
		end, DUR + 0.2)
		local dir, front
		S.seq({
			{ 1.4, function()
				if not (u.alive and u.root) then
					return
				end
				-- il fagotto trema: avviso davanti, fermo per 0,8 s
				shake = 0.25
				dir = S.dir(u, ps.aim)
				front = S.ground(G.pos(u) + dir * 7)
				S.warn(front, 7.5, 0.8, c2)
				S.say(u.model, "...", c2, 0.6)
			end },
			{ DUR, function()
				if not (front and u.alive and u.root) then
					S.remove(ball)
					S.remove(stripe)
					S.remove(knot)
					return
				end
				-- BU! la coperta vola via
				local top = ball.Position + UP * 8 - dir * 3
				S.fly(ball, ball.Position, top, 0.5, 2, nil, 1)
				S.fade(ball, 0.6)
				S.remove(stripe)
				S.remove(knot)
				S.show("label", G.pos(u) + UP * 4, { tx = "BU!", c = WHITE, size = 1.6 })
				S.show("shake", u, { r = 14, size = 0.6 })
				local _, list = S.hit(u, front, 7.5, 6 * k, { knock = 75, up = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					local e = list[i].u
					S.status(e, "slow", 1.6, 0.5, u)
					S.say(G.pos(e) + UP * 3, "AAAH!", c2, 0.9)
					S.show("glyphs", e, { tx = "!", c = WHITE, n = 3, mode = "burst", dur = 0.8 })
				end
				-- poi torni il fantasma veloce di sempre
				G.buff(u, "speed", 1.3, 5)
				G.buff(u, "armor", 0.6, 5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bundle(ps, item)
		end,
	}
end
