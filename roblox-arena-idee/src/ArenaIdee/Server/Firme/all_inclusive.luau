-- BRACCIALETTO ALL INCLUSIVE (stella P, buff): la vita sale da sola e picchi piu' forte, come sempre. In piu'
-- un braccialetto gigante giallo fosforescente vola sopra il nemico e gira come un'insegna: "TUTTO
-- COMPRESO!". Dal braccialetto cade di tutto, una cosa alla volta e ognuna col suo cerchio: un gelato
-- gigante ("SPLOF!"), un pallone ("BOING!") e una ciambella gonfiabile che gli si infila attorno ("E ANCHE
-- QUESTO!"). Alla fine scende il braccialetto stesso, "CLIC!", e lo fa saltare via: "BUONA VACANZA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = Color3.fromRGB(230, 255, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local CONE = Color3.fromRGB(215, 160, 90)
	local PINK = Color3.fromRGB(255, 150, 190)
	local BLUE = Color3.fromRGB(70, 150, 240)
	local SEG = 8

	local function band(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cN = item.colors[1] or NEON
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(e))
		local L = 4.4
		local segs = {}
		for i = 1, SEG do
			segs[i] = S.part({ size = Vector3.new(1, 0.9, 2.5), color = cN, neon = true, life = L })
		end
		local tag = S.part({ size = Vector3.new(1.2, 1.4, 1.4), color = cW, life = L })
		local st = { pos = G.pos(u) + UP * 5, r = 2.4, ang = 0, tilt = 1.2 }
		S.loop(function(dt, t)
			if not tag.Parent then
				return false
			end
			st.ang = st.ang + dt * 2.5
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.ang, 0) * CFrame.Angles(st.tilt, 0, 0)
			for i = 1, SEG do
				local a = i * 2 * math.pi / SEG
				segs[i].CFrame = cf * CFrame.Angles(0, a, 0) * CFrame.new(st.r, 0, 0)
			end
			tag.CFrame = cf * CFrame.new(st.r + 0.6, 0, 0)
			return u.alive
		end, L)
		S.say(st.pos + UP * 3, "TUTTO COMPRESO!", cN, 0.8)
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(P + UP * 10, S.ease.out(a))
			st.r = 2.4 + 0.8 * a
			st.tilt = 1.2 * (1 - a)
		end)
		local top = P + UP * 9
		-- una cosa che cade dal braccialetto: avviso, caduta, colpo
		local function drop(parts, offs, word, col, dmg, opts, after)
			S.warn(P, 3, 0.7, c)
			G.after(0.45, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					local p = top:Lerp(P + UP * 1.2, a * a)
					for i = 1, #parts do
						parts[i].CFrame = CFrame.new(p) * offs[i]
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = word, c = col, size = 1.2 })
					S.hit(u, P, 3, dmg, opts)
					if after then
						after()
					end
				end)
			end)
		end
		local hide = CFrame.new(0, -500, 0)
		local cone = S.part({ size = Vector3.new(1.2, 2.2, 1.2), color = CONE, cf = hide, life = L })
		local scoop = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = PINK, cf = hide, life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = BLUE, cf = hide, life = L })
		local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.5, 2.5), color = cW, cf = hide, life = L })
		local ring = {}
		local roffs = {}
		for i = 1, 6 do
			ring[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = (i % 2 == 0) and cW or Color3.fromRGB(255, 120, 60), cf = hide, life = L })
			local a = i * math.pi / 3
			roffs[i] = CFrame.new(math.cos(a) * 2.2, 0, math.sin(a) * 2.2)
		end
		S.seq({
			{ 0.55, function()
				drop({ cone, scoop }, { CFrame.new(0, 0, 0), CFrame.new(0, 1.6, 0) }, "SPLOF!", PINK, 4 * k, { knock = 2, slow = 1, fx = item.fx, bag = bag }, function()
					S.fade(cone, 0.4)
					S.fade(scoop, 0.4)
				end)
			end },
			{ 1.35, function()
				drop({ ball, stripe }, { CFrame.new(0, 0, 0), CFrame.Angles(0, 0, math.pi / 2) }, "BOING!", BLUE, 4 * k, { knock = 4, up = 14, fx = item.fx, bag = bag }, function()
					local b0 = P + UP * 1.2
					S.anim(0.6, function(a)
						local p = b0 + UP * math.sin(a * math.pi) * 7 + Vector3.new(a * 6, 0, 0)
						ball.CFrame = CFrame.new(p)
						stripe.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
					end, function()
						S.fade(ball, 0.3)
						S.fade(stripe, 0.3)
					end)
				end)
			end },
			{ 2.15, function()
				drop(ring, roffs, "E ANCHE QUESTO!", Color3.fromRGB(255, 120, 60), 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				S.warn(P, 3.5, 0.7, c)
				local p0 = st.pos
				S.anim(0.55, function(a)
					st.pos = p0:Lerp(P + UP * 1.5, a * a)
					st.r = 3.2 - 1.2 * a
				end)
			end },
			{ 3.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CLIC!", c = cN, size = 1.1 })
				S.show("confetti", P + UP * 3, { c = cN, c2 = PINK, n = 14 })
				S.say(P + UP * 5, "BUONA VACANZA!", cW, 0.8)
				S.hit(u, P, 3.5, 6 * k, { knock = 10, up = 26, fx = item.fx, bag = bag })
				local p0 = st.pos
				S.anim(0.5, function(a)
					st.pos = p0 + UP * 9 * S.ease.out(a)
					st.r = 2 + 2 * a
				end)
				for i = 1, SEG do
					S.fade(segs[i], 0.5)
				end
				S.fade(tag, 0.5)
				for i = 1, 6 do
					S.fade(ring[i], 0.4)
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
				band(ps, item)
			end, "all_inclusive")
		end,
	}
end
