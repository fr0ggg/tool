-- GOMITOLO (stella F, lancio): il gomitolo rotola verso il nemico srotolando un filo di lana che resta
-- legato alla tua mano. Arrivato, gli gira attorno e lo impacchetta con anelli di lana ("AGGROVIGLIATO!").
-- Il filo si tende... "TIRA!": lo strattoni verso di te e lui gira su se stesso come una trottola. Alla fine
-- spunta un gattino che si tuffa sul gomitolo ("MIAO!") e se lo porta via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CAT = Color3.fromRGB(255, 160, 60)

	local function roll(rec, spot)
		local u = S.owner(rec)
		if not (u and u.alive and u.root and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cy = item.colors[1] or Color3.fromRGB(230, 50, 70)
		local c = G.fxColor(item.fx, cy)
		local e = S.enemy(u, 45)
		local at = S.ground(e and G.pos(e) or (spot or S.front(u, 16)))
		local from = S.ground(G.pos(u) + G.flatDir(G.pos(u), at) * 2)
		local s = math.clamp(item.size or 1, 0.7, 1.8)
		local ball = S.model(item, { height = 1.4 * s })
		S.remove(ball, 4)
		S.warn(at, 4, 0.9, c)
		S.say(u.model, "VAI, GOMITOLO!", cy, 0.8)
		-- il filo: segmenti dalla mano al gomitolo, ridisegnati ogni frame
		local thread = S.part({ size = Vector3.new(0.15, 0.15, 1), color = cy, neon = true, life = 3 })
		local ballPos = from
		local pulling = false
		S.loop(function(dt, t)
			if not (u.alive and thread.Parent and S.alive(rec)) or t > 2.8 then
				S.remove(thread)
				return false
			end
			local hand = G.pos(u) + UP * 1
			local tip = ballPos + UP * 0.7
			local d = (tip - hand).Magnitude
			thread.Size = Vector3.new(pulling and 0.3 or 0.15, pulling and 0.3 or 0.15, math.max(0.2, d))
			thread.CFrame = CFrame.lookAt((hand + tip) / 2, tip)
			return true
		end, 3)
		S.anim(0.9, function(a)
			if ball.Parent then
				ballPos = S.ground(from:Lerp(at, a))
				S.place(ball, CFrame.new(ballPos + UP * 0.7 * s) * CFrame.Angles(-a * 14, 0, 0))
			end
		end)
		local victims = {}
		S.seq({
			-- impacchettato: anelli di lana che salgono
			{ 0.9, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				for i = 1, 4 do
					local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.2, 4.2), color = (i % 2 == 0) and cy or (item.colors[2] or cy), transp = 0.2, life = 1.8 })
					S.anim(0.4, function(a)
						if ring.Parent then
							ring.CFrame = CFrame.new(at + UP * (0.5 + (i - 1) * 0.9 * a + 0.3)) * CFrame.Angles(0, a * 6, math.pi / 2)
						end
					end)
				end
				S.show("label", at + UP * 5, { tx = "AGGROVIGLIATO!", c = cy })
				local _, list = S.hit(u, at, 4, 6 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					victims[#victims + 1] = list[i].u
					S.status(list[i].u, "glue", 1.4, 1, u)
				end
			end },
			-- il filo si tende (avviso), poi lo strattone
			{ 1.3, function()
				pulling = true
				S.say(G.pos(u) + UP * 3, "TIRA...", cy, 0.5)
			end },
			{ 1.85, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.say(u.model, "TIRA!", cy, 0.6)
				S.loop(function(dt, t)
					if t > 0.35 or not u.alive then
						return false
					end
					for i = 1, #victims do
						local v = victims[i]
						local d = G.pos(u) - G.pos(v)
						d = Vector3.new(d.X, 0, d.Z)
						if v.alive and d.Magnitude > 5 then
							G.pull(v, d.Unit * 40 * dt)
						end
					end
					return true
				end, 0.5)
				G.after(0.35, function()
					for i = 1, #victims do
						local v = victims[i]
						if v.alive and S.alive(rec) then
							S.hitOne(u, v, 6 * k, { knock = 8, up = 12, fx = item.fx, bag = rec })
							S.status(v, "confuse", 1.2, 1, u)
							S.show("label", v, { tx = "TROTTOLA!", c = cy })
						end
					end
				end, "firma gomitolo")
			end },
			-- il gattino arriva e si porta via il gomitolo
			{ 2.5, function()
				if not ball.Parent then
					return
				end
				local p0 = at + G.flatDir(G.pos(u), at) * 6
				local cat = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.3, 2), color = CAT, life = 1.5 })
				local ear1 = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.6, 0.5), color = CAT, life = 1.5 })
				local ear2 = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.6, 0.5), color = CAT, life = 1.5 })
				S.say(cat, "MIAO!", CAT, 0.9)
				S.anim(1.2, function(a)
					if not cat.Parent then
						return
					end
					local p = (a < 0.4) and p0:Lerp(at, a / 0.4) + UP * (1 + math.sin(a / 0.4 * math.pi) * 3) or at:Lerp(at + G.flatDir(G.pos(u), at) * 14, (a - 0.4) / 0.6) + UP
					local cf = CFrame.lookAt(p, p + G.flatDir(p0, at) * ((a < 0.4) and 1 or -1))
					cat.CFrame = cf
					ear1.CFrame = cf * CFrame.new(-0.4, 0.75, -0.6)
					ear2.CFrame = cf * CFrame.new(0.4, 0.75, -0.6)
					if a >= 0.4 and ball.Parent then
						S.place(ball, cf * CFrame.new(0, -0.2, -1.4))
					end
				end, function()
					S.remove(ball)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			G.after(0.2, function()
				roll(rec, spot)
			end, "firma gomitolo")
		end,
	}
end
