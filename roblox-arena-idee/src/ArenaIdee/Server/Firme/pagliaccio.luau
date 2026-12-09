-- PAGLIACCIO (stella B): davanti a te spunta una scatola a sorpresa a righe; la manovella gira con la
-- musichetta ("TIRULI TIRULA~"), il coperchio salta e il pagliaccio schizza fuori su una molla:
-- "TA-DAAA!". Il suo numero, sempre con l'avviso:
--  1. due TORTE alla panna in faccia (cerchio bianco): "SPLAT!" e chi la prende non ci vede bene;
--  2. il FIORE all'occhiello: "ANNUSA!", una riga azzurra e poi lo spruzzo d'acqua che spinge via;
--  3. il gran finale: gonfia un PALLONCINO A FORMA DI CANE enorme che vola sopra il nemico (cerchio
--     grande) e scoppia in coriandoli e fuochi d'artificio: "POP!".
-- Poi l'inchino ("CHE PUBBLICO MERAVIGLIOSO!") e rientra nella scatola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 250, 235)
	local PINK = Color3.fromRGB(255, 110, 180)
	local WATER = Color3.fromRGB(90, 180, 255)
	local RED = Color3.fromRGB(230, 50, 50)
	local YEL = Color3.fromRGB(255, 220, 50)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or YEL
		local c3 = item.colors[3] or WATER
		local bits = {}
		rec.bits = bits
		local function keep(p)
			bits[#bits + 1] = p
			return p
		end
		local function ok()
			return S.alive(rec) and u and u.alive
		end
		local function foe(r)
			return S.enemy(u, r or 40)
		end

		-- la scatola a sorpresa
		local B = 4
		local face = S.face(spot, dir)
		local box = keep(S.part({ size = Vector3.new(B, B, B), color = c1, life = 10 }))
		local stripe = keep(S.part({ size = Vector3.new(B + 0.1, 0.8, B + 0.1), color = c2, life = 10 }))
		local crank = keep(S.part({ size = Vector3.new(0.3, 0.3, 1.6), color = c3, mat = "Metal", life = 10 }))
		local function putBox(y)
			box.CFrame = face * CFrame.new(0, y + B / 2, 0)
			stripe.CFrame = face * CFrame.new(0, y + B / 2, 0)
		end
		local boxY = -B
		putBox(boxY)
		local lid = S.lid(box, { size = Vector3.new(B + 0.2, 0.4, B + 0.2), pos = Vector3.new(0, B / 2 + 0.2, 0), color = c2, hinge = Vector3.new(0, 0, B / 2) })
		S.anim(0.5, function(a)
			boxY = -B * (1 - S.ease.back(a))
			putBox(boxY)
		end)
		S.fx("uproot", { pos = spot, r = 4 })
		S.say(spot + UP * (B + 2), "TIRULI TIRULA~", c2, 1.2)
		S.show("glyphs", spot + UP * B, { tx = "~", c = PINK, mode = "rise", n = 5 })
		S.loop(function(dt, t)
			if not (crank.Parent and box.Parent) then
				return false
			end
			crank.CFrame = box.CFrame * CFrame.new(B / 2 + 0.3, 0, 0) * CFrame.Angles(t * 8, 0, 0) * CFrame.new(0, 0, 0.6)
			return t < 9.5
		end, 10)

		-- il pagliaccio sulla molla
		local clown = S.prop("biped", "clown", { c1, c2, c3 }, 5 * sz)
		rec.clown = clown
		local spring = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = 10 }))
		local st = { up = -6 * sz, bob = 0 }
		S.place(clown, face * CFrame.new(0, -8 * sz, 0))
		S.loop(function(dt, t)
			if not (clown.Parent and box.Parent) then
				return false
			end
			local top = boxY + B
			local y = top + st.up + math.sin(t * 7) * st.bob
			S.place(clown, face * CFrame.new(0, y, 0))
			local len = math.max(0.1, y - top + 0.3)
			spring.Size = Vector3.new(len, 1.2, 1.2)
			spring.CFrame = face * CFrame.new(0, top + len / 2 - 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			spring.Transparency = (st.up < 0) and 1 or 0
			return t < 9.5
		end, 10)
		local function clownPos()
			return S.cf(clown).Position + UP * (2.5 * sz)
		end

		S.seq({
			{ 0.9, function()
				if not ok() then
					return
				end
				lid:open(0.25, 130)
				S.anim(0.6, function(a)
					st.up = -6 * sz + (6 * sz + 1.5) * S.ease.elastic(a)
				end, function()
					st.bob = 0.4
				end)
				S.say(clown, "TA-DAAA!", c2, 1.1)
				S.show("confetti", spot + UP * (B + 3), { c = c1, c2 = c2, n = 16 })
				S.pose(clown, "ArmL", CFrame.Angles(0, 0, math.rad(-120)), 0.3)
				S.pose(clown, "ArmR", CFrame.Angles(0, 0, math.rad(120)), 0.3)
			end },
			-- 1) due torte in faccia
			{ 1.7, function()
				if not ok() then
					return
				end
				S.say(clown, "ASSAGGIA LA PANNA!", CREAM, 0.9)
				S.pose(clown, "ArmL", CFrame.new(), 0.2)
				for i = 1, 2 do
					G.after((i - 1) * 0.45, function()
						if not ok() then
							return
						end
						local e = foe()
						local side = Vector3.new(-dir.Z, 0, dir.X)
						local land = e and S.ground(G.pos(e)) or S.ground(spot + dir * 10 + side * ((i == 1) and -3 or 3))
						S.warn(land, 3, 0.65, CREAM)
						S.pose(clown, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.15)
						local pie = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6), color = Color3.fromRGB(200, 140, 70), life = 1.2 })
						local top = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.7, 1.4), color = CREAM, life = 1.2 })
						local from = clownPos()
						S.anim(0.65, function(a)
							local p = from:Lerp(land + UP * 1.5, a) + UP * (5 * 4 * a * (1 - a))
							if pie.Parent then
								pie.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 10, math.pi / 2)
								top.CFrame = CFrame.new(p + UP * 0.35)
							end
						end, function()
							S.remove(pie)
							S.remove(top)
							if not S.alive(rec) then
								return
							end
							S.fx("poof", { pos = land + UP, r = 3, c = CREAM })
							local n, list = S.hit(u, land, 3, 5 * k, { knock = 12, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1, 1, u)
							end
							S.show("label", land + UP * 4, { tx = (n > 0) and "SPLAT!" or "SPLOF...", c = CREAM })
						end)
					end, "torta")
				end
			end },
			-- 2) il fiore che spruzza
			{ 3.2, function()
				if not ok() then
					return
				end
				S.pose(clown, "ArmR", CFrame.new(), 0.2)
				local e = foe()
				local from = clownPos() - UP * (0.6 * sz) + dir * 0.8
				local to = e and G.pos(e) or (from + dir * 16)
				local d = G.flatDir(from, to)
				to = from + d * 18
				local flower = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = PINK, neon = true, life = 1.6 })
				S.anim(0.4, function(a)
					if flower.Parent then
						local s = 0.3 + 0.9 * S.ease.back(a)
						flower.Size = Vector3.new(s, s, s)
						flower.CFrame = CFrame.new(from)
					end
				end)
				S.say(clown, "ANNUSA IL FIORE!", PINK, 0.9)
				S.fx("line", { from = from, to = to, c = WATER, w = 0.2 })
				S.warn(S.ground(from + d * 9), 2.5, 0.6, WATER)
				S.seq({
					{ 0.6, function()
						if not ok() then
							return
						end
						S.fx("line", { from = from, to = to, c = WATER, w = 0.8, big = true })
						S.fx("beamhit", { pos = to, c = WATER })
						local n = S.line(u, from, to, 1.8, 6 * k, { knock = 55, fx = item.fx, bag = rec })
						S.show("label", from + d * 8 + UP * 3, { tx = (n > 0) and "SPRUZZ!" or "SPLISH!", c = WATER })
					end },
					{ 1.2, function()
						S.remove(flower)
					end },
				})
			end },
			-- 3) il palloncino a forma di cane
			{ 4.5, function()
				if not ok() then
					return
				end
				S.say(clown, "FFFFF... FFFFF...", PINK, 1.1)
				S.pose(clown, "ArmL", CFrame.Angles(math.rad(110), 0, 0), 0.2)
				S.pose(clown, "ArmR", CFrame.Angles(math.rad(110), 0, 0), 0.2)
				local dog = S.prop("toy", "balloon_dog", { PINK, c3 }, 2)
				rec.dog = dog
				local p0 = clownPos() + dir * 2
				S.place(dog, S.face(p0, dir))
				S.grow(dog, 0.2, 2.6 * sz, 1.1)
				local e = foe(45)
				local goal = e and S.ground(G.pos(e)) or S.ground(spot + dir * 14)
				local R = 7 * sz
				local locked = false
				S.anim(1.8, function(a)
					if not dog.Parent then
						return
					end
					if not locked then
						if e and e.alive then
							goal = goal:Lerp(S.ground(G.pos(e)), 0.15)
						end
						if a >= 0.55 then
							locked = true
							S.warn(goal, R, 0.8, PINK)
							S.say(goal + UP * 9, "BAU?", PINK, 0.7)
						end
					end
					local b = math.max(0, (a - 0.3) / 0.7)
					local p = p0:Lerp(goal + UP * 7, S.ease.inOut(b)) + UP * math.sin(a * 12) * 0.3
					S.place(dog, S.face(p, dir) * CFrame.Angles(0, a * 2, math.sin(a * 9) * 0.15))
				end, function()
					if not (dog.Parent and S.alive(rec)) then
						return
					end
					S.fx("boom", { pos = goal + UP * 3, r = R, c = PINK })
					S.show("confetti", goal + UP * 4, { c = PINK, c2 = YEL, n = 24 })
					S.show("firework", goal, { c = c1, c2 = c3, n = 3 })
					S.show("label", goal + UP * 7, { tx = "POP!", c = PINK, size = 2 })
					local n, list = S.hit(u, goal, R, 9 * k, { knock = 45, up = 20, fx = item.fx, bag = rec })
					for j = 1, #list do
						S.status(list[j].u, "confuse", 1.5, 1, u)
					end
					dog:Destroy()
				end)
			end },
			-- inchino e via nella scatola
			{ 7.0, function()
				if not clown.Parent then
					return
				end
				S.pose(clown, "Head", CFrame.Angles(math.rad(-45), 0, 0), 0.3)
				S.pose(clown, "ArmL", CFrame.Angles(math.rad(-30), 0, 0), 0.3)
				S.pose(clown, "ArmR", CFrame.Angles(math.rad(90), 0, 0), 0.3)
				S.say(clown, "CHE PUBBLICO MERAVIGLIOSO!", c2, 1.1)
				S.show("sparkle", clown, { c = YEL, n = 8 })
			end },
			{ 8.0, function()
				st.bob = 0
				local from = st.up
				S.anim(0.35, function(a)
					st.up = from + (-6 * sz - from) * a
				end, function()
					lid:close(0.2)
				end)
			end },
			{ 8.6, function()
				local y0 = boxY
				S.anim(0.5, function(a)
					if box.Parent then
						boxY = y0 - B * a
						putBox(boxY)
					end
				end, function()
					for i = 1, #bits do
						S.remove(bits[i])
					end
					if clown.Parent then
						clown:Destroy()
					end
					if lid.part.Parent then
						lid.part:Destroy()
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9.4
			rec.expires = G.now() + 9.4
			local u = S.owner(rec)
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 8), dir)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.clown and rec.clown.Parent then
				S.fade(rec.clown, 0.3)
			end
			if rec.dog and rec.dog.Parent then
				S.fade(rec.dog, 0.3)
			end
		end,
	}
end
