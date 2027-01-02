-- CORNUCOPIA (stella I, sparo): la frutta a ventaglio che ti cura resta. Al primo tiro e poi ogni quarto
-- sopra di te compare il CORNO DELL'ABBONDANZA gigante, si inclina e "TROPPA ROBA!": una fontana di frutta
-- vola in alto e ricade in cerchio attorno al nemico. Le mele, le pere e l'uva rotolano tutte verso il
-- centro ("MACEDONIA!"), poi dal corno cade un'anguria enorme: "SPLAT!". Ogni colpo a segno ti cura un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 185, 60)
	local FRUIT = {
		Color3.fromRGB(230, 50, 45), Color3.fromRGB(255, 150, 30), Color3.fromRGB(150, 210, 60),
		Color3.fromRGB(140, 60, 170), Color3.fromRGB(255, 220, 60),
	}
	local N = 8

	local function plenty(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local gold = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 255, 140))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 6
		local function healOwner(n)
			if n and n > 0 and u.alive then
				G.heal(u, 4 * n, u)
			end
		end
		-- il corno: quattro anelli sempre piu' larghi su una curva sopra la testa
		local horn = {}
		local function hornAt(tilt)
			local o = G.pos(u) + UP * 5 - d * 1.5
			for i = 1, 4 do
				local a = (i - 1) * 0.45 + tilt
				local p = o + d * (math.sin(a) * 2.2) + UP * (math.cos(a) * 1.2 - 1.2)
				local nxt = o + d * (math.sin(a + 0.3) * 2.2) + UP * (math.cos(a + 0.3) * 1.2 - 1.2)
				horn[i].CFrame = CFrame.lookAt(p, nxt) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end
		for i = 1, 4 do
			local r = 0.5 + i * 0.35
			horn[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, r * 2, r * 2), color = gold, mat = "Metal", life = 3.4 })
		end
		hornAt(0)
		S.anim(0.4, function(a)
			if horn[1].Parent and u.alive then
				hornAt(0.6 * S.ease.back(a))
			end
		end)
		S.say(u.model, "TROPPA ROBA!", gold, 0.9)
		S.warn(P, R, 1.6, c)
		local fruits = {}
		local mouth = G.pos(u) + UP * 6 + d * 2
		for i = 1, N do
			local a = i * math.pi * 2 / N
			local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R - 0.5) + UP * 0.6
			local f = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = FRUIT[(i % #FRUIT) + 1], life = 3.4 })
			fruits[i] = { p = f, at = to }
			f.CFrame = CFrame.new(mouth)
			G.after(0.3 + i * 0.06, function()
				if f.Parent then
					S.fly(f, mouth, to, 0.6, 9, nil, 2)
				end
			end, "cornucopia frutto")
		end
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "MACEDONIA!", c = FRUIT[2], size = 1 })
				for i = 1, N do
					local f = fruits[i].p
					if f.Parent then
						S.fly(f, fruits[i].at, P + UP * 0.6, 0.3, 1, function()
							S.remove(f)
						end)
					end
				end
				healOwner(S.hit(u, P, R, 4 * k, { knock = 0, slow = 1, fx = item.fx, bag = w }))
				S.warn(P, 3.5, 0.8, FRUIT[1])
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				local melon = S.part({ shape = "Ball", size = Vector3.new(4, 3.4, 3.4), color = Color3.fromRGB(40, 130, 50), life = 1.4 })
				S.fly(melon, mouth, P + UP * 1.7, 0.6, 12, function()
					S.show("label", P + UP * 7, { tx = "SPLAT!", c = FRUIT[1], size = 1.3 })
					S.show("confetti", P + UP * 2, { c = FRUIT[1], c2 = Color3.fromRGB(40, 130, 50), n = 14 })
					S.shake(P, 0.4)
					healOwner(S.hit(u, P, 3.5, 9 * k, { knock = 18, up = 15, stun = 0.6, fx = item.fx, bag = w }))
					S.remove(melon)
				end, 1)
			end },
			{ 2.6, function()
				for i = 1, 4 do
					S.fade(horn[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.cornoT or -10) < 3 then
				return
			end
			w.cornoT = G.now()
			plenty(ps, item, w)
		end,
	}
end
