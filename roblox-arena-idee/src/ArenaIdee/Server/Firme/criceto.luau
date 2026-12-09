-- CRICETO (stella C, trasformazione): diventi piccolo piccolo e attorno a te si chiude una pallina
-- trasparente da criceto ("SQUIT!"), con le strisce che girano mentre corri. Sotto la pallina c'e'
-- sempre il suo cerchio: chi ci finisce sotto viene travolto e sbalzato via ("ROTOL!"). Alla fine la
-- pallina si apre a meta' come un guscio, le tue guance si gonfiano (barra "GUANCE") e sputi una raffica
-- di semi di girasole sui nemici vicini (un cerchietto dove cade ogni seme): "PTU PTU PTU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 240, 255)
	local CHEEK = Color3.fromRGB(245, 170, 90)
	local SEED = Color3.fromRGB(45, 40, 40)

	local function run(rec)
		local u = S.owner(rec)
		if not (u and u.alive and u.root) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CHEEK)
		local time = 4.2
		local char = u.model

		-- 1) piccolo piccolo, dentro la pallina
		if u.player and char then
			pcall(function()
				char:ScaleTo(0.5)
			end)
		end
		G.buff(u, "speed", 1.6, time)
		G.buff(u, "armor", 0.3, time)
		S.say(char, "SQUIT!", c, 0.8)
		S.fx("pop", { pos = G.pos(u), r = 3, c = GLASS })
		local R = 4.2 * math.clamp(item.size or 1, 0.8, 1.5)
		local ball = S.part({ size = Vector3.new(R, R, R), shape = "Ball", color = GLASS, mat = "Glass", transp = 0.65, life = time + 1 })
		-- quattro bottoni colorati sulla pallina: si vede che rotola
		local bands = {}
		for i = 1, 4 do
			bands[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = c, neon = true, life = time + 1 })
		end
		local roll = 0
		local last = G.pos(u)
		local hitAt = {}
		local nextWarn = 0
		S.loop(function(dt, t)
			if not (u.alive and u.root and ball.Parent and S.alive(rec)) or t > time then
				return false
			end
			local p = S.ground(G.pos(u)) + UP * (R / 2)
			local mv = Vector3.new(p.X - last.X, 0, p.Z - last.Z)
			local fw = mv.Magnitude > 0.01 and mv.Unit or Vector3.new(0, 0, -1)
			roll = roll + mv.Magnitude / (R / 2)
			last = p
			ball.CFrame = CFrame.new(p)
			-- le strisce rotolano nel verso della corsa
			local spinCF = S.face(p, fw) * CFrame.Angles(-roll, 0, 0)
			for i = 1, 4 do
				bands[i].CFrame = spinCF * CFrame.Angles(i * math.pi / 2, 0, 0) * CFrame.new(0, R / 2, 0)
			end
			-- il cerchio sotto la pallina e' sempre acceso
			if t >= nextWarn then
				nextWarn = t + 0.6
				S.warn(S.ground(p), R * 0.75, 0.65, c)
			end
			-- travolge (dopo 0,6 s dall'inizio; lo stesso nemico al massimo ogni 1,2 s)
			if t > 0.6 then
				local list = G.targets(u.team, p, R * 0.6)
				for i = 1, #list do
					local o = list[i].u
					if not hitAt[o] or t - hitAt[o] > 1.2 then
						hitAt[o] = t
						S.hitOne(u, o, 4 * k, { knock = 50, up = 30, fx = item.fx, bag = rec })
						S.show("label", G.pos(o) + UP * 3, { tx = "ROTOL!", c = c })
					end
				end
			end
			return true
		end, time + 0.2)

		-- due spinte di corsa verso il nemico: prima i cerchi sulla corsia, poi la pallina scatta
		local function rush(t0)
			local way
			S.seq({
				{ t0, function()
					if not (u.alive and u.root and S.alive(rec)) then
						return
					end
					local e = S.enemy(u, 30)
					local from = G.pos(u)
					way = e and G.flatDir(from, G.pos(e)) or S.dir(u)
					for i = 1, 3 do
						S.warn(S.ground(from + way * (i * 6)), R * 0.7, 0.6, c)
					end
					S.say(char, "SQUIT SQUIT!", c, 0.5)
				end },
				{ t0 + 0.6, function()
					if way and u.alive and u.root and S.alive(rec) then
						G.motion(u, "dash", way * (18 / 0.35), 0.35)
						S.fx("dash", { model = char, c = c })
					end
				end },
			})
		end
		rush(0.1)
		rush(2.2)

		-- 2) la pallina si apre, guance gonfie e raffica di semi
		local cheeks = {}
		S.seq({
			{ time - 0.1, function()
				if u.player and char and char.Parent then
					pcall(function()
						if math.abs(char:GetScale() - 0.5) < 0.01 then
							char:ScaleTo(1)
						end
					end)
				end
				if not ball.Parent then
					return
				end
				local p = ball.Position
				S.remove(ball)
				for i = 1, 4 do
					S.remove(bands[i])
				end
				-- due mezzi gusci che volano via
				for s = -1, 1, 2 do
					local half = S.part({ size = Vector3.new(R, R / 2, R), shape = "Ball", color = GLASS, mat = "Glass", transp = 0.6, life = 1.2 })
					S.fly(half, p, S.ground(p + Vector3.new(s * 5, 0, 2)) + UP * 0.5, 0.5, 3, function()
						S.fade(half, 0.4)
					end, 1)
				end
				S.fx("pop", { pos = p, r = 3, c = GLASS })
			end },
			{ time + 0.1, function()
				if not (u.alive and u.root and S.alive(rec)) then
					return
				end
				S.show("meter", char, { tx = "GUANCE", c = CHEEK, dur = 0.8 })
				for s = -1, 1, 2 do
					cheeks[#cheeks + 1] = S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = CHEEK, life = 1.8 })
				end
				S.anim(0.8, function(a)
					if not (u.alive and u.root) then
						return
					end
					local head = u.root.CFrame * CFrame.new(0, 1.6, -0.4)
					for i = 1, #cheeks do
						local s = (i == 1) and -1 or 1
						local d = 0.5 + 0.9 * a + math.sin(a * 30) * 0.05
						if cheeks[i].Parent then
							cheeks[i].Size = Vector3.new(d, d, d)
							cheeks[i].CFrame = head * CFrame.new(s * (0.5 + d * 0.3), -0.2, 0)
						end
					end
				end)
			end },
			{ time + 0.9, function()
				for i = 1, #cheeks do
					S.remove(cheeks[i])
				end
				if not (u.alive and u.root and S.alive(rec)) then
					return
				end
				S.say(char, "PTU PTU PTU!", c, 1)
				-- 6 semi a raffica: ognuno mira a un nemico vicino, il suo cerchietto si accende 0,55 s prima
				for i = 1, 6 do
					G.after((i - 1) * 0.15, function()
						if not (u.alive and u.root and S.alive(rec)) then
							return
						end
						local list = G.targets(u.team, G.pos(u), 24)
						local o = list[((i - 1) % math.max(1, math.min(#list, 3))) + 1]
						local spot
						if o then
							local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * ((i % 2 == 0) and 1.5 or 0)
							spot = S.ground(G.pos(o.u) + off)
						else
							spot = S.ground(G.pos(u) + S.dir(u) * (6 + i * 2))
						end
						S.warn(spot, 2, 0.55, c)
						local from = G.pos(u) + UP * 1.5
						local seed = S.part({ size = Vector3.new(0.35, 0.25, 0.7), color = SEED, life = 1 })
						S.fly(seed, from, spot + UP * 0.2, 0.55, 3, function()
							S.remove(seed)
							S.fx("pop", { pos = spot, r = 1, c = Color3.fromRGB(240, 230, 200) })
							if u.alive then
								S.hit(u, spot, 2, 3 * k, { knock = 12, fx = item.fx, bag = rec })
							end
						end, 3)
					end, "criceto semi")
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.8
			rec.expires = G.now() + 6.8
			run(rec)
		end,
		onEnd = function(rec)
			local u = S.owner(rec)
			if u and u.player and u.model and u.model.Parent then
				pcall(function()
					if math.abs(u.model:GetScale() - 0.5) < 0.01 then
						u.model:ScaleTo(1)
					end
				end)
			end
		end,
	}
end
