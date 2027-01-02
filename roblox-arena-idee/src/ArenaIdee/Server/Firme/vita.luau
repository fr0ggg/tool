-- VITA (stella T, buff): la barra della vita si riempie, rigeneri e guarisci insieme, come sempre. In piu'
-- sotto il nemico si apre uno stagno verde (il cerchio e' l'avviso) e dentro nuotano in tondo tre GIRINI.
-- "CRESCONO!": in un lampo spuntano le zampette, si gonfiano e diventano tre RANOCCHIE. Una dopo l'altra
-- saltano fuori dall'acqua e gli piombano addosso, "CRA!", "CRA!", "CRAAA!", poi saltellano via felici:
-- "QUESTA SI' CHE E' VITA!". Lo stagno si asciuga e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POND = Color3.fromRGB(70, 170, 150)
	local FROG = Color3.fromRGB(90, 200, 70)
	local TAD = Color3.fromRGB(45, 60, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local N = 3

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or FROG
		local c = G.fxColor(item.fx, cF)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = POND, transp = 0.2, life = L, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		S.anim(0.3, function(a)
			local s = 1 + 10 * S.ease.out(a)
			pond.Size = Vector3.new(0.2, s, s)
		end)
		S.warn(P, 5, 0.8, c)
		local body, tail, legs, eyes = {}, {}, {}, {}
		local fr = {}
		for i = 1, N do
			body[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 1.1), color = TAD, life = L })
			tail[i] = S.part({ size = Vector3.new(0.15, 0.5, 1.3), color = TAD, life = L })
			legs[i] = {}
			for j = 1, 2 do
				legs[i][j] = S.part({ size = Vector3.new(0.3, 0.3, 0.9), color = cF, transp = 1, life = L })
			end
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, transp = 1, life = L })
			fr[i] = { pos = nil, grow = 0, jump = false }
		end
		S.loop(function(dt, t)
			if not pond.Parent then
				return false
			end
			for i = 1, N do
				local f = fr[i]
				local a = t * 3 + i * (math.pi * 2 / N)
				local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
				local p = f.pos or (P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2 + UP * 0.35)
				local fw = f.fw or tang
				local s = 1 + 1.2 * f.grow
				body[i].Size = Vector3.new(0.9, 0.7, 1.1) * s
				local cf = CFrame.lookAt(p + UP * 0.2 * s, p + UP * 0.2 * s + fw)
				body[i].CFrame = cf
				tail[i].Size = Vector3.new(0.15, 0.5, 1.3 * (1 - f.grow) + 0.05)
				tail[i].CFrame = cf * CFrame.new(0, 0, 0.9 * s) * CFrame.Angles(0, math.sin(t * 20 + i) * 0.5, 0)
				for j = 1, 2 do
					legs[i][j].CFrame = cf * CFrame.new((j == 1) and -0.6 * s or 0.6 * s, -0.3 * s, 0.3 * s)
				end
				eyes[i].CFrame = cf * CFrame.new(0, 0.45 * s, -0.3 * s)
			end
			return u.alive
		end, L)
		S.seq({
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "CRESCONO!", cF, 0.6)
				S.show("sparkle", P + UP * 1.5, { c = cF })
				P = S.ground(G.pos(e))
				S.warn(P, 3.6, 1.6, c)
				for i = 1, N do
					body[i].Color = cF
					tail[i].Color = cF
					legs[i][1].Transparency = 0
					legs[i][2].Transparency = 0
					eyes[i].Transparency = 0
				end
				S.anim(0.35, function(a)
					for i = 1, N do
						fr[i].grow = S.ease.back(a)
					end
				end)
			end },
		})
		for i = 1, N do
			G.after(1.4 + (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				local b = body[i]
				local from = b.Position
				local to = P + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.8 + UP * 0.35
				fr[i].fw = G.flatDir(from, to)
				if fr[i].fw.Magnitude < 0.1 then
					fr[i].fw = Vector3.new(0, 0, -1)
				end
				S.anim(0.3, function(a)
					fr[i].pos = from:Lerp(to, a) + UP * 4 * math.sin(math.pi * a)
				end, function()
					if not u.alive then
						return
					end
					S.hit(u, P, 3.6, 3.5 * k, { knock = 8, up = 10, fx = item.fx, bag = bag })
					S.show("label", P + UP * (4 + i), { tx = (i == N) and "CRAAA!" or "CRA!", c = cF, size = 0.8 + 0.2 * i })
				end)
			end, "vita salto")
		end
		S.seq({
			{ 2.6, function()
				S.say(P + UP * 7, "QUESTA SI' CHE E' VITA!", cF, 0.8)
				for i = 1, N do
					local from = fr[i].pos or body[i].Position
					local to = from + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 7
					fr[i].fw = G.flatDir(from, to)
					S.anim(0.4, function(a)
						fr[i].pos = from:Lerp(to, a) + UP * 3 * math.sin(math.pi * a)
					end)
				end
			end },
			{ 3.0, function()
				S.fade(pond, 0.4)
				for i = 1, N do
					for _, p in ipairs({ body[i], tail[i], legs[i][1], legs[i][2], eyes[i] }) do
						S.fade(p, 0.4)
					end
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
			G.after(0.2, function()
				go(ps, item)
			end, "vita")
		end,
	}
end
