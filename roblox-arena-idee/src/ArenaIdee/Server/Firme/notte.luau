-- NOTTE (stella E, aura): la zona buia di sempre, e in piu' sopra di te si apre un pezzo di cielo
-- notturno blu scuro con stelline che brillano e una falce di luna che ti segue. Chi resta nel cerchio
-- finisce al buio (accecato) e non vede piu' niente... tranne due occhi gialli che si accendono proprio
-- davanti a lui ("...TI VEDO") un attimo prima di ogni tuo graffio d'ombra. Al terzo la luna lampeggia
-- e il colpo e' piu' forte ("BU!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(20, 25, 70)
	local STAR = Color3.fromRGB(255, 250, 200)
	local EYE = Color3.fromRGB(255, 220, 40)
	local SHADOW = Color3.fromRGB(25, 15, 45)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function night(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local R = 14 * math.clamp(item.size or 1, 0.8, 1.4)
		local c = item.colors[1] or SKY
		local cDark = G.fxColor(item.fx, SHADOW)
		-- il cielo: disco scuro, stelle, luna a falce
		local sky = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = c, transp = 0.35, life = 4.4 })
		local moon = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = STAR, neon = true, life = 4.4 })
		local bite = S.part({ shape = "Ball", size = Vector3.new(2.3, 2.3, 2.3), color = c, life = 4.4 })
		local stars = {}
		for i = 1, 6 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = STAR, neon = true, life = 4.4 })
		end
		S.loop(function(dt, t)
			if not (u.alive and u.root and sky.Parent) then
				return false
			end
			local top = G.pos(u) + UP * 11
			sky.CFrame = CFrame.new(top) * FLAT
			moon.CFrame = CFrame.new(top + Vector3.new(R * 0.45, -1.2, 0))
			bite.CFrame = CFrame.new(top + Vector3.new(R * 0.45 + 0.8, -1.1, -0.3))
			for i = 1, #stars do
				local a = i * 1.05 + t * 0.2
				local tw = 0.35 + 0.25 * math.abs(math.sin(t * 4 + i))
				stars[i].Size = Vector3.new(tw, tw, tw)
				stars[i].CFrame = CFrame.new(top + Vector3.new(math.cos(a), 0, math.sin(a)) * R * (0.3 + 0.1 * (i % 3)) - UP * 0.4)
			end
			return true
		end, 4.4)
		S.say(u.model, "CALA LA NOTTE...", STAR, 1)
		S.show("ring", S.ground(G.pos(u)) + UP, { c = c, r = R })
		S.warn(S.ground(G.pos(u)), R, 0.6, c)
		G.after(0.6, function()
			if not u.alive then
				return
			end
			local list = S.targets(u.team, G.pos(u), R)
			for i = 1, #list do
				S.status(list[i].u, "blind", 2.6, 1, u)
				S.show("tint", list[i].u, { c = SHADOW, dur = 2.6 })
			end
		end, "notte buio")
		-- tre graffi d'ombra, ognuno annunciato dagli occhi che si accendono
		for n = 1, 3 do
			G.after(0.6 + (n - 1) * 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				local t = G.nearestEnemy(u.team, G.pos(u), R)
				if not t then
					return
				end
				local tp = S.ground(G.pos(t))
				local look = G.flatDir(tp, G.pos(u))
				local side = Vector3.new(-look.Z, 0, look.X)
				local eyes = {}
				for j = 1, 2 do
					local s = (j == 1) and 1 or -1
					eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.1, 0.6), color = EYE, neon = true, life = 0.9,
						cf = CFrame.new(tp + look * 2.2 + UP * 3 + side * 0.5 * s) })
				end
				S.anim(0.25, function(a)
					for j = 1, 2 do
						if eyes[j].Parent then
							eyes[j].Size = Vector3.new(0.6, 0.1 + 0.4 * a, 0.6)
						end
					end
				end)
				S.say(tp + UP * 5, (n == 3) and "BU!" or "...TI VEDO", EYE, 0.6)
				S.warn(tp, 2.8, 0.6, cDark)
				G.after(0.6, function()
					if not u.alive then
						return
					end
					for j = 1, 3 do
						local off = side * (j - 2) * 0.8
						S.fx("line", { from = tp + off + UP * 5 + look, to = tp + off - look + UP * 0.5, c = cDark, w = 0.3 })
					end
					if n == 3 and moon.Parent then
						S.flash(moon.Position, STAR, 8)
					end
					S.hit(u, tp, 2.8, ((n == 3) and 6 or 4) * k, { knock = (n == 3) and 25 or 10, fx = item.fx, bag = bag })
					S.show("label", tp + UP * 4, { tx = "SKRITCH!", c = EYE })
				end, "notte graffio")
			end, "notte occhi")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			night(ps, item)
		end,
	}
end
