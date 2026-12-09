-- BABBO NATALE (stella B): arriva dal cielo su una slitta tirata da due stelle luminose, con le
-- campanelle "DLIN DLON!" e un "OH OH OH!". In battaglia alterna due mosse:
--  - PACCHI: tira fuori dal sacco tre regali e li lancia ad arco (un cerchio per ciascuno): si aprono
--    di colpo in coriandoli e i nastri dorati si avvolgono attorno a chi c'era sotto (resta legato).
--  - SLITTA: fischia, la slitta passa bassa sopra il nemico e sgancia un MEGA PACCO (cerchio grande)
--    che esplode in fuochi d'artificio e monete.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local RED = Color3.fromRGB(210, 30, 40)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local WRAP = { Color3.fromRGB(40, 170, 80), Color3.fromRGB(60, 120, 230), Color3.fromRGB(230, 60, 160) }

	-- slitta di parti: scocca, schienale, pattini, sacco e due stelle che la tirano
	local function sleigh(item, life)
		local c1 = item.colors[1] or RED
		local s = {}
		s.body = S.part({ size = Vector3.new(3, 1.4, 4.6), color = c1, mat = "SmoothPlastic", life = life })
		s.back = S.part({ size = Vector3.new(3, 1.6, 0.5), color = c1, life = life })
		s.runL = S.part({ size = Vector3.new(0.25, 0.25, 5.4), color = GOLD, mat = "Metal", life = life })
		s.runR = S.part({ size = Vector3.new(0.25, 0.25, 5.4), color = GOLD, mat = "Metal", life = life })
		s.sack = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = Color3.fromRGB(130, 80, 40), mat = "Fabric", life = life })
		s.starL = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GOLD, neon = true, life = life })
		s.starR = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GOLD, neon = true, life = life })
		function s:put(cf, t)
			local bob = math.sin((t or 0) * 8) * 0.25
			self.body.CFrame = cf
			self.back.CFrame = cf * CFrame.new(0, 1.2, 2.1)
			self.runL.CFrame = cf * CFrame.new(-1.2, -1, -0.3)
			self.runR.CFrame = cf * CFrame.new(1.2, -1, -0.3)
			self.sack.CFrame = cf * CFrame.new(0, 1.3, 1.1)
			self.starL.CFrame = cf * CFrame.new(-1, 0.6 + bob, -5)
			self.starR.CFrame = cf * CFrame.new(1, 0.6 - bob, -5)
		end
		function s:fade(t)
			for _, p in pairs(self) do
				if typeof(p) == "Instance" and p.Parent then
					S.fade(p, t or 0.4)
				end
			end
		end
		return s
	end

	-- un regalo: scatola + due nastri a croce
	local function gift(col, sz)
		local box = S.part({ size = Vector3.new(1.4, 1.4, 1.4) * sz, color = col, life = 3 })
		local r1 = S.part({ size = Vector3.new(1.5 * sz, 1.5 * sz, 0.3 * sz), color = GOLD, mat = "Foil", life = 3 })
		local r2 = S.part({ size = Vector3.new(0.3 * sz, 1.5 * sz, 1.5 * sz), color = GOLD, mat = "Foil", life = 3 })
		return { box, r1, r2 }
	end
	local function putGift(g, cf)
		for i = 1, 3 do
			if g[i].Parent then
				g[i].CFrame = cf
			end
		end
	end

	-- nastri dorati che girano attorno a chi resta legato
	local function ribbons(t, time)
		local a1 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = GOLD, neon = true, transp = 0.2, life = time + 0.3 })
		local a2 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = RED, neon = true, transp = 0.2, life = time + 0.3 })
		S.anim(time, function(a)
			if not t.alive then
				return
			end
			local p = G.pos(t)
			local r = 1 - 0.3 * math.min(1, a * 4)
			a1.Size = Vector3.new(0.3, 4 * r, 4 * r)
			a1.CFrame = CFrame.new(p + UP * 0.6) * CFrame.Angles(0, a * 12, math.pi / 2 + 0.3)
			a2.CFrame = CFrame.new(p - UP * 0.4) * CFrame.Angles(0, -a * 12, math.pi / 2 - 0.3)
		end, function()
			S.remove(a1)
			S.remove(a2)
		end)
	end

	local function presents(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local base = S.ground(G.pos(t))
		local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
		S.hold(me, 1.8)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.3)
		S.say(model, "OH OH OH! REGALI!", SNOW, 1.2)
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.25, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					-- il regalo insegue il nemico per mezzo secondo, poi il punto si blocca (cerchio 0,6 s)
					local off = (i == 3) and 0 or (i == 1 and -5 or 5)
					local function spotNow()
						local tp = t.alive and S.ground(G.pos(t)) or base
						return S.ground(tp + side * off)
					end
					local land = spotNow()
					local locked = false
					S.warn(land, 4, 0.5, GOLD)
					local g = gift(WRAP[i], 1)
					local from = G.pos(me) + UP * (me.height * 0.7)
					S.anim(1.1, function(a)
						if not locked then
							land = spotNow()
							if a >= 0.45 then
								locked = true
								S.warn(land, 4, 0.6, GOLD)
							end
						end
						local p = from:Lerp(land + UP * 0.7, a) + UP * (10 * 4 * a * (1 - a))
						putGift(g, CFrame.new(p) * CFrame.Angles(a * 6, a * 4, 0))
					end, function()
						for j = 1, 3 do
							S.remove(g[j])
						end
						if not S.alive(rec) then
							return
						end
						S.show("confetti", land + UP, { c = WRAP[i], c2 = GOLD, n = 14 })
						S.show("label", land + UP * 3, { tx = "POP!", c = GOLD })
						local n, list = S.hit(me, land, 4, 6 * k, { knock = 10, fx = item.fx, bag = rec })
						for j = 1, #list do
							local o = list[j].u
							S.status(o, "glue", 1.6, 1, me)
							ribbons(o, 1.6)
						end
						if n > 0 then
							S.fx("coins", { pos = land })
						end
					end)
				end },
			})
		end
		S.seq({
			{ 0.9, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	local function flyby(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local drop = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), drop)
		local from = drop - d * 40 + UP * 14
		local to = drop + d * 40 + UP * 20
		S.hold(me, 1.2)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(170), 0, 0), 0.2)
		S.say(model, "FIUUU! SLITTA!", SNOW, 1)
		S.warn(drop, 6, 1.1, RED)
		local sl = sleigh(item, 3)
		local start0 = G.pos(t)
		local dropped = false
		S.anim(2.2, function(a)
			local p = from:Lerp(to, a)
			sl:put(S.face(p, d), a * 2)
			if not dropped and a >= 0.5 then
				dropped = true
				-- il punto segue il nemico finche' il pacco non si stacca, poi si blocca (cerchio 0,6 s)
				if t.alive and (G.pos(t) - start0).Magnitude < 25 then
					drop = S.ground(G.pos(t))
				end
				S.warn(drop, 6, 0.6, RED)
				local g = gift(RED, 2)
				local start = p - UP
				S.say(p + UP * 3, "OH OH OH, PRENDI!", GOLD, 1)
				S.anim(0.6, function(b)
					putGift(g, CFrame.new(start:Lerp(drop + UP * 1.4, b * b)) * CFrame.Angles(0, b * 5, 0))
				end, function()
					for j = 1, 3 do
						S.remove(g[j])
					end
					if not S.alive(rec) then
						return
					end
					S.fx("boom", { pos = drop, r = 6, c = GOLD })
					S.show("firework", drop, { c = RED, c2 = GOLD, n = 4 })
					S.show("label", drop + UP * 5, { tx = "MEGA PACCO!", c = RED })
					S.hit(me, drop, 6, 10 * k, { knock = 55, fx = item.fx, bag = rec })
					S.fx("coins", { pos = drop })
					S.shake(drop, 1.2)
				end)
			end
		end, function()
			sl:fade(0.3)
			if model.Parent then
				S.pose(model, "ArmL", CFrame.new(), 0.3)
			end
		end)
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local d = me.facing or Vector3.new(0, 0, -1)
					local land = me.pos
					local sl = sleigh(rec.item, 3.2)
					S.hold(me, 1.7)
					S.say(me.model, "DLIN DLON!", GOLD, 0.9)
					S.anim(1.5, function(a)
						if not me.alive then
							return
						end
						local e = S.ease.out(a)
						me.hover = 28 * (1 - e)
						local p = land - d * (26 * (1 - e)) + UP * (28 * (1 - e) + 0.9)
						me.pos = S.ground(p)
						sl:put(S.face(p, d), a * 3)
					end, function()
						me.hover = 0
						S.say(me.model, "OH OH OH!", SNOW, 1.3)
						S.show("sparkle", land, { c = GOLD, n = 12 })
						S.fx("poof", { pos = land, r = 4, c = SNOW })
						-- la slitta riparte da sola verso il cielo
						local p0 = land + UP * 0.9
						S.anim(1.2, function(a)
							local p = p0 + d * (30 * a) + UP * (22 * a * a)
							sl:put(S.face(p, d), a * 3)
						end, function()
							sl:fade(0.3)
						end)
					end)
				end
			end
			if u then
				S.title(u, "CONSEGNA SPECIALE!", GOLD)
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 5,
				range = 34,
				pause = 1.8,
				next = G.now() + 1.7,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return presents(me, t, rec)
					end
					return flyby(me, t, rec)
				end,
			}
		end,
	}
end
