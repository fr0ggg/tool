-- BOMBA PUZZOLENTE (stella D): la bombetta verde rotola verso il nemico lasciando sbuffi di fumo,
-- si ferma tremando (cerchio verde) e scoppia con un "PFFFT!": i fiorellini spuntati attorno
-- appassiscono e i nemici diventano verdi e svengono uno dopo l'altro come tessere del domino:
-- chi cade fa cadere anche chi gli sta vicino (cerchietto prima di ogni caduta).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STINK = Color3.fromRGB(140, 200, 60)
	local DRY = Color3.fromRGB(120, 90, 50)

	-- un nemico sviene e cade lontano da "from"; poi tocca ai suoi vicini (al massimo 4 tessere)
	local function faint(rec, u, t, from, dmg, done, step)
		if not (S.alive(rec) and t and t.alive) or done[t] then
			return
		end
		done[t] = true
		local d = G.flatDir(from, G.pos(t))
		S.show("tint", t, { c = STINK, dur = 1.5 })
		S.say(G.pos(t) + UP * 3, "X_X", STINK, 0.9)
		S.hitOne(u, t, dmg, { knock = 0, fx = rec.item.fx, bag = rec })
		G.knock(t, d * 30 + UP * 8)
		S.status(t, "stun", 0.9, 1, u)
		if step >= 4 then
			return
		end
		local src = G.pos(t)
		local near = G.targets(u.team, src, 8)
		for i = 1, #near do
			local o = near[i].u
			if not done[o] then
				S.warn(S.ground(G.pos(o)), 2.5, 0.5, STINK)
				S.seq({ { 0.5, function()
					faint(rec, u, o, src, dmg * 0.8, done, step + 1)
				end } })
			end
		end
	end

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STINK)
		local R = math.clamp(((item.p and item.p.radius) or 14) * 0.75 * (item.size or 1), 8, 16)
		local bomb = S.model(item, { height = 2 })
		rec.props = { bomb }
		local start = S.ground(G.pos(u) + dir * 3)
		S.place(bomb, S.face(start, dir))
		S.say(bomb, "PSSS...", c, 0.8)
		S.seq({
			{ 0.25, function()
				if not (S.alive(rec) and bomb.Parent and u.alive) then
					return
				end
				-- rotola fumando verso il nemico (si ferma 2 passi prima)
				local e = S.enemy(u, 45)
				local goal = e and G.pos(e) or (start + dir * 18)
				local rd = G.flatDir(start, goal)
				local flat = Vector3.new(goal.X - start.X, 0, goal.Z - start.Z).Magnitude
				local stop = S.ground(start + rd * math.max(4, flat - 2))
				local puff = 0
				S.anim(0.9, function(a, dt)
					if not bomb.Parent then
						return
					end
					local p = start:Lerp(stop, S.ease.out(a))
					S.place(bomb, CFrame.lookAt(p + UP, p + UP + rd) * CFrame.Angles(-a * 14, 0, 0) * CFrame.new(0, -1, 0))
					puff = puff + (dt or 0.03)
					if puff > 0.18 then
						puff = 0
						S.fx("poof", { pos = p, r = 1, c = c })
					end
				end, function()
					if not (S.alive(rec) and bomb.Parent) then
						return
					end
					-- trema, spuntano i fiori, cerchio d'avviso
					S.warn(stop, R, 0.8, c)
					S.say(bomb, "...!", c, 0.6)
					S.anim(0.8, function(a)
						if bomb.Parent then
							S.place(bomb, S.face(stop + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.4 * a, rd))
						end
					end)
					local flowers = {}
					for i = 1, 4 do
						local ang = i * math.pi / 2 + 0.4
						local fp = S.ground(stop + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * 0.6)
						local f = S.prop("plant", "flower", { Color3.fromRGB(255, 120, 200), Color3.fromRGB(80, 170, 70) }, 1.6)
						S.place(f, CFrame.new(fp))
						flowers[i] = { m = f, pos = fp }
						rec.props[#rec.props + 1] = f
					end
					S.seq({ { 0.8, function()
						if not S.alive(rec) then
							return
						end
						S.remove(bomb)
						S.say(stop + UP * 3, "PFFFT!", c, 1.2)
						S.fx("cloud", { pos = stop, r = R, c = c, time = 2.5 })
						S.show("smoke", stop, { c = c, n = 8, r = R * 0.7 })
						-- i fiori appassiscono
						for i = 1, #flowers do
							local fl = flowers[i]
							local tilt = (i % 2 == 0) and 1 or -1
							S.anim(0.9, function(a)
								if fl.m.Parent then
									S.place(fl.m, CFrame.new(fl.pos) * CFrame.Angles(tilt * a * 1.3, 0, 0))
									for _, p in ipairs(fl.m:GetDescendants()) do
										if p:IsA("BasePart") then
											p.Color = p.Color:Lerp(DRY, 0.12)
										end
									end
								end
							end, function()
								if fl.m.Parent then
									S.fade(fl.m, 0.8)
								end
							end)
						end
						-- domino: dal piu' vicino al piu' lontano, uno ogni 0,3 s
						local list = S.targets(u.team, stop, R)
						table.sort(list, function(x, y)
							return (G.pos(x.u) - stop).Magnitude < (G.pos(y.u) - stop).Magnitude
						end)
						local done = {}
						for i = 1, #list do
							local o = list[i].u
							S.seq({ { (i - 1) * 0.3, function()
								faint(rec, u, o, stop, 9 * k, done, 1)
							end } })
						end
					end } })
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			run(rec, dir or S.dir(S.owner(rec)))
		end,
		onEnd = function(rec)
			for _, m in ipairs(rec.props or {}) do
				S.remove(m, 0.6)
			end
		end,
	}
end
