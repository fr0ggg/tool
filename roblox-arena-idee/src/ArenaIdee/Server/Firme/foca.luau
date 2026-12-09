-- FOCA (stella D, arma): i palloni normali restano. Ogni quinto tiro e' il NUMERO DEL CIRCO: sopra di te
-- due pinne applaudono "OUH OUH!", un pallone a spicchi palleggia tre volte e parte con un pallonetto
-- altissimo (cerchio sul nemico). Se lo prende in testa resta stordito a fare la foca ammaestrata: il
-- pallone gli gira in equilibrio sulla testa con il conto alla rovescia, poi "POP!" e coriandoli.
-- Finale: un pesciolino piove dal cielo come premio e la foca ringrazia "OUH OUH! CHE PREMIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BALL1 = Color3.fromRGB(255, 70, 70)
	local BALL2 = Color3.fromRGB(255, 255, 255)
	local FISH = Color3.fromRGB(255, 160, 50)

	local function circus(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BALL1)
		local aimAt = (ps.aim and ps.aim.pos) or S.front(u, 20)
		local t = G.nearestEnemy(u.team, aimAt, 18) or S.enemy(u, 40)
		if not t then
			return
		end
		local side = Vector3.new(-S.dir(u, ps.aim).Z, 0, S.dir(u, ps.aim).X)
		local grey = item.colors[1] or Color3.fromRGB(130, 130, 140)
		-- le pinne che applaudono sopra la testa
		local fins = {}
		for i = 1, 2 do
			fins[i] = S.part({ size = Vector3.new(0.4, 1.6, 0.9), color = grey, life = 1 })
		end
		S.anim(0.9, function(a)
			if not u.alive then
				return
			end
			local gap = 0.25 + math.abs(math.sin(a * math.pi * 4)) * 1.1
			local head = G.pos(u) + UP * 4.5
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				if fins[i].Parent then
					fins[i].CFrame = CFrame.lookAt(head + side * s * gap, head + side * s * gap + S.dir(u)) * CFrame.Angles(0, 0, s * 0.4)
				end
			end
		end)
		S.say(u.model, "OUH OUH!", Color3.new(1, 1, 1), 1)
		-- il pallone palleggia
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = c, life = 4.5 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.9, 1.9), color = BALL2, life = 4.5 })
		local function put(p, spin)
			if ball.Parent then
				ball.CFrame = CFrame.new(p)
				band.CFrame = CFrame.new(p) * CFrame.Angles(spin, 0, spin * 0.5)
			end
		end
		S.anim(0.9, function(a)
			if u.alive then
				put(G.pos(u) + UP * (3 + math.abs(math.sin(a * math.pi * 3)) * 3), a * 12)
			end
		end)
		local tp
		S.seq({
			{ 0.9, function()
				if not (u.alive and t.alive) then
					S.remove(ball)
					S.remove(band)
					return
				end
				tp = S.ground(G.pos(t))
				S.warn(tp, 3.5, 0.8, c)
				local from = G.pos(u) + UP * 3
				S.anim(0.8, function(a)
					put(from:Lerp(tp + UP * 5, a) + UP * (16 * 4 * a * (1 - a)), a * 20)
				end)
			end },
			{ 1.7, function()
				if not (tp and u.alive) then
					return
				end
				local n, list = S.hit(u, tp, 3.5, 7 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = w })
				local o = list[1] and list[1].u
				if not o then
					-- mancato: rimbalza per terra e se ne va
					S.fly(ball, tp + UP * 5, S.ground(tp + side * 6), 0.6, 3)
					S.fade(band, 0.6)
					S.say(tp + UP * 3, "BOING", c, 0.6)
					return
				end
				-- in equilibrio sulla testa
				S.show("label", tp + UP * 6, { tx = "IN EQUILIBRIO!", c = c })
				S.show("count", o, { n = 2, tx = "POP!", c = c })
				S.anim(1.5, function(a)
					if o.alive then
						put(G.pos(o) + UP * 4.2, a * 25)
					end
				end, function()
					if not (o.alive and u.alive) then
						return
					end
					S.remove(ball)
					S.remove(band)
					S.show("confetti", G.pos(o) + UP * 4, { c = c, c2 = BALL2, n = 24 })
					S.hitOne(u, o, 5 * k, { knock = 25, bag = w })
				end)
			end },
			-- premio: pesciolino dal cielo e inchino
			{ 3.4, function()
				if not u.alive then
					return
				end
				local fish = S.part({ size = Vector3.new(0.5, 0.7, 1.4), color = FISH, life = 1.4 })
				local p = G.pos(u)
				S.fly(fish, p + UP * 20, p + UP * 3, 0.7, 0, function()
					S.remove(fish)
				end, 2)
				S.say(u.model, "OUH OUH! CHE PREMIO!", FISH, 1.2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 0) % 5 == 0 then
				circus(ps, item, w)
			end
		end,
	}
end
