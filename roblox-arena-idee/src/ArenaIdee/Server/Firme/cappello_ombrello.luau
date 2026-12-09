-- CAPPELLO OMBRELLO (stella O, shield): l'ombrellino sulla testa ti ripara da tutto, come sempre. In piu'
-- sopra di te arriva una nuvoletta che piove, "PIOVE? IO SONO ASCIUTTO!", ma una folata, "FIUUU!", gira
-- l'ombrellino al contrario, "FLOP!": adesso e' una ciotola e si riempie di pioggia ("PIENO!"). Allora
-- il cappello si stacca, vola sopra il nemico (il cerchio e' l'avviso) e gli rovescia addosso tutta
-- l'acqua: "SPLASH!". Poi si rigira dritto e torna in testa: "ASCIUTTO COME SEMPRE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local CLOUD = Color3.fromRGB(150, 160, 175)
	local WATER = Color3.fromRGB(80, 160, 255)

	local function brolly(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, WATER)
		local L = 3.6
		local canopy = S.part({ shape = "Ball", size = Vector3.new(4, 1.3, 4), color = c1, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 4.1, 4.1), color = c2, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c2, life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.2, 0.2), color = c2, life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = WATER, transp = 0.2, life = L })
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.6, 2.2), color = CLOUD, transp = 0.1, life = 1.9 })
		end
		-- flip: 0 dritto, 1 rovesciato (ciotola); tilt: rovesciare l'acqua
		local st = { pos = nil, flip = 0, tilt = 0, fill = 0, home = true }
		S.loop(function(dt, t)
			if not canopy.Parent then
				return false
			end
			if st.home then
				if not (u.alive and u.root) then
					return true
				end
				st.pos = u.root.Position + UP * 3.3
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.tilt, t * 1.5, 0) * CFrame.Angles(math.pi * st.flip, 0, 0)
			canopy.CFrame = cf
			rim.CFrame = cf * CFrame.new(0, -0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			tip.CFrame = cf * CFrame.new(0, 0.7, 0)
			stick.CFrame = cf * CFrame.new(0, -0.8, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local f = st.fill
			pool.Size = Vector3.new(0.2, 3.6 * f + 0.1, 3.6 * f + 0.1)
			pool.CFrame = CFrame.new(st.pos) * CFrame.Angles(st.tilt, 0, 0) * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
			if puffs[1].Parent and u.alive then
				local top = G.pos(u) + UP * 9
				for i = 1, 3 do
					puffs[i].CFrame = CFrame.new(top + Vector3.new((i - 2) * 1.5, (i == 2) and 0.4 or 0, 0))
				end
			end
			return true
		end, L)
		S.say(u.model, "PIOVE? IO SONO ASCIUTTO!", c1, 0.8)
		local P
		S.seq({
			{ 0.2, function()
				if u.alive then
					S.show("glyphs", G.pos(u) + UP * 8, { tx = "'", c = WATER, n = 8 })
				end
			end },
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.show("label", G.pos(u) + UP * 6.5, { tx = "FIUUU! FLOP!", c = CLOUD, size = 0.9 })
				S.anim(0.25, function(a)
					st.flip = S.ease.back(a)
				end)
				S.show("meter", G.pos(u) + UP * 7, { tx = "PIOGGIA", c = WATER, dur = 0.6 })
				S.anim(0.65, function(a)
					st.fill = a
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				S.warn(P, 4.5, 1.2, c)
			end },
			{ 1.3, function()
				if not (u.alive and P) then
					return
				end
				S.say(canopy, "PIENO!", WATER, 0.5)
				for i = 1, 3 do
					S.fade(puffs[i], 0.3)
				end
				st.home = false
				local from = st.pos
				S.anim(0.7, function(a)
					st.pos = from:Lerp(P + UP * 6, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
				end)
			end },
			{ 2.0, function()
				S.anim(0.2, function(a)
					st.tilt = a * 2.2
				end)
			end },
			{ 2.2, function()
				if not (u.alive and P) then
					return
				end
				st.fill = 0
				S.show("label", P + UP * 7, { tx = "SPLASH!", c = WATER, size = 1.4 })
				S.fx("geyser", { c = WATER, pos = P, r = 4.5 })
				S.show("props", P + UP * 2, { mode = "ball", c = WATER, c2 = Color3.new(1, 1, 1), n = 12, size = 0.4 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 11 * k, { knock = 12, up = 5, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.anim(0.3, function(a)
					st.tilt = 2.2 * (1 - a)
					st.flip = 1 - a
				end)
				local from = st.pos
				S.anim(0.7, function(a)
					if u.alive and u.root then
						st.pos = from:Lerp(u.root.Position + UP * 3.3, S.ease.inOut(a))
					end
				end, function()
					st.home = true
					if u.alive then
						S.say(u.model, "ASCIUTTO COME SEMPRE!", c1, 0.4)
					end
				end)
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
				brolly(ps, item)
			end, "cappello_ombrello")
		end,
	}
end
