-- PARRUCCA (stella R, transform): la parruccona riccia e selvaggia ti trasforma in una bestia, come sempre.
-- In piu' la parrucca salta giu' da sola, "HOP!", mette fuori quattro zampette e corre come un batuffolo
-- curioso fino ai piedi del nemico, "TIP TIP TIP". Li' alza gli occhioni, lo vede... e si SPAVENTA: "!".
-- Trema tutta e si gonfia di paura come un gattino arruffato, sempre piu' grossa (il cerchio e' l'avviso),
-- finche' "CRESPOOO!": i riccioli scattano fuori come molle e lo sbalzano via. Poi si sgonfia, imbarazzata,
-- "...CHE FIGURA.", e torna di corsa da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 210, 60)
	local ORANGE = Color3.fromRGB(245, 130, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(30, 30, 35)
	local NC = 8

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or YELLOW
		local c2 = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = c1, mat = "Fabric", life = L })
		local curls, legs, eyes, pupils = {}, {}, {}, {}
		for i = 1, NC do
			curls[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = L })
		end
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.25, 0.8, 0.25), color = c2, mat = "Fabric", life = L })
		end
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, life = L })
			pupils[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = INK, life = L })
		end
		-- pos = punto a terra sotto il batuffolo, look = dove guarda, sz = gonfiore, run = zampette, out = riccioli sparati
		local st = { pos = S.ground(G.pos(u)) + d * 2, look = d, sz = 1, run = 0, trem = 0, eye = 1, out = 0, legsOn = true }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local r = 1.1 * st.sz
			local jig = side * math.sin(t * 60) * st.trem
			local C = st.pos + UP * (r + 0.6) + jig + UP * math.abs(math.sin(t * 18)) * 0.3 * st.run
			local sd = Vector3.new(-st.look.Z, 0, st.look.X)
			body.Size = Vector3.new(2.2, 2.2, 2.2) * st.sz
			body.CFrame = CFrame.new(C)
			for i = 1, NC do
				local ang = i * 2 * math.pi / NC
				local dirv = sd * math.cos(ang) + st.look * math.sin(ang) * 0.6 + UP * (0.35 + 0.25 * math.sin(ang * 2))
				local rr = r * (0.95 + st.out)
				curls[i].Size = Vector3.new(1.1, 1.1, 1.1) * (0.6 + 0.4 * st.sz)
				curls[i].CFrame = CFrame.new(C + dirv.Unit * rr + jig * 0.5)
			end
			for i = 1, 4 do
				local fx = (i <= 2) and 0.5 or -0.5
				local sx = (i % 2 == 0) and 0.5 or -0.5
				local swing = math.sin(t * 24 + i * 1.6) * 0.4 * st.run
				local lp = st.pos + st.look * (fx * r + swing) + sd * sx * r + UP * 0.4
				legs[i].Transparency = st.legsOn and 0 or 1
				legs[i].CFrame = CFrame.new(lp)
			end
			for i = 1, 2 do
				local sx = (i == 1) and 0.35 or -0.35
				local ep = C + st.look * r * 0.92 + sd * sx * r + UP * r * 0.25
				eyes[i].Size = Vector3.new(0.7, 0.7, 0.7) * st.eye
				eyes[i].CFrame = CFrame.new(ep)
				pupils[i].CFrame = CFrame.new(ep + st.look * 0.3 * st.eye + UP * 0.1 * st.eye)
			end
			return true
		end, L)
		S.say(u.root, "HOP!", c1, 0.4)
		-- corsetta a zig-zag fino ai piedi del nemico
		local from = st.pos
		S.anim(0.75, function(a)
			st.run = 1
			local to = P - d * 2.6
			st.pos = from:Lerp(to, a) + side * math.sin(a * math.pi * 4) * 1.2
			st.look = d
		end, function()
			st.run = 0
		end)
		S.seq({
			{ 0.25, function()
				S.say(body, "TIP TIP TIP", c2, 0.5)
			end },
			{ 0.8, function()
				-- si ferma e lo guarda: da qui il cerchio resta fermo
				if e.alive and (S.ground(G.pos(e)) - P).Magnitude < 12 then
					P = S.ground(G.pos(e))
				end
				st.pos = P - d * 2.6
				S.show("label", st.pos + UP * 4.5, { tx = "!", c = WHITE, size = 1.4 })
				S.anim(0.15, function(a)
					st.eye = 1 + 0.8 * a
				end)
				S.warn(P, 4.4, 0.85, c)
			end },
			{ 1, function()
				S.say(P + UP * 9, "BRRR...", c1, 0.5)
				st.legsOn = false
				S.anim(0.6, function(a)
					st.sz = 1 + 2.4 * a * a
					st.trem = 0.08 + 0.25 * a
				end)
			end },
			{ 1.65, function()
				st.trem = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "CRESPOOO!", c = c1, size = 1.4 })
				S.fx("pulse", { c = c, pos = P + UP * 2, r = 5 })
				S.anim(0.2, function(a)
					st.out = 1.6 * S.ease.out(a)
				end)
				local _, list = S.hit(u, P - d * 1.5, 4.6, 9 * k, { knock = 18, up = 16, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1)
				end
			end },
			{ 1.95, function()
				S.anim(0.35, function(a)
					st.sz = 3.4 - 2.4 * a
					st.out = 1.6 * (1 - a)
					st.eye = 1.8 - 0.8 * a
				end)
				S.say(P + UP * 6, "...CHE FIGURA.", c2, 0.6)
			end },
			{ 2.3, function()
				st.legsOn = true
				st.look = -d
				st.run = 1
				local p0 = st.pos
				local back = S.ground(G.pos(u))
				S.anim(0.5, function(a)
					st.pos = p0:Lerp(back, a)
				end)
				for _, p in ipairs({ body, eyes[1], eyes[2], pupils[1], pupils[2] }) do
					S.fade(p, 0.5)
				end
				for i = 1, NC do
					S.fade(curls[i], 0.5)
				end
				for i = 1, 4 do
					S.remove(legs[i], 0.5)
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
			end, "parrucca")
		end,
	}
end
