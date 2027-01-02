-- MECH (stella B, potere): sali nel mech e il portellone ti si chiude sopra con un "KLANG!", sul visore
-- compare "SISTEMI ONLINE". Diventi la forma robot (la trasformazione normale) e intanto:
--  - i tuoi passi pesanti fanno tremare il terreno (polvere e scossa, senza danni);
--  - SBARRAMENTO: due lanciamissili sulle spalle sparano quattro missili che cadono uno dopo l'altro su
--    una fila di cerchi rossi che "cammina" dal tuo davanti fino oltre il nemico;
--  - PUGNO A RAZZO: una linea gialla e un mirino, poi il pugno parte, colpisce e torna indietro sulla catena.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local RED = Color3.fromRGB(255, 60, 50)
	local CYAN = Color3.fromRGB(80, 220, 255)
	local FLAME = Color3.fromRGB(255, 160, 60)

	local function okU(u)
		return u and u.alive and u.root and u.model and u.model.Parent
	end

	-- portellone che cala sopra il giocatore
	local function hatch(u, item)
		local top = u.root.Position + UP * 6
		local lid = S.part({ size = Vector3.new(3.2, 0.5, 3.2), color = item.colors[1] or STEEL, mat = "DiamondPlate", life = 1.6 })
		local glass = S.part({ size = Vector3.new(2.2, 0.8, 0.2), color = CYAN, neon = true, transp = 0.3, life = 1.6 })
		S.anim(0.4, function(a)
			if not okU(u) then
				return
			end
			local p = u.root.Position + UP * (6 - 3.2 * S.ease.bounce(a))
			lid.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 3, 0)
			glass.CFrame = u.root.CFrame * CFrame.new(0, 1.4, -1.3)
		end, function()
			S.say(u.model, "KLANG!", STEEL, 0.7)
			S.fx("thud", { pos = S.ground(u.root and u.root.Position or top), r = 4 })
			S.fade(lid, 0.6)
			S.fade(glass, 0.6)
		end)
	end

	-- sbarramento: 4 missili su cerchi in fila dal tuo davanti fino oltre il nemico
	local function barrage(u, item, bag)
		if not okU(u) then
			return
		end
		local k = S.mul(item)
		local me = u.root.Position
		local e = S.enemy(u, 45)
		local goal = e and G.pos(e) or (me + S.dir(u) * 20)
		local d = G.flatDir(me, goal)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local dist = math.clamp((Vector3.new(goal.X, me.Y, goal.Z) - me).Magnitude, 8, 36)
		S.say(u.model, "SBARRAMENTO!", RED, 0.9)
		for i = 1, 4 do
			local land = S.ground(me + d * (dist * (0.35 + i * 0.22)))
			local delay = (i - 1) * 0.22
			G.after(delay, function()
				if not okU(u) then
					return
				end
				S.warn(land, 4.5, 0.85, RED)
				-- il missile parte dalla spalla (alterna destra e sinistra), sale e ricade
				local sx = (i % 2 == 0) and 1 or -1
				local from = u.root.CFrame * Vector3.new(sx * 1.4, 2.6, 0.4)
				local m = S.part({ size = Vector3.new(0.4, 0.4, 1.6), color = Color3.fromRGB(235, 235, 235), mat = "Metal", life = 2 })
				local tail = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = FLAME, neon = true, life = 2 })
				S.fx("muzzle", { pos = from, c = FLAME })
				local apex = from:Lerp(land, 0.4) + UP * 14
				local prev = from
				S.anim(0.85, function(a)
					if not m.Parent then
						return
					end
					local q1 = from:Lerp(apex, a)
					local q2 = apex:Lerp(land, a)
					local p = q1:Lerp(q2, a)
					if (p - prev).Magnitude > 0.01 then
						m.CFrame = CFrame.lookAt(p, p + (p - prev))
						tail.CFrame = CFrame.new(p - (p - prev).Unit * 1)
					end
					prev = p
				end, function()
					S.remove(m)
					S.remove(tail)
					S.fx("boom", { pos = land, r = 4.5, c = RED })
					S.hit(u, land + UP * 1.5, 4.5, 6 * k, { knock = 35, up = 15, fx = item.fx, bag = bag })
				end)
			end, "mech missile")
		end
	end

	-- pugno a razzo: linea e mirino, parte, colpisce e torna sulla catena
	local function rocketFist(u, item, bag)
		if not okU(u) then
			return
		end
		local k = S.mul(item)
		local e = S.enemy(u, 35)
		local from = u.root.CFrame * Vector3.new(1.3, 0.8, -1)
		local goal = e and G.pos(e) or (from + S.dir(u) * 20)
		local d = goal - from
		if d.Magnitude < 0.5 then
			return
		end
		local to = from + d.Unit * math.min(30, d.Magnitude + 3)
		S.say(u.model, "PUGNO A RAZZO!", FLAME, 0.9)
		S.fx("line", { from = from, to = to, c = Color3.fromRGB(255, 220, 60), w = 0.25 })
		S.warn(S.ground(goal), 3, 0.6, Color3.fromRGB(255, 220, 60))
		local fist = S.part({ size = Vector3.new(1.4, 1.4, 1.8), color = item.colors[2] or RED, mat = "Metal", life = 3.5 })
		local jet = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = FLAME, neon = true, transp = 1, life = 3.5 })
		local chain = S.part({ size = Vector3.new(0.18, 0.18, 0.2), color = STEEL, mat = "Metal", transp = 1, life = 3.5 })
		local function put(p, dd)
			if not (fist.Parent and okU(u)) then
				return
			end
			fist.CFrame = CFrame.lookAt(p, p + dd)
			jet.CFrame = CFrame.new(p - dd.Unit * 1.2)
			local base = u.root.CFrame * Vector3.new(1.3, 0.8, -1)
			local cd = p - base
			chain.Size = Vector3.new(0.18, 0.18, math.max(0.2, cd.Magnitude))
			if cd.Magnitude > 0.05 then
				chain.CFrame = CFrame.lookAt(base + cd * 0.5, p)
			end
		end
		put(from, d)
		S.seq({
			{ 0.6, function()
				if not okU(u) then
					S.remove(fist)
					S.remove(jet)
					S.remove(chain)
					return
				end
				jet.Transparency = 0.1
				chain.Transparency = 0
				local seen = {}
				local start = u.root.CFrame * Vector3.new(1.3, 0.8, -1)
				local last = start
				S.anim(0.35, function(a)
					local p = start:Lerp(to, a)
					put(p, to - start)
					local hits = S.sweep(u, last, p, 1.8, 14 * k, { knock = 70, up = 10, fx = item.fx, bag = bag }, seen)
					for i = 1, #hits do
						S.show("label", hits[i], { tx = "KA-POW!", c = FLAME })
						S.fx("hit", { pos = G.pos(hits[i]), c = FLAME })
					end
					last = p
				end, function()
					jet.Transparency = 1
					S.anim(0.4, function(a)
						if okU(u) then
							local home = u.root.CFrame * Vector3.new(1.3, 0.8, -1)
							put(to:Lerp(home, S.ease.inOut(a)), to - home)
						end
					end, function()
						S.remove(fist)
						S.remove(jet)
						S.remove(chain)
						if okU(u) then
							S.say(u.model, "CLAK!", STEEL, 0.5)
						end
					end)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			local u = ps.unit
			if not okU(u) then
				return
			end
			local bag = { item = item }
			hatch(u, item)
			S.show("screen", u, { tx = "SISTEMI_ONLINE", c = CYAN, dur = 1.2 })
			S.title(u, "MECH ATTIVO!", CYAN)
			-- passi pesanti: polvere e scossa quando cammini
			local lastPos = u.root.Position
			local stepAcc = 0
			S.loop(function(dt)
				if not okU(u) then
					return false
				end
				local p = u.root.Position
				local moved = Vector3.new(p.X - lastPos.X, 0, p.Z - lastPos.Z).Magnitude
				lastPos = p
				stepAcc = stepAcc + moved
				if stepAcc > 5 then
					stepAcc = 0
					S.fx("thud", { pos = S.ground(p), r = 3 })
					S.show("shake", p, { r = 14, size = 0.4 })
				end
				return true
			end, 9)
			-- mosse a turno
			S.seq({
				{ 0.8, function()
					barrage(u, item, bag)
				end },
				{ 3.0, function()
					rocketFist(u, item, bag)
				end },
				{ 5.2, function()
					barrage(u, item, bag)
				end },
				{ 7.4, function()
					rocketFist(u, item, bag)
				end },
			})
		end,
	}
end
