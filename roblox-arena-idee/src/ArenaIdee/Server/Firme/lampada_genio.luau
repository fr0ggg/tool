-- LAMPADA MAGICA (stella E, potere): diventi grande come sempre, ma prima strofini la lampada
-- ("SQUIK SQUIK!"): dal beccuccio esce un filo di fumo dorato che disegna attorno a te tre simboli
-- (un pugno rosso, un fulmine azzurro, uno scudo dorato). Girano sempre piu' veloci, poi uno si accende
-- e gli altri si spengono in uno sbuffo: tutti vedono quale desiderio e' uscito.
--  PUGNO: un pugno d'oro gigante cade sul nemico (cerchio d'avviso) "DESIDERIO: FORZA!"
--  FULMINE: corri velocissimo e un lampo dorato attraversa il nemico (corsia segnata)
--  SCUDO: tre piastre d'oro ti girano attorno, poi schizzano verso i nemici vicini
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 70)
	local WISH = {
		{ tx = "FORZA!", c = Color3.fromRGB(255, 80, 70), shape = "Ball" },
		{ tx = "VELOCITA'!", c = Color3.fromRGB(90, 200, 255), shape = "Wedge" },
		{ tx = "SCUDO!", c = Color3.fromRGB(255, 210, 60), shape = "Cylinder" },
	}

	local function rub(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = G.fxColor(item.fx, item.colors[1] or GOLD)
		local lamp = S.model(item, { height = 1.6 })
		S.remove(lamp, 3)
		S.say(u.model, "SQUIK SQUIK!", gold, 0.9)
		S.anim(0.9, function(a)
			if lamp.Parent and u.alive and u.root then
				S.place(lamp, u.root.CFrame * CFrame.new(math.sin(a * 30) * 0.4, 0.5, -2) * CFrame.Angles(0, math.sin(a * 30) * 0.5, 0))
			end
		end)
		local pick = math.random(1, 3)
		local glyphs = {}
		for i = 1, 3 do
			glyphs[i] = S.part({ shape = WISH[i].shape, size = Vector3.new(1.2, 1.2, 1.2), color = WISH[i].c, neon = true, transp = 1, life = 2.4 })
		end
		-- il fumo disegna i simboli che girano sempre piu' veloci
		S.anim(1.4, function(a)
			if not (u.alive and u.root) then
				return
			end
			local c = G.pos(u) + UP * 4
			for i = 1, 3 do
				local g = glyphs[i]
				if g.Parent then
					local ang = i * math.pi * 2 / 3 + a * a * 14
					g.Transparency = 1 - math.min(1, a * 3) * 0.9
					g.CFrame = CFrame.new(c + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.5) * CFrame.Angles(0, ang, 0)
				end
			end
			S.show("sparkle", c, { c = gold, n = 1 })
		end, function()
			for i = 1, 3 do
				if i ~= pick and glyphs[i].Parent then
					S.fx("poof", { pos = glyphs[i].Position, r = 1.5, c = gold })
					S.remove(glyphs[i])
				end
			end
			if not (u.alive and u.root) then
				return
			end
			local w = WISH[pick]
			local chosen = glyphs[pick]
			S.say(u.model, "DESIDERIO: " .. w.tx, w.c, 1.2)
			S.show("label", G.pos(u) + UP * 6, { tx = w.tx, c = w.c })
			if chosen.Parent then
				S.fly(chosen, chosen.Position, G.pos(u) + UP, 0.3, 1, function()
					S.remove(chosen)
				end)
			end
			local e = S.enemy(u, 40)
			if pick == 1 then
				-- un pugno d'oro dal cielo sul nemico
				local at = S.ground(e and G.pos(e) or S.front(u, 12))
				S.warn(at, 5, 0.8, w.c)
				local fist = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = gold, mat = "Metal", life = 2 })
				S.fly(fist, at + UP * 30, at + UP * 2, 0.8, 0, function()
					S.remove(fist, 0.3)
					if not u.alive then
						return
					end
					S.hit(u, at, 5, 11 * k, { knock = 50, up = 25, fx = item.fx, bag = bag })
					S.fx("quake", { pos = at, r = 6 })
					S.show("label", at + UP * 3, { tx = "POW!", c = w.c })
				end)
			elseif pick == 2 then
				-- un lampo d'oro attraverso il nemico
				G.buff(u, "speed", 1.8, 5)
				local from = S.ground(G.pos(u))
				local to = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(from, to)
				to = to + d * 4
				for i = 1, 4 do
					S.warn(from:Lerp(to, i / 4), 2.5, 0.6, w.c)
				end
				G.after(0.6, function()
					if not (u.alive and u.root) then
						return
					end
					G.motion(u, "dash", d * ((to - from).Magnitude / 0.25), 0.25)
					S.fx("bolt", { c = w.c, from = from + UP * 2, to = to + UP * 2 })
					S.line(u, from + UP, to + UP, 2.5, 9 * k, { knock = 40, stun = 0.5, fx = item.fx, bag = bag })
				end, "firma")
			else
				-- piastre d'oro che girano e poi schizzano via
				G.buff(u, "armor", 0.5, 3)
				S.warn(S.ground(G.pos(u)), 16, 0.8, w.c)
				local plates = {}
				for i = 1, 3 do
					plates[i] = S.part({ size = Vector3.new(2, 2.6, 0.3), color = gold, mat = "Metal", life = 2 })
				end
				S.anim(0.8, function(a)
					if not (u.alive and u.root) then
						return
					end
					for i = 1, 3 do
						local ang = i * math.pi * 2 / 3 + a * 10
						if plates[i].Parent then
							plates[i].CFrame = CFrame.lookAt(G.pos(u) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3, G.pos(u))
						end
					end
				end, function()
					if not (u.alive and u.root) then
						return
					end
					local list = S.targets(u.team, G.pos(u), 16)
					for i = 1, 3 do
						local t = list[i] and list[i].u
						local goal = t and G.pos(t) or (G.pos(u) + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 10)
						S.fly(plates[i], plates[i].Position, goal, 0.25, 1, function()
							S.remove(plates[i])
							if t and u.alive then
								S.hitOne(u, t, 7 * k, { knock = 45, fx = item.fx, bag = bag })
								S.fx("shieldhit", { model = t.model, pos = goal })
							end
						end)
					end
				end)
			end
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rub(ps, item)
		end,
	}
end
