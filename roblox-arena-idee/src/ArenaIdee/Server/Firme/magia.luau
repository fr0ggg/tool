-- MAGIA (stella C, arma): le stelline normali restano. Al primo colpo e poi ogni 3, l'INCANTESIMO A STELLA:
-- davanti a te la magia disegna nell'aria una stella a cinque punte, un tratto luminoso dopo l'altro
-- (intanto sotto il nemico si accende il cerchio viola). La stella gira, lancia una scintilla e "PUF!": chi
-- e' nel cerchio si ritrova dentro una cosa buffa scelta a caso (una paperella di gomma "QUA QUA!", un
-- cagnolino di palloncini "SQUIIC!" o una scatola a molla "BOING!") che lo segue, piccolo e lento, finche'
-- non scoppia in coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 80)
	local VIOLET = Color3.fromRGB(170, 100, 255)
	local FUNNY = {
		{ "duck", "QUA QUA!", Color3.fromRGB(255, 220, 40), Color3.fromRGB(255, 140, 30) },
		{ "balloon_dog", "SQUIIC!", Color3.fromRGB(80, 170, 255), Color3.fromRGB(255, 90, 160) },
		{ "spring_box", "BOING!", Color3.fromRGB(230, 60, 60), Color3.fromRGB(255, 220, 60) },
	}

	local function stretch(part, a, b, w)
		local len = math.max(0.05, (b - a).Magnitude)
		part.Size = Vector3.new(w, w, len)
		part.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function transform(u, t, k)
		local pick = FUNNY[math.random(1, #FUNNY)]
		local toy = S.prop("toy", pick[1], { pick[3], pick[4] }, 3.2)
		S.remove(toy, 3.2)
		S.status(t, "shrink", 3, 0.6, u)
		S.status(t, "slow", 3, 0.5, u)
		S.say(G.pos(t) + UP * 4, pick[2], pick[3], 1.2)
		S.anim(3, function(a)
			if toy.Parent and t.alive then
				S.place(toy, CFrame.new(S.ground(G.pos(t)) + UP * (math.abs(math.sin(a * math.pi * 6)) * 0.5)) * CFrame.Angles(0, a * 4, 0))
			end
		end, function()
			if toy.Parent then
				local p = S.cf(toy).Position
				S.remove(toy)
				S.show("confetti", p + UP * 2, { c = pick[3], c2 = pick[4], n = 16 })
				S.fx("poof", { pos = p, r = 2, c = pick[3] })
			end
		end)
	end

	local function starSpell(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local dir = S.dir(u, ps.aim)
		local e = G.nearestEnemy(u.team, S.aim(u, ps.aim, 35), 12)
		local land = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 18)
		local face = G.flatDir(G.pos(u), land)
		local center = u.root.Position + UP * 2.5 + face * 3
		local side = Vector3.new(-face.Z, 0, face.X)
		local R = 1.8
		-- le cinque punte, in ordine "a stella" (1-3-5-2-4)
		local pts = {}
		for i = 0, 4 do
			local ang = math.pi / 2 + i * 2 * math.pi / 5
			pts[i + 1] = center + side * math.cos(ang) * R + UP * math.sin(ang) * R
		end
		local order = { 1, 3, 5, 2, 4, 1 }
		local lines, dots = {}, {}
		S.warn(land, 3.2, 1.1, VIOLET)
		S.say(u.model, "STELLINA... VAI!", c, 0.9)
		for i = 1, 5 do
			S.seq({
				{ (i - 1) * 0.12, function()
					if not u.alive then
						return
					end
					local a, b = pts[order[i]], pts[order[i + 1]]
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), cf = CFrame.new(a), color = c, neon = true, life = 1.4 })
					lines[i] = S.part({ size = Vector3.new(0.15, 0.15, 0.1), color = c, neon = true, life = 1.4 })
					S.anim(0.12, function(f)
						if lines[i].Parent then
							stretch(lines[i], a, a:Lerp(b, f), 0.15)
						end
					end)
				end },
			})
		end
		-- la stella gira e lancia la scintilla
		S.seq({
			{ 0.7, function()
				S.anim(0.3, function(a)
					local rot = CFrame.fromAxisAngle(face, a * math.pi * 2)
					for i = 1, 5 do
						if lines[i] and lines[i].Parent then
							local p1 = center + rot:VectorToWorldSpace(pts[order[i]] - center)
							local p2 = center + rot:VectorToWorldSpace(pts[order[i + 1]] - center)
							stretch(lines[i], p1, p2, 0.15)
							dots[i].CFrame = CFrame.new(p1)
						end
					end
				end)
			end },
			{ 1, function()
				for i = 1, 5 do
					S.remove(lines[i])
					S.remove(dots[i])
				end
				if not u.alive then
					return
				end
				S.show("sparkle", center, { c = c, n = 8 })
				local spark = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 0.5 })
				S.fly(spark, center, land + UP * 1.5, 0.15, 1, function()
					S.remove(spark)
					if not u.alive then
						return
					end
					S.fx("pop", { pos = land + UP, r = 3, c = VIOLET })
					S.show("label", land + UP * 4, { tx = "PUF!", c = VIOLET, dur = 0.8 })
					local list = G.targets(u.team, land, 3.2)
					S.hit(u, land, 3.2, 6 * k, { knock = 5, fx = item.fx, bag = w })
					for i = 1, math.min(#list, 2) do
						transform(u, list[i].u, k)
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return starSpell(ps, item, w)
		end,
	}
end
