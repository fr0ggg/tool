-- PALLONE (stella A): "PALLA AL CENTRO..." (cinematica). Palleggi tre volte, il pallone prende fuoco
-- e lo tiri al volo: rimbalza fra i nemici come in un flipper ("BONK!"), poi alle spalle dell'ultimo
-- spunta una porta, l'ultimo tiro lo trapassa e parte la scritta "GOOOL!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 140, 40)

	local function findTarget(u, from, dir, skip)
		local best = nil
		if not skip and G.Ideas and G.Ideas.enemyInFront then
			best = G.Ideas.enemyInFront(u, from, dir, 45)
		end
		if best then
			return best
		end
		local list = G.targets(u.team, from, 30)
		for i = 1, #list do
			if list[i].u ~= skip then
				return list[i].u
			end
		end
		return nil
	end

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 3)
		local c = G.fxColor(item.fx, FIRE)
		local ball = S.model(item, { height = 1.4 * size })
		rec.model = ball
		local function foot()
			return S.ground(G.pos(u) + S.dir(u) * 2.2) + UP * 0.8 * size
		end
		S.place(ball, CFrame.new(foot()))
		S.fx("spawn", { pos = foot(), r = 2, c = item.colors[1] })
		local flame = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * size, color = c, neon = true, transp = 1, life = 9 })
		rec.flame = flame
		S.loop(function(dt, t)
			if not (S.alive(rec) and ball.Parent) then
				S.remove(flame)
				return false
			end
			flame.CFrame = CFrame.new(S.cf(ball).Position)
			if flame.Transparency < 1 then
				flame.Transparency = 0.45 + math.sin(t * 25) * 0.1
			end
			return true
		end, 9)
		local p0 = foot()
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.cine(u, {
			title = "PALLA AL CENTRO...",
			c = Color3.fromRGB(180, 255, 180),
			shots = {
				{ from = p0 + side * 4 + dir * 2 + UP * 0.3, at = p0 + UP * 1.5, t = 1.4, fov = 50 },
			},
		})
		-- 1) tre palleggi
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.42, function()
					if not (S.alive(rec) and ball.Parent and u.alive) then
						return
					end
					local f = foot()
					S.fly(ball, f, f, 0.4, 3.5 + i * 0.5, nil, 1)
					S.say(f + UP * 3, tostring(i) .. "!", Color3.new(1, 1, 1), 0.4)
				end },
			})
		end
		-- 2) flipper: ogni tratto ha l'avviso dove arrivera'
		local hits = 0
		local maxHits = 3
		local last = nil
		local function finale(at, target)
			if not (S.alive(rec) and ball.Parent and u.alive) then
				return
			end
			local tp = target and target.alive and G.pos(target) or at
			local d = G.flatDir(at, tp)
			local goalPos = S.ground(tp + d * 7)
			local goal = S.prop("sports", "goal", { Color3.fromRGB(250, 250, 250), Color3.fromRGB(230, 230, 230) }, 4.5 * size)
			rec.goal = goal
			S.place(goal, S.face(goalPos, -d))
			S.fx("spawn", { pos = goalPos, r = 4, c = Color3.new(1, 1, 1) })
			S.warn(S.ground(tp), 4, 0.6, c)
			S.say(at + UP * 3, "TIRO!", c, 0.6)
			S.seq({
				{ 0.6, function()
					if not (S.alive(rec) and ball.Parent and u.alive) then
						return
					end
					local hitp = S.ground(tp) + UP * 1.2
					S.fly(ball, at, goalPos + UP * 1.5, 0.45, 1.5, function()
						S.say(goalPos + UP * 5, "GOOOL!", Color3.fromRGB(255, 240, 90), 1.6)
						S.title(u, "GOOOL!", Color3.fromRGB(255, 240, 90))
						for i = 1, 4 do
							local a = i * 1.6
							S.fx("pop", { pos = goalPos + Vector3.new(math.cos(a) * 3, 3 + i, math.sin(a) * 3), r = 3, c = item.colors[((i - 1) % 2) + 1] })
						end
						S.fade(goal, 1.2)
						S.fade(ball, 1.2)
					end, 3)
					S.seq({
						{ 0.2, function()
							S.hit(u, hitp, 3.5, 10 * k, { knock = 80, fx = item.fx, bag = rec })
							S.fx("boom", { pos = hitp, r = 4, c = c })
						end },
					})
				end },
			})
		end
		local function leg(a, target)
			if not (S.alive(rec) and ball.Parent and u.alive) then
				return
			end
			local b = target and target.alive and (G.pos(target) + UP * 0.5) or nil
			if not b then
				finale(a, nil)
				return
			end
			S.warn(S.ground(b), 3, 0.5, c)
			S.fly(ball, a, b, 0.5, 2, function()
				if not (S.alive(rec) and ball.Parent and u.alive) then
					return
				end
				local n = S.hit(u, S.ground(b), 3, 7 * k, { knock = 30, fx = item.fx, bag = rec })
				S.fx("thud", { pos = b, r = 2 })
				S.say(b + UP * 3, n > 0 and "BONK!" or "TOC!", c, 0.6)
				hits = hits + 1
				last = target
				if hits >= maxHits then
					finale(b, target)
					return
				end
				local nt = findTarget(u, b, G.flatDir(a, b), target)
				if nt then
					leg(b, nt)
					return
				end
				-- nessun altro: rimbalza su un "respingente" a terra e torna sullo stesso
				local ang = math.random() * math.pi * 2
				local bump = S.ground(b + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 9) + UP * 0.6
				S.fx("pulse", { pos = bump, r = 2, c = c })
				S.fly(ball, b, bump, 0.35, 3, function()
					S.fx("thud", { pos = bump, r = 2 })
					S.say(bump + UP * 2, "DING!", Color3.new(1, 1, 1), 0.5)
					leg(bump, target)
				end, 2)
			end, 2)
		end
		S.seq({
			{ 1.3, function()
				if not (S.alive(rec) and ball.Parent and u.alive) then
					return
				end
				flame.Transparency = 0.45
				S.say(u.model, "AL VOLO!", c, 0.7)
				local f = foot() + UP * 2
				local t = findTarget(u, G.pos(u), S.dir(u), nil)
				if t then
					S.fx("line", { from = f, to = G.pos(t), c = c, w = 0.3 })
				end
				S.place(ball, CFrame.new(f))
				leg(f, t)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9
			rec.expires = G.now() + 9
			local u = S.owner(rec)
			run(rec, dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.flame then
				S.remove(rec.flame)
			end
			if rec.goal and rec.goal.Parent then
				S.fade(rec.goal, 0.4)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
