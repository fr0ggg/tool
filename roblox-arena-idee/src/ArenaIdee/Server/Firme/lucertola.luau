-- LUCERTOLA (stella G, potere): la vita che ricresce resta. In piu' accanto a te spunta un sasso caldo e
-- ci sale una lucertola che fa le FLESSIONI per farsi vedere: "UNO! DUE! TRE!". Intanto guarda il nemico
-- e sotto di lui si accende il cerchio. Alla terza flessione apre di scatto il ventaglio colorato che ha
-- sotto il mento: un lampo arancione parte dalla gola e chi e' nel cerchio resta abbagliato e stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 170, 60)
	local FAN = Color3.fromRGB(255, 120, 30)
	local STONE = Color3.fromRGB(150, 140, 125)

	local function show(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or GREEN
		local fan = G.fxColor(item.fx, FAN)
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local face = S.dir(u, ps.aim)
		local side = Vector3.new(-face.Z, 0, face.X)
		local base = S.ground(G.pos(u) + side * 3 + face * 1.5)
		local rock = S.part({ size = Vector3.new(2.6, 0.9, 3.2), cf = S.face(base + UP * 0.45, face), color = STONE, mat = "Slate", life = 2.8 })
		-- la lucertola: corpo, testa, coda in due pezzi, quattro zampe, gli occhi e il ventaglio sotto il mento
		local body = S.part({ size = Vector3.new(0.8, 0.45, 1.8), color = c, mat = "Sand", life = 2.8 })
		local head = S.part({ size = Vector3.new(0.6, 0.45, 0.8), color = c, mat = "Sand", life = 2.8 })
		local tail1 = S.part({ size = Vector3.new(0.4, 0.3, 1.3), color = c, life = 2.8 })
		local tail2 = S.part({ size = Vector3.new(0.2, 0.2, 1.2), color = c, life = 2.8 })
		local eye = S.part({ size = Vector3.new(0.7, 0.18, 0.18), color = Color3.fromRGB(20, 20, 20), life = 2.8 })
		local dew = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.2, 0.2), color = fan, neon = true, life = 2.8 })
		local legs = {}
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.18, 0.5, 0.18), color = c, life = 2.8 })
		end
		local lift, fanA, look = 0, 0, face
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = S.face(base + UP * (1.05 + lift), look)
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 0.15 + lift * 0.3, -1.2) * CFrame.Angles(lift * 0.5, 0, 0)
			eye.CFrame = head.CFrame * CFrame.new(0, 0.12, -0.1)
			tail1.CFrame = cf * CFrame.new(math.sin(t * 6) * 0.2, -0.05, 1.5)
			tail2.CFrame = tail1.CFrame * CFrame.new(math.sin(t * 6 + 1) * 0.3, 0, 1.2)
			local d = 0.3 + fanA * 1.9
			dew.Size = Vector3.new(0.1, d, d)
			dew.CFrame = head.CFrame * CFrame.new(0, -0.25 - d * 0.35, -0.1) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 4 do
				local sx = (i % 2 == 0) and 0.5 or -0.5
				local sz = (i <= 2) and -0.6 or 0.6
				legs[i].CFrame = cf * CFrame.new(sx, -0.25 - lift * 0.5, sz)
				legs[i].Size = Vector3.new(0.18, 0.4 + lift, 0.18)
			end
			return t < 2.7
		end, 3)
		S.say(rock, "GUARDA CHE MUSCOLI!", c, 0.9)
		local P
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + face * 12)
				look = G.flatDir(base, P)
				S.warn(P, R, 1.0, fan)
			end },
		})
		-- tre flessioni: su e giu', col conteggio
		local words = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			S.seq({ { 0.1 + (i - 1) * 0.38, function()
				S.anim(0.36, function(a)
					lift = math.sin(a * math.pi) * 0.45
				end)
				S.show("label", base + UP * 3.5, { tx = words[i], c = c, size = 0.7 })
			end } })
		end
		S.seq({
			{ 1.0, function()
				S.anim(0.2, function(a)
					fanA = S.ease.back(a)
				end)
				S.show("sparkle", dew, { c = fan, n = 6 })
			end },
			{ 1.25, function()
				if not (u.alive and P and head.Parent) then
					return
				end
				S.fx("line", { big = true, c = fan, from = head.Position, to = P + UP * 2, w = 1.2 })
				S.show("flash", P + UP * 2, { c = fan, r = R + 5 })
				S.show("label", P + UP * 5, { tx = "FLASH DI GOLA!", c = fan, size = 1 })
				local _, list = S.hit(u, P, R, 10 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.show("bubble", list[j].u, { tx = "CHE COLORI!", c = fan })
				end
			end },
			{ 1.9, function()
				S.anim(0.3, function(a)
					fanA = 1 - a
				end)
				S.say(rock, "BELLO, EH?", c, 0.6)
			end },
			{ 2.4, function()
				S.fade(rock, 0.3)
				S.fade(body, 0.3)
				S.fade(head, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			show(ps, item)
		end,
	}
end
