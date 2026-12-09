-- ZAINO (stella D, potere): la corazza normale resta. Sulla tua schiena compare lo zaino, la patta si
-- spalanca "ZIIIP!" e ne esce di tutto, una cosa dopo l'altra: libro, mela, pallone, ombrello,
-- quaderno... ogni oggetto vola ad arco su un nemico (cerchio d'avviso dove cadra') e gli rimbalza
-- addosso. Per ultimo esce un foglio: "IL COMPITO!" si appiccica in faccia al nemico piu' vicino, che
-- gira confuso senza vedere niente. Poi la patta si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local INK = Color3.fromRGB(40, 60, 160)
	local STUFF = {
		{ "book", "book", { Color3.fromRGB(200, 60, 50), PAPER }, 1.2 },
		{ "food_round", "apple", { Color3.fromRGB(220, 40, 40), Color3.fromRGB(90, 170, 60) }, 1 },
		{ "ball", "soccer", { PAPER, Color3.fromRGB(30, 30, 30) }, 1.4 },
		{ "umbrella", "", { Color3.fromRGB(250, 200, 40), Color3.fromRGB(60, 60, 60) }, 2.2 },
		{ "book", "notebook", { INK, PAPER }, 1.1 },
	}

	local function spill(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(40, 80, 200)
		local c2 = item.colors[2] or Color3.fromRGB(200, 40, 40)
		local pack = S.prop("container", "backpack", { c1, c2 }, 2.2)
		local h = S.height(pack)
		local flap = S.lid(pack, { size = Vector3.new(1.9, 0.25, 1.3), pos = Vector3.new(0, h, 0), hinge = Vector3.new(0, 0, -0.65), color = c2 })
		local function back()
			return u.root.CFrame * CFrame.new(0, -0.6, 1.3)
		end
		S.place(pack, back())
		S.loop(function()
			if not (pack.Parent and u.alive and u.root) then
				return false
			end
			S.place(pack, back())
			return true
		end, 3.6)
		S.remove(pack, 3.6)
		S.say(pack, "ZIIIP!", c2, 0.7)
		flap:open(0.3, -120)
		local n = math.clamp(#STUFF + math.floor((item.count or 1) - 1), #STUFF, 6)
		for i = 1, n do
			G.after(0.35 + (i - 1) * 0.32, function()
				if not (u.alive and u.root and pack.Parent) then
					return
				end
				local list = S.targets(u.team, G.pos(u), 30)
				local e = list[((i - 1) % math.max(1, #list)) + 1]
				local goal = e and G.pos(e.u) or S.front(u, 8 + i * 2) + Vector3.new(math.random() * 6 - 3, 0, math.random() * 6 - 3)
				local s = STUFF[((i - 1) % #STUFF) + 1]
				local thing = S.prop(s[1], s[2], s[3], s[4])
				local from = S.cf(pack).Position + UP * h
				S.warn(S.ground(goal), 2.4, 0.65, c1)
				S.fly(thing, from, goal, 0.65, 8, function()
					if u.alive then
						S.hit(u, goal, 2.4, 4 * k, { knock = 18, fx = item.fx, bag = bag })
						S.show("props", goal, { c = s[3][1], n = 3, mode = "cube" })
					end
					S.fly(thing, goal, S.ground(goal) + Vector3.new(math.random() * 4 - 2, 0.4, math.random() * 4 - 2), 0.4, 2, function()
						S.fade(thing, 0.4)
					end)
				end, 2)
				S.remove(thing, 2)
			end, "firma zaino")
		end
		-- il compito dimenticato
		G.after(0.4 + n * 0.32, function()
			if not (u.alive and u.root and pack.Parent) then
				return
			end
			local e = S.enemy(u, 30)
			if not e then
				return
			end
			local sheet = S.part({ size = Vector3.new(1.6, 2.1, 0.06), color = PAPER, life = 3 })
			local line = S.part({ size = Vector3.new(1.2, 0.12, 0.07), color = INK, life = 3 })
			local from = S.cf(pack).Position + UP * h
			S.say(sheet, "IL COMPITO!", INK, 1)
			S.warn(S.ground(G.pos(e)), 2.2, 0.6, PAPER)
			local stuck = false
			S.anim(2.2, function(a)
				if not sheet.Parent then
					return
				end
				local p
				if a < 0.28 then
					local b = a / 0.28
					p = from:Lerp(G.pos(e) + UP * 1.5, b) + UP * (5 * b * (1 - b))
				else
					if not stuck then
						stuck = true
						S.hitOne(u, e, 6 * k, { knock = 0, bag = bag })
						S.status(e, "confuse", 1.6)
						S.show("label", G.pos(e) + UP * 4, { tx = "COMPITO DIMENTICATO!", c = INK })
					end
					p = G.pos(e) + UP * 1.5 + G.flatDir(G.pos(e), G.pos(u)) * 0.9
				end
				local cf = CFrame.lookAt(p, p + G.flatDir(p, G.pos(u))) * CFrame.Angles(0, 0, math.sin(a * 25) * 0.15)
				sheet.CFrame = cf
				line.CFrame = cf * CFrame.new(0, 0.4, -0.04)
			end, function()
				S.fade(sheet, 0.3)
				S.remove(line)
			end)
			flap:close(0.3)
		end, "firma zaino")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spill(ps, item)
		end,
	}
end
