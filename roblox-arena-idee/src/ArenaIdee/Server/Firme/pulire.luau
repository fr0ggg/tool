-- PULIRE (stella R, buff): la bella lavata che toglie veleni e malanni e ridà vita resta. In piu' sopra il
-- nemico compare la LISTA DELLE FACCENDE, un foglio attaccato con la calamita: "SPOLVERARE", "LAVARE",
-- "LUCIDARE". Per ogni faccenda il cerchio avvisa e un grosso SEGNO DI SPUNTA verde gli piomba addosso:
-- "FATTO!". Finita la lista il foglio si appallottola da solo e gli rimbalza in testa: "TUTTO FATTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 235)
	local INK = Color3.fromRGB(70, 80, 110)
	local TICK = Color3.fromRGB(90, 220, 110)
	local MAGNET = Color3.fromRGB(230, 60, 70)
	local CHORES = { "SPOLVERARE", "LAVARE", "LUCIDARE" }
	local PUFF = { Color3.fromRGB(190, 190, 190), Color3.fromRGB(120, 190, 255), Color3.fromRGB(255, 255, 255) }

	local function chores(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, TICK)
		local cA = item.colors[1] or Color3.fromRGB(120, 200, 255)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.6
		local C = P + d * 2 + UP * 9
		local face = CFrame.lookAt(C, C - d)
		local sheet = S.part({ size = Vector3.new(0.1, 0.1, 0.15), cf = face, color = PAPER, mat = "Fabric", life = L })
		local magnet = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), cf = face * CFrame.new(0, 2.8, -0.2), color = MAGNET, life = L })
		local lines = {}
		for i = 1, 3 do
			lines[i] = S.part({ size = Vector3.new(2.8, 0.3, 0.05), cf = face * CFrame.new(0, 1.4 - i * 1.1, -0.1), color = INK, transp = 1, life = L })
		end
		S.anim(0.3, function(a)
			local s = S.ease.back(a)
			sheet.Size = Vector3.new(4 * s + 0.1, 5.2 * s + 0.1, 0.15)
		end, function()
			for i = 1, 3 do
				lines[i].Transparency = 0
			end
		end)
		S.say(C + UP * 4, "LISTA DELLE FACCENDE!", cA, 0.8)
		-- un segno di spunta (due stecche a V) che cade dal foglio sul nemico
		local function tick(i)
			local a1 = S.part({ size = Vector3.new(0.6, 1.6, 0.6), color = c, neon = true, life = 1 })
			local a2 = S.part({ size = Vector3.new(0.6, 3.2, 0.6), color = c, neon = true, life = 1 })
			local from = C + UP * (1.4 - i * 1.1)
			local to = P + UP * 3.2
			S.anim(0.18, function(a)
				local p = from:Lerp(to, a * a)
				local cf = CFrame.lookAt(p, p - d)
				a1.CFrame = cf * CFrame.new(-0.55, -0.2, 0) * CFrame.Angles(0, 0, math.rad(40))
				a2.CFrame = cf * CFrame.new(0.55, 0.45, 0) * CFrame.Angles(0, 0, math.rad(-30))
			end, function()
				lines[i].Color = TICK
				S.show("label", P + UP * 6, { tx = "FATTO!", c = TICK, size = 0.8 + i * 0.15 })
				S.show("smoke", P + UP * 2, { c = PUFF[i], n = 3 + i })
				if u.alive then
					S.hit(u, P, 3.6, 4 * k, { knock = 4, slow = 0.8, fx = item.fx, bag = bag })
				end
				S.fade(a1, 0.3)
				S.fade(a2, 0.3)
			end)
		end
		for i = 1, 3 do
			local t0 = 0.45 + (i - 1) * 0.75
			S.seq({
				{ t0, function()
					S.say(C + UP * 3.4, i .. ". " .. CHORES[i], INK, 0.6)
					S.warn(P, 3.6, 0.6, c)
				end },
				{ t0 + 0.6, function()
					tick(i)
				end },
			})
		end
		-- il foglio si appallottola e gli cade in testa
		local ball
		S.seq({
			{ 2.75, function()
				S.warn(P, 3.6, 0.6, c)
				S.anim(0.35, function(a)
					sheet.Size = Vector3.new(4 * (1 - a) + 0.1, 5.2 * (1 - a) + 0.1, 0.15)
					for i = 1, 3 do
						lines[i].Transparency = a
					end
				end)
				S.fade(magnet, 0.3)
				ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), cf = CFrame.new(C), color = PAPER, mat = "Fabric", life = 1.6 })
				S.say(ball, "SCRUNCH!", INK, 0.5)
			end },
			{ 3.0, function()
				if ball and ball.Parent then
					S.fly(ball, C, P + UP * 3, 0.35, 3, function()
						S.show("label", P + UP * 7, { tx = "TUTTO FATTO!", c = TICK, size = 1.3 })
						S.show("sparkle", P + UP * 3, { c = cA, n = 6 })
						if u.alive then
							S.hit(u, P, 3.8, 8 * k, { knock = 25, up = 18, fx = item.fx, bag = bag })
						end
						S.fly(ball, P + UP * 3, P + d * 6 + UP * 1, 0.4, 4, function()
							S.fade(ball, 0.2)
						end)
					end)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				chores(ps, item)
			end, "pulire")
		end,
	}
end
