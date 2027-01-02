-- DINAMITE (stella B): accendi la miccia ("FSSSS...") e tu scatti via piu' veloce ("SCAPPA!"). Al candelotto
-- spuntano due gambette: corre dal nemico, gli salta addosso e ci resta appiccicato mentre sopra conta
-- "3... 2...". Al "1!" si stacca e cade a terra: intorno si disegna una stella rossa a cinque punte
-- (l'avviso), poi BOOM a forma di stella: lampi lungo le cinque punte e una buca fumante che resta li'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPARK = Color3.fromRGB(255, 230, 120)
	local RED = Color3.fromRGB(255, 60, 40)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local SMOKE = Color3.fromRGB(80, 80, 80)
	local LEG = Color3.fromRGB(240, 220, 190)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local stick = S.model(item, { height = math.clamp(item.height * (item.size or 1) * 1.3, 1.6, 4) })
		rec.model = stick
		local h = math.clamp(S.height(stick), 1.2, 5)
		local P0 = S.ground(spot)
		S.place(stick, S.face(P0, dir))
		local extra = {}
		rec.extra = extra
		local spark = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SPARK, neon = true, life = 8 })
		extra[1] = spark
		local st = { fuse = 1 }
		S.loop(function()
			if not okm(rec, stick) then
				S.remove(spark)
				return false
			end
			local s = 0.35 + math.random() * 0.45
			spark.Size = Vector3.new(s, s, s)
			spark.CFrame = S.cf(stick) * CFrame.new(0, h * (0.55 + 0.45 * st.fuse) + 0.2, 0)
			return true
		end, 8)

		-- 1) miccia accesa, tu scappi
		S.say(stick, "FSSSS...", SPARK, 1.2)
		S.fx("muzzle", { pos = P0 + UP * h, c = SPARK })
		if u and u.alive then
			S.say(u.model, "SCAPPA!", ORANGE, 0.9)
			G.buff(u, "speed", 1.35, 3)
		end
		S.anim(4.2, function(a)
			st.fuse = 1 - a
		end)

		local walker
		local target = nil
		local cling = false
		S.seq({
			-- 2) gambette e corsa verso il nemico
			{ 0.7, function()
				if not okm(rec, stick) then
					return
				end
				walker = S.legs(stick, { n = 2, len = 1.6, color = LEG, stride = 22 })
				rec.walker = walker
				S.say(stick, "IH IH IH!", ORANGE, 0.8)
				local e = S.enemy(u, 45)
				target = e
				local goal = e and G.pos(e) or (P0 + dir * 16)
				walker:go(goal, 26 * (item.speedMul or 1), function()
					if not okm(rec, stick) then
						return
					end
					walker:stop()
					-- salta addosso al nemico (se e' ancora li' vicino)
					if target and target.alive and (G.pos(target) - S.cf(stick).Position).Magnitude < 7 then
						cling = true
						S.say(stick, "PRESO!", RED, 0.7)
						S.status(target, "slow", 1.5, 0.5, u)
					end
				end)
			end },
		})

		-- appiccicato al nemico: lo segue; il conto alla rovescia parte quando lo prende (o dopo 2,4 s)
		local countdown = false
		local function boomStar(center)
			-- avviso a stella (5 punte) e scoppio
			local rays = {}
			local base = math.random() * math.pi * 2
			for i = 1, 5 do
				local a = base + (i - 1) * (math.pi * 2 / 5)
				rays[i] = Vector3.new(math.cos(a), 0, math.sin(a))
				S.fx("line", { from = center + UP * 0.25, to = center + rays[i] * 13 + UP * 0.25, c = RED, w = 1.6 })
			end
			S.warn(center, 5, 0.8, RED)
			S.say(stick, "1!", RED, 0.6)
			S.seq({
				{ 0.8, function()
					if not S.alive(rec) then
						return
					end
					if stick.Parent then
						stick:Destroy()
					end
					S.fx("boom", { pos = center, r = 6, c = c })
					S.show("label", center + UP * 6, { tx = "KA-BOOM!", c = ORANGE })
					S.show("glyphs", center + UP * 2, { tx = "*", c = SPARK, mode = "burst", dur = 0.9 })
					S.shake(center, 2.5)
					local _, list = S.hit(u, center + UP * 1.5, 5, 18 * k, { knock = 60, up = 30, fx = item.fx, bag = rec })
					local done = {}
					for i = 1, #list do
						done[list[i].u] = true
					end
					for i = 1, 5 do
						local a = center + UP * 1.5
						local b = a + rays[i] * 13
						S.fx("bolt", { from = a, to = b, c = ORANGE })
						S.fx("blast", { pos = center + rays[i] * 11, r = 2.5, c = c })
						for _, t in ipairs(G.targets(u.team, (a + b) / 2, 9)) do
							if not done[t.u] and G.hitDist(t.u, a, b) <= 1.6 + (t.u.radius or 1) then
								done[t.u] = true
								S.hitOne(u, t.u, 8 * k, { knock = 45, fx = item.fx, bag = rec })
							end
						end
					end
					-- buca fumante
					local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 6, 6), cf = CFrame.new(center + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(35, 30, 25), life = 3.5 })
					extra[#extra + 1] = hole
					S.fx("crater", { pos = center, r = 4 })
					for j = 1, 3 do
						G.after(j * 0.5, function()
							S.fx("poof", { pos = center + UP * 0.5, r = 2.5, c = SMOKE })
						end, "fumo")
					end
					S.seq({
						{ 2.6, function()
							if hole.Parent then
								S.fade(hole, 0.8)
							end
						end },
					})
				end },
			})
		end

		S.loop(function(dt, t)
			if not okm(rec, stick) then
				return false
			end
			if cling and target and target.alive then
				local tp = G.pos(target)
				S.place(stick, CFrame.new(tp + UP * 1.5) * CFrame.Angles(0, t * 2, math.rad(70)))
			end
			if not countdown and (cling or t > 3.1) then
				countdown = true
				S.say(stick, "3...", Color3.new(1, 1, 1), 0.5)
				S.seq({
					{ 0.5, function()
						if okm(rec, stick) then
							S.say(stick, "2...", SPARK, 0.5)
						end
					end },
					{ 1.0, function()
						if not okm(rec, stick) then
							return
						end
						-- si stacca e cade a terra: da qui non si muove piu'
						cling = false
						if walker then
							walker:stop()
						end
						local p = S.cf(stick).Position
						local g = S.ground(p)
						S.fly(stick, p, g + UP * (h * 0.3), 0.25, 1, function()
							if stick.Parent then
								S.place(stick, CFrame.new(g + UP * (h * 0.3)) * CFrame.Angles(0, 0, math.pi / 2))
								S.fx("poof", { pos = g, r = 1.5, c = SMOKE })
							end
						end)
						boomStar(g)
					end },
				})
			end
			return true
		end, 6)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7.5
			rec.expires = G.now() + 7.5
			run(rec, spot or S.front(u, 5), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.walker then
				rec.walker:stop()
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
