-- BOMBA (stella A): la miccia sfrigola in primo piano; alla bomba spuntano i piedini e corre
-- ridacchiando verso il nemico piu' vicino. Gli arriva vicino, inciampa, rimbalza tre volte
-- (cerchio rosso dove cadra') e scoppia a fungo con un anello d'urto che corre per terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local SPARK = Color3.fromRGB(255, 230, 120)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local bomb = S.model(item)
		rec.model = bomb
		local h = math.clamp(S.height(bomb), 1.5, 8)
		S.place(bomb, S.face(spot, -dir))
		S.fx("spawn", { pos = spot, r = 3, c = c })
		-- scintilla della miccia: pallina che sfarfalla sopra la bomba
		local spark = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = SPARK, neon = true, life = 8 })
		rec.spark = spark
		S.loop(function(dt, t)
			if not (spark.Parent and bomb.Parent and S.alive(rec)) then
				if spark.Parent then
					spark:Destroy()
				end
				return false
			end
			local s = 0.4 + math.random() * 0.6
			spark.Size = Vector3.new(s, s, s)
			spark.CFrame = CFrame.new(S.cf(bomb).Position + UP * (h * 1.05) + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.3)
			return true
		end, 8)
		S.fx("fuse", { pos = spot + UP * h, time = 1.2 })

		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.cine(u, {
			title = "MICCIA ACCESA!",
			c = SPARK,
			shots = {
				{ from = spot + UP * (h * 1.6) - dir * 2.5 + side * 1.5, at = spot + UP * h, t = 1.0, fov = 35 },
				{ from = spot - dir * 10 + side * 6 + UP * 4, at = spot + dir * 6, t = 0.9, fov = 60 },
			},
		})
		S.say(bomb, "SFRIIII...", SPARK, 1)

		-- l'esplosione a fungo con anello d'urto
		local function kaboom(at)
			if not S.alive(rec) then
				return
			end
			local R = 12 * math.clamp(item.size or 1, 0.8, 1.6)
			S.remove(spark)
			if bomb.Parent then
				bomb:Destroy()
			end
			S.fx("boom", { pos = at + UP, r = R, c = c })
			S.flash(at + UP * 2, SPARK, R)
			S.shake(at, 3)
			S.say(at + UP * 3, "BOOOM!", c, 1.2)
			S.hit(u, at, R, 20 * k, { knock = 80, fx = item.fx, bag = rec })
			-- fungo: gambo e cappello che salgono e sfumano
			local stem = S.part({ size = Vector3.new(3, 2, 3), shape = "Cylinder", color = Color3.fromRGB(120, 110, 100), transp = 0.2, cf = CFrame.new(at + UP) * CFrame.Angles(0, 0, math.pi / 2), life = 1.6 })
			local cap = S.part({ size = Vector3.new(4, 4, 4), shape = "Ball", color = c, neon = true, transp = 0.1, pos = at + UP * 2, life = 1.6 })
			S.anim(1.2, function(a)
				local e = S.ease.out(a)
				if stem.Parent then
					local l = 2 + 12 * e
					stem.Size = Vector3.new(l, 3 - a, 3 - a)
					stem.CFrame = CFrame.new(at + UP * (l * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
					stem.Transparency = 0.2 + 0.8 * a
				end
				if cap.Parent then
					local d = 4 + 10 * e
					cap.Size = Vector3.new(d, d * 0.55, d)
					cap.CFrame = CFrame.new(at + UP * (2 + 12 * e))
					cap.Color = c:Lerp(Color3.fromRGB(90, 85, 80), a)
					cap.Transparency = 0.1 + 0.9 * a
				end
			end)
			-- anello d'urto: chi era fuori dal cerchio ma vicino prende una spinta
			local ring = S.part({ size = Vector3.new(0.3, 2, 2), shape = "Cylinder", color = SPARK, neon = true, transp = 0.2, cf = CFrame.new(at + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2), life = 1 })
			local pushed = {}
			S.anim(0.6, function(a)
				local r = R + 8 * a
				if ring.Parent then
					ring.Size = Vector3.new(0.3, r * 2, r * 2)
					ring.Transparency = 0.2 + 0.8 * a
				end
				for _, e in ipairs(G.targets(u.team, at, r)) do
					if not pushed[e.u] and e.d > R - 1 then
						pushed[e.u] = true
						G.knock(e.u, G.flatDir(at, G.pos(e.u)) * 55 + UP * 20)
					end
				end
			end)
			S.fx("crater", { pos = at, r = R * 0.5 })
		end

		-- 3 rimbalzi sempre piu' corti, poi boom
		local function tumble(from, fdir)
			if not (S.alive(rec) and bomb.Parent) then
				return
			end
			local hops = { 5, 3.5, 2 }
			local land = from
			for i = 1, #hops do
				land = land + fdir * hops[i]
			end
			land = S.ground(land)
			S.warn(land, 12 * math.clamp(item.size or 1, 0.8, 1.6), 1.1, Color3.fromRGB(255, 60, 40))
			S.say(bomb, "OPS!", Color3.new(1, 1, 1), 0.8)
			local p = from
			local tAt = 0
			for i = 1, #hops do
				local a0 = p
				local a1 = S.ground(p + fdir * hops[i])
				local dur = 0.42 - i * 0.06
				S.seq({
					{ tAt, function()
						if bomb.Parent and S.alive(rec) then
							S.fly(bomb, a0, a1, dur, 4.5 - i, function()
								S.fx("thud", { pos = a1, r = 2 })
								S.fx("poof", { pos = a1, r = 1.5 })
							end, 1)
						end
					end },
				})
				tAt = tAt + dur
				p = a1
			end
			S.seq({
				{ tAt + 0.05, function()
					kaboom(land)
				end },
			})
		end

		-- corre ridacchiando verso il nemico piu' vicino
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and bomb.Parent) then
					return
				end
				local legs = S.legs(bomb, { n = 2, len = math.clamp(h * 0.55, 1, 3), color = ORANGE, stride = 18 })
				rec.legs = legs
				S.say(bomb, "IH IH IH!", SPARK, 1.2)
				local e = S.enemy(u, 60)
				local goal = e and G.pos(e) or (spot + dir * 20)
				local start = S.cf(bomb).Position
				local fdir = G.flatDir(start, goal)
				local stopAt = S.ground(goal - fdir * 9)
				if (stopAt - start).Magnitude < 3 then
					stopAt = S.ground(start + fdir * 3)
				end
				legs:go(stopAt, 22 * (item.speedMul or 1), function()
					legs:stop()
					if not (S.alive(rec) and bomb.Parent) then
						return
					end
					local g = S.ground(S.cf(bomb).Position)
					S.place(bomb, S.face(g, fdir))
					tumble(g, fdir)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
			run(rec, spot or S.front(u, 6), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.legs then
				rec.legs:stop()
			end
			if rec.spark and rec.spark.Parent then
				rec.spark:Destroy()
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
