-- ECTOPLASMA (stella F, arma): gli spruzzi normali restano. Al primo colpo e poi ogni cinque la bava
-- prende forma: un fantasmino di melma verde vola verso il nemico facendo "UUUH..." (sotto di lui un
-- cerchio verde, l'avviso) e gli entra DENTRO. Il nemico diventa verdognolo, sfarfalla e cammina a
-- casaccio (confuso); poi il fantasmino esce dalla sua testa con un "BLEAH!" e schizza melma tutto intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOO = Color3.fromRGB(110, 255, 90)
	local EYE = Color3.fromRGB(20, 30, 20)

	local function ghost(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 40)
		if not foe then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOO)
		local spot = S.ground(G.pos(foe))
		-- il fantasmino: corpo, coda e due occhi
		local parts = {
			{ S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = c, neon = true, transp = 0.3, life = 3 }), CFrame.new() },
			{ S.part({ shape = "Wedge", size = Vector3.new(1.4, 1.2, 1.2), color = c, neon = true, transp = 0.4, life = 3 }), CFrame.new(0, -1.2, 0.3) * CFrame.Angles(math.pi, 0, 0) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = EYE, life = 3 }), CFrame.new(-0.35, 0.2, -0.8) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = EYE, life = 3 }), CFrame.new(0.35, 0.2, -0.8) },
		}
		local function put(cf, transp)
			for i = 1, #parts do
				local p = parts[i][1]
				if p.Parent then
					p.CFrame = cf * parts[i][2]
					if transp then
						p.Transparency = transp
					end
				end
			end
		end
		local from = G.pos(u) + S.dir(u, ps.aim) * 2 + UP * 1.5
		S.warn(spot, 3, 0.7, c)
		S.say(parts[1][1], "UUUH...", c, 0.7)
		S.anim(0.7, function(a)
			local goal = G.pos(foe) + UP * 2
			local p = from:Lerp(goal, a) + UP * math.sin(a * math.pi * 3) * 0.8
			put(CFrame.lookAt(p, goal + UP * 0.01 + (goal - from).Unit))
		end)
		local inside = false
		S.seq({
			{ 0.7, function()
				if not (foe.alive and u.alive) then
					return
				end
				local q = G.pos(foe)
				if Vector3.new(q.X - spot.X, 0, q.Z - spot.Z).Magnitude > 4.5 then
					return
				end
				-- entra dentro: sparisce e il nemico si confonde
				inside = true
				put(CFrame.new(q), 1)
				S.hitOne(u, foe, 4 * k, { knock = 0, fx = item.fx, bag = w })
				S.status(foe, "confuse", 1.6, 1, u)
				S.show("glitch", foe, { c = c, dur = 1.3 })
				S.fx("aura", { c = c, model = foe.model, r = 3, time = 1.4 })
				S.show("glyphs", foe, { tx = "?!", c = c, n = 4, mode = "orbit", dur = 1.3 })
			end },
			{ 1.4, function()
				if inside and foe.alive then
					S.warn(S.ground(G.pos(foe)), 4, 0.6, c)
				end
			end },
			{ 2.0, function()
				if not (inside and foe.alive and u.alive) then
					for i = 1, #parts do
						S.fade(parts[i][1], 0.3)
					end
					return
				end
				-- esce dalla testa: BLEAH! e melma tutto attorno
				local q = G.pos(foe)
				local at = S.ground(q)
				S.show("label", q + UP * 5, { tx = "BLEAH!", c = c, size = 1.2 })
				S.hit(u, at, 4, 6 * k, { knock = 20, up = 15, slow = 1.5, fx = item.fx, bag = w })
				S.anim(0.8, function(a)
					put(CFrame.new(q + UP * (2 + a * 6)) * CFrame.Angles(0, a * 8, 0), 0.3 + 0.7 * a)
				end)
				for i = 1, 6 do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 1.2 })
					local ang = i * math.pi / 3
					local to = S.ground(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4)
					S.fly(drop, q + UP * 2, to, 0.45, 2, function()
						S.fx("pop", { pos = to, r = 1, c = c })
						S.remove(drop)
					end)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			ghost(ps, item, w)
		end,
	}
end
