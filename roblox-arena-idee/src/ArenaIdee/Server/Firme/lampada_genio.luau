-- LAMPADA MAGICA (stella E, potere): diventi grande come sempre, ma prima strofini la lampada
-- ("SQUIK SQUIK!"): il fumo dorato disegna attorno a te tre simboli (una palla rossa, un cuneo azzurro,
-- un disco dorato) che girano sempre piu' veloci; poi uno si accende, gli altri si spengono in uno sbuffo
-- e tutti vedono quale desiderio e' uscito:
--  FORZA!: un pugno d'oro gigante cade sul nemico (cerchio d'avviso) "POW!"
--  VELOCITA'!: corri velocissimo e sfrecci come un lampo attraverso il nemico (corsia segnata)
--  SCUDO!: i tre simboli diventano piastre d'oro che ti girano attorno e poi schizzano sui nemici vicini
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
		S.remove(lamp, 1.5)
		S.say(u.model, "SQUIK SQUIK!", gold, 0.9)
		S.show("sparkle", u, { c = gold, n = 10 })
		local pick = math.random(1, 3)
		local w = WISH[pick]
		local glyphs = {}
		for i = 1, 3 do
			glyphs[i] = S.part({ shape = WISH[i].shape, size = Vector3.new(1.2, 1.2, 1.2), color = WISH[i].c, neon = true, transp = 1, life = 3.2 })
		end
		-- la lampada strofinata e i simboli che girano sempre piu' veloci (con SCUDO! girano ancora un po')
		local spinT = (pick == 3) and 1.8 or 1.0
		S.anim(spinT, function(a)
			if not (u.alive and u.root) then
				return
			end
			local t = a * spinT
			if lamp.Parent then
				S.place(lamp, u.root.CFrame * CFrame.new(math.sin(t * 30) * 0.4, 0.5, -2) * CFrame.Angles(0, math.sin(t * 30) * 0.5, 0))
			end
			for i = 1, 3 do
				local g = glyphs[i]
				if g.Parent then
					local ang = i * math.pi * 2 / 3 + t * t * 12
					g.Transparency = 1 - math.min(1, t * 3) * 0.9
					g.CFrame = CFrame.new(G.pos(u) + UP * (t > 1 and 1 or 4) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.5) * CFrame.Angles(0, ang, 0)
				end
			end
		end)
		S.seq({
			{ 1.0, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "DESIDERIO: " .. w.tx, w.c, 1.2)
				S.show("label", G.pos(u) + UP * 6, { tx = w.tx, c = w.c })
				for i = 1, 3 do
					if pick == 3 then
						glyphs[i].Color = gold
						glyphs[i].Size = Vector3.new(0.4, 2.4, 2.4)
					elseif i ~= pick then
						S.fx("poof", { pos = glyphs[i].Position, r = 1.5, c = gold })
						S.remove(glyphs[i])
					else
						S.fly(glyphs[i], glyphs[i].Position, G.pos(u) + UP, 0.3, 1, function()
							S.remove(glyphs[i])
						end)
					end
				end
				local e = S.enemy(u, 40)
				if pick == 1 then
					local at = S.ground(e and G.pos(e) or S.front(u, 12))
					S.warn(at, 5, 0.8, w.c)
					local fist = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = gold, mat = "Metal", life = 2 })
					S.fly(fist, at + UP * 30, at + UP * 2, 0.8, 0, function()
						S.remove(fist, 0.3)
						if u.alive then
							S.hit(u, at, 5, 11 * k, { knock = 50, up = 25, fx = item.fx, bag = bag })
							S.fx("quake", { pos = at, r = 6 })
							S.show("label", at + UP * 3, { tx = "POW!", c = w.c })
						end
					end)
				elseif pick == 2 then
					G.buff(u, "speed", 1.8, 5)
					local from = S.ground(G.pos(u))
					-- sfrecci dove miri, poco oltre il nemico se c'e'
					local d = S.dir(u, ps.aim)
					local to = S.ground(from + d * (e and math.clamp((G.pos(e) - from).Magnitude + 4, 8, 20) or 14))
					for i = 1, 4 do
						S.warn(from:Lerp(to, i / 4), 2.5, 0.6, w.c)
					end
					G.after(0.6, function()
						if u.alive and u.root then
							G.motion(u, "dash", d * ((to - from).Magnitude / 0.25), 0.25)
							S.fx("bolt", { c = w.c, from = from + UP * 2, to = to + UP * 2 })
							S.line(u, from + UP, to + UP, 2.5, 9 * k, { knock = 40, stun = 0.5, fx = item.fx, bag = bag })
						end
					end, "firma")
				else
					G.buff(u, "armor", 0.5, 3)
					S.warn(S.ground(G.pos(u)), 16, 0.8, w.c)
				end
			end },
			-- SCUDO!: le piastre schizzano sui nemici vicini
			{ 1.8, function()
				if pick ~= 3 or not (u.alive and u.root) then
					return
				end
				local list = S.targets(u.team, G.pos(u), 16)
				for i = 1, 3 do
					local t = list[i] and list[i].u
					local goal = t and G.pos(t) or (G.pos(u) + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 10)
					S.fly(glyphs[i], glyphs[i].Position, goal, 0.25, 1, function()
						S.remove(glyphs[i])
						if t and u.alive then
							S.hitOne(u, t, 7 * k, { knock = 45, fx = item.fx, bag = bag })
							S.fx("shieldhit", { model = t.model, pos = goal })
						end
					end)
				end
			end },
		})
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
