-- GOL (stella C, arma): i tiri normali restano. Ogni terzo tiro alle tue spalle spunta da terra una
-- piccola TRIBUNA di tifosi che fa la "ola" (si alzano uno dopo l'altro con le braccia su) cantando
-- "OH! OH! OH!". Per terra si segna una corsia lunga (l'avviso) e ai tuoi piedi si gonfia un pallone
-- GIGANTE: lo calci, rotola lungo la corsia schiacciando e scaraventando via chi c'e', e in fondo
-- scoppia in coriandoli mentre la tribuna salta in piedi gridando "GOOOL!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(90, 200, 90)
	local YELLOW = Color3.fromRGB(255, 235, 80)

	local function crowd(u, item, dir)
		local back = -dir
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local center = S.ground(G.pos(u) + back * 6)
		local fans = {}
		local colors = { item.colors[1] or Color3.new(1, 1, 1), item.colors[2] or Color3.new(0, 0, 0), YELLOW }
		for i = 1, 7 do
			local off = (i - 4) * 1.6
			local p = S.ground(center + side * off - back * math.abs(off) * 0.25)
			local body = S.part({ size = Vector3.new(1, 1.6, 0.8), color = colors[(i % 3) + 1], life = 5.5 })
			local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(240, 200, 160), life = 5.5 })
			fans[i] = { body = body, head = head, p = p }
		end
		S.loop(function(dt, t)
			if t > 5.2 or not fans[1].body.Parent then
				for i = 1, #fans do
					S.fade(fans[i].body, 0.3)
					S.fade(fans[i].head, 0.3)
				end
				return false
			end
			local rise = math.min(1, t / 0.4)
			for i = 1, #fans do
				local f = fans[i]
				-- la ola: un'onda che passa da un tifoso all'altro; alla fine saltano tutti
				local wave = math.max(0, math.sin(t * 6 - i * 0.7))
				if fans.cheer then
					wave = math.abs(math.sin(t * 9 + i))
				end
				local y = -2 + 2 * rise + wave * 0.9
				local cf = S.face(f.p + UP * (0.8 + y), dir)
				f.body.CFrame = cf
				f.head.CFrame = cf * CFrame.new(0, 1.25, 0)
			end
			return true
		end, 5.5)
		return fans
	end

	local function kick(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.7, 2.5)
		local c = G.fxColor(item.fx, YELLOW)
		local tg = S.enemy(u, 45)
		local dir = tg and G.flatDir(G.pos(u), G.pos(tg)) or S.dir(u, ps.aim)
		if dir.Magnitude < 0.1 then
			dir = S.dir(u)
		end
		local fans = crowd(u, item, dir)
		S.say(fans[4].head, "OH! OH! OH!", YELLOW, 1.2)
		S.show("count", u, { n = 3, tx = "TIRO!", c = YELLOW })
		-- corsia d'avviso e pallone che si gonfia
		local R = 2.6 * size
		local LEN = 30
		local from = S.ground(G.pos(u) + dir * 2.5)
		local to = from + dir * LEN
		S.fx("line", { from = from, to = to, c = GRASS, w = R * 2 })
		for i = 1, 3 do
			S.warn(S.ground(from + dir * (LEN * i / 3)), R + 0.5, 1, c)
		end
		local ball = S.model(item, { height = 1 })
		S.place(ball, CFrame.new(from + UP * R))
		S.grow(ball, 1, 2 * R, 0.9)
		S.seq({
			{ 1.1, function()
				if not (ball.Parent and u.alive) then
					S.remove(ball)
					return
				end
				S.say(u.model, "TIROOO!", YELLOW, 0.6)
				S.fx("swing", { model = u.model, c = c })
				local seen = {}
				local last = from + UP * R
				S.loop(function(dt, t)
					local s = t * 34
					if s > LEN or not (u.alive and ball.Parent) then
						if ball.Parent then
							local p = S.cf(ball).Position
							S.show("confetti", p + UP * 2, { c = item.colors[1], c2 = YELLOW, n = 24 })
							S.show("label", p + UP * 4, { tx = "GOOOL!", c = YELLOW })
							S.fade(ball, 0.3)
						end
						fans.cheer = true
						for i = 1, #fans do
							if fans[i].head.Parent then
								S.say(fans[i].head, (i == 4) and "GOOOL!" or "!!", YELLOW, 1)
							end
						end
						return false
					end
					local p = S.ground(from + dir * s) + UP * R
					S.place(ball, CFrame.new(p) * CFrame.fromAxisAngle(Vector3.new(-dir.Z, 0, dir.X), -s / R))
					local hits = S.sweep(u, last, p, R, 13 * k, { fx = item.fx, knock = 90, up = 30, bag = w }, seen)
					for i = 1, #hits do
						S.show("label", hits[i], { tx = "VIA!", c = c })
						S.shake(p, 1)
					end
					last = p
					return true
				end, 1.5)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 0 then
				return false
			end
			return kick(ps, item, w)
		end,
	}
end
