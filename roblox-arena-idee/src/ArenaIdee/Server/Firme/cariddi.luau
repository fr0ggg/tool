-- CARIDDI (stella I, forza): il gorgo normale resta. Al primo uso e poi ogni quarto, sotto il nemico il
-- prato diventa mare: una spirale di schiuma comincia a girare attorno a un buco scuro. Il mostro del gorgo
-- beve tre volte, come nel mito: "GLUB!" "GLUB!" "GLUB!", e a ogni sorso il buco si allarga e tira tutti
-- verso il centro. Poi rimanda indietro tutta l'acqua: "SPLOOSH!", una colonna d'acqua spara in aria chi
-- c'e' sopra e ricade in una pioggia di gocce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(235, 245, 255)
	local DEEP = Color3.fromRGB(20, 40, 90)
	local SEA = Color3.fromRGB(40, 120, 200)
	local N = 9

	local function gulp(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 34)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local sea = G.fxColor(item.fx, item.colors[1] or SEA)
		local deep = item.colors[2] or DEEP
		local P = S.ground(G.pos(e))
		local R = 6 * sz
		S.warn(P, R, 2.1, sea)
		S.say(u.model, "BEVI, GORGO!", sea, 0.9)
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = deep, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), life = 3.4 })
		local foam = {}
		for i = 1, N do
			foam[i] = S.part({ size = Vector3.new(0.5, 0.15, 1.6), color = (i % 3 == 0) and sea or FOAM, neon = i % 3 ~= 0, life = 3.4 })
		end
		local st = { hole = 1, ang = 0 }
		local function draw()
			for i = 1, N do
				local f = i / N
				local r = st.hole / 2 + 0.6 + f * (R - st.hole / 2 - 0.6)
				local a = st.ang * (1.6 - f) + f * math.pi * 3
				local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * 0.2
				local tg = Vector3.new(-math.sin(a), 0, math.cos(a))
				foam[i].CFrame = CFrame.lookAt(p, p + tg)
			end
			hole.Size = Vector3.new(0.2, st.hole, st.hole)
		end
		draw()
		S.loop(function(dt, t)
			if not (hole.Parent and u.alive) then
				return false
			end
			st.ang = st.ang + dt * (3 + t * 2)
			draw()
			return t < 2.3
		end, 2.4)
		local words = { "GLUB!", "GLUB!", "GLUB!" }
		for n = 1, 3 do
			S.seq({ { 0.55 + (n - 1) * 0.5, function()
				if not (u.alive and hole.Parent) then
					return
				end
				S.show("label", P + UP * (4 + n), { tx = words[n], c = sea, size = 0.8 + n * 0.1 })
				S.show("ring", P, { c = FOAM, r = R, dur = 0.35 })
				local from = st.hole
				S.anim(0.25, function(a)
					st.hole = from + 1.2 * sz * S.ease.back(a)
				end)
				local list = S.targets(u.team, P, R + 3)
				for i = 1, #list do
					local v = list[i].u
					local off = P - G.pos(v)
					local fl = Vector3.new(off.X, 0, off.Z)
					if fl.Magnitude > 1 then
						G.pull(v, fl.Unit * math.min(fl.Magnitude - 0.5, 2.5))
					end
				end
				S.hit(u, P, R, 2 * k, { knock = 0, slow = 0.6, fx = item.fx, bag = w })
			end } })
		end
		S.seq({ { 2.1, function()
			if not (u.alive and hole.Parent) then
				return
			end
			local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 3 * sz, 3 * sz), color = sea, transp = 0.3, mat = "Glass", life = 1.2 })
			S.anim(0.35, function(a)
				local h = 1 + 13 * S.ease.out(a)
				if col.Parent then
					col.Size = Vector3.new(h, 3 * sz, 3 * sz)
					col.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end, function()
				S.fade(col, 0.5)
			end)
			S.fx("geyser", { c = sea, pos = P, r = 3 * sz })
			S.show("label", P + UP * 12, { tx = "SPLOOSH!", c = FOAM, size = 1.4 })
			S.hit(u, P, 3.5 * sz, 9 * k, { knock = 10, up = 55, stun = 0.5, fx = item.fx, bag = w })
			S.show("glyphs", P + UP * 10, { tx = "o", c = FOAM, n = 14, mode = "rain", r = R })
			for i = 1, N do
				S.fade(foam[i], 0.6)
			end
			S.fade(hole, 0.6)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.gorgoT or -10) < 3 then
				return
			end
			w.gorgoT = G.now()
			gulp(ps, item, w)
		end,
	}
end
