-- GALLINA (stella B): va nel panico, sbatte le ali e corre in tondo chiocciando "CO-CO-COOO!",
-- deponendo uova a raffica. Ogni uovo traballa e si schiude: ne esce un pulcino che corre a beccare
-- i piedi del nemico (cerchietto giallo prima di ogni beccata, "PIO!"). L'ultimo uovo e' d'oro:
-- la gallina lo calcia sul nemico (cerchio dorato) ed esplode in coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHICK = Color3.fromRGB(255, 225, 70)
	local BEAK = Color3.fromRGB(255, 140, 30)
	local EGG = Color3.fromRGB(250, 245, 230)
	local GOLD = Color3.fromRGB(255, 200, 40)

	-- i pulcini (un solo ciclo per tutti quelli di una covata)
	local function chicks(me, rec, list)
		local k = S.mul(rec.item)
		S.loop(function(dt, tt)
			local any = false
			for i = 1, #list do
				local ch = list[i]
				if ch.body.Parent then
					if tt >= 3.6 or not S.alive(rec) then
						S.fx("poof", { pos = ch.body.Position, r = 1, c = CHICK })
						S.remove(ch.body)
						S.remove(ch.beak)
					else
						any = true
						local p = ch.body.Position
						local e = G.nearestEnemy(me.team, p, 25)
						local face = ch.face
						if e and not ch.pecking then
							local ep = G.pos(e)
							local d = Vector3.new(ep.X - p.X, 0, ep.Z - p.Z)
							if d.Magnitude > 2 then
								face = d.Unit
								p = p + face * math.min(d.Magnitude - 1.5, 15 * dt)
							elseif ch.pecks < 2 and tt >= ch.next then
								-- beccata: avviso 0,5 s
								ch.pecking = true
								local at = S.ground(ep)
								S.warn(at, 1.8, 0.5, CHICK)
								S.seq({
									{ 0.5, function()
										ch.pecking = false
										ch.pecks = ch.pecks + 1
										ch.next = tt + 0.9
										if e.alive and ch.body.Parent and S.alive(rec) then
											local q = G.pos(e)
											if Vector3.new(q.X - at.X, 0, q.Z - at.Z).Magnitude < 2.6 then
												S.hitOne(me, e, 2 * k, { knock = 4, bag = rec })
												S.say(ch.body, "PIO!", CHICK, 0.5)
											end
										end
									end },
								})
							end
						end
						ch.face = face
						local g = S.ground(p)
						local hop = math.abs(math.sin(tt * 14 + i)) * 0.5
						local cf = S.face(g + UP * (0.5 + hop), face)
						if ch.pecking then
							cf = cf * CFrame.Angles(math.rad(-35), 0, 0)
						end
						ch.body.CFrame = cf
						ch.beak.CFrame = cf * CFrame.new(0, 0, -0.55)
					end
				end
			end
			return any
		end, 5)
	end

	local function panic(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		S.hold(me, 3.2)
		local center = me.pos
		S.say(model, "CO-CO-COOO!", Color3.new(1, 1, 1), 1.4)
		-- sbatte le ali
		for i = 0, 7 do
			S.seq({
				{ i * 0.18, function()
					if model.Parent then
						local up = (i % 2 == 0) and 60 or -10
						S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(up)), 0.12)
						S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-up)), 0.12)
					end
				end },
			})
		end
		-- corre in tondo
		S.anim(1.6, function(a)
			if me.alive then
				local ang = a * math.pi * 4
				me.pos = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.5)
				me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			end
		end, function()
			if model.Parent then
				S.pose(model, "WingL", CFrame.new(), 0.2)
				S.pose(model, "WingR", CFrame.new(), 0.2)
			end
		end)
		local brood = {}
		for i = 1, 3 do
			S.seq({
				{ 0.25 + i * 0.35, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local at = S.ground(me.pos)
					local egg = S.part({ size = Vector3.new(0.9, 1.2, 0.9), shape = "Ball", color = EGG, pos = at + UP * 0.6, life = 2 })
					S.anim(0.8, function(a)
						if egg.Parent then
							egg.CFrame = CFrame.new(at + UP * 0.6) * CFrame.Angles(0, 0, math.sin(a * 30) * 0.35 * a)
						end
					end, function()
						if not (egg.Parent and S.alive(rec)) then
							S.remove(egg)
							return
						end
						S.fx("pop", { pos = at + UP * 0.6, r = 1.2, c = EGG })
						S.remove(egg)
						local ch = {
							body = S.part({ size = Vector3.new(1, 1, 1), shape = "Ball", color = CHICK, pos = at + UP * 0.5, life = 5 }),
							beak = S.part({ size = Vector3.new(0.3, 0.3, 0.4), color = BEAK, life = 5 }),
							face = me.facing or Vector3.new(0, 0, -1),
							pecks = 0,
							next = 0,
						}
						S.say(ch.body, "PIO PIO!", CHICK, 0.6)
						brood[#brood + 1] = ch
						if #brood == 1 then
							chicks(me, rec, brood)
						end
					end)
				end },
			})
		end
		-- l'ultimo uovo e' d'oro: calcio sul nemico ed esplosione di coriandoli
		S.seq({
			{ 1.75, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				local from = me.pos + UP * 0.8
				local land = S.ground(G.pos(t))
				local gold = S.part({ size = Vector3.new(1.2, 1.6, 1.2), shape = "Ball", color = GOLD, neon = true, pos = from, life = 2 })
				S.say(model, "TIENI!", GOLD, 0.7)
				S.warn(land, 5, 0.8, GOLD)
				S.fly(gold, from, land + UP * 0.8, 0.8, 7, function()
					S.remove(gold)
					if not S.alive(rec) then
						return
					end
					S.show("confetti", land + UP * 2, { c = GOLD, c2 = Color3.fromRGB(255, 80, 160), n = 30 })
					S.fx("pop", { pos = land, r = 5, c = GOLD })
					S.hit(me, land, 5, 8 * k, { knock = 40, fx = item.fx, bag = rec })
					S.show("label", land + UP * 4, { tx = "TA-DAAA!", c = GOLD })
				end, 2)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 28,
				pause = 3,
				fn = function(me, t)
					return panic(me, t, rec)
				end,
			}
		end,
	}
end
