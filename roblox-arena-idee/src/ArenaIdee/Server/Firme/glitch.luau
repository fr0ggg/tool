-- GLITCH (stella D, potere): lo scatto a pezzi normale resta. Subito dopo ti "scomponi": intorno al nemico
-- vicino compaiono tre tue copie fatte di cubetti verdi e magenta che tremolano (i nemici non sanno quale
-- sei tu). Sotto di lui si accende la zona dell'errore. Poi le copie crollano una alla volta su di lui,
-- "ERR!", "NULL!", "CRASH!": chi resta dentro si confonde e il suo corpo si stira come un'immagine rotta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 255, 120)
	local MAGENTA = Color3.fromRGB(255, 60, 220)
	local WORDS = { "ERR!", "NULL!", "CRASH!" }
	-- forma della copia: gambe, busto, braccia, testa
	local SHAPE = {
		{ Vector3.new(-0.4, 0.9, 0), Vector3.new(0.7, 1.8, 0.7) }, { Vector3.new(0.4, 0.9, 0), Vector3.new(0.7, 1.8, 0.7) },
		{ Vector3.new(0, 2.6, 0), Vector3.new(1.8, 1.7, 0.9) }, { Vector3.new(-1.3, 2.7, 0), Vector3.new(0.6, 1.5, 0.6) },
		{ Vector3.new(1.3, 2.7, 0), Vector3.new(0.6, 1.5, 0.6) }, { Vector3.new(0, 4, 0), Vector3.new(1.1, 1.1, 1.1) },
	}

	local function stretch(t, c)
		-- il corpo del nemico si "allunga": una sagoma stirata che pulsa
		local box = S.part({ size = Vector3.new(2, 5, 2), color = c, neon = true, transp = 0.55, life = 1 })
		S.anim(0.9, function(a)
			if box.Parent and t.alive then
				local h = 5 + math.abs(math.sin(a * 14)) * 5
				box.Size = Vector3.new(2 - a, h, 2 - a)
				box.CFrame = CFrame.new(G.pos(t) + UP * (h * 0.5 - 2.5))
			end
		end, function()
			S.remove(box)
		end)
	end

	local function split(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = G.fxColor(item.fx, item.colors[1] or GREEN)
		local c2 = item.colors[2] or MAGENTA
		S.show("glitch", u, { c = c1, c2 = c2, dur = 0.6 })
		S.say(u.model, "ERR0R...", c1, 0.8)
		local e = S.enemy(u, 40)
		local center = e and S.ground(G.pos(e)) or S.front(u, 10, ps.aim)
		S.warn(center, 5, 1.6, c2)
		local a0 = math.random() * math.pi * 2
		local copies = {}
		for i = 1, 3 do
			local a = a0 + i * math.pi * 2 / 3
			local base = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * 6)
			local cubes = {}
			for j = 1, #SHAPE do
				cubes[j] = S.part({ size = SHAPE[j][2], color = (j % 2 == 0) and c2 or c1, neon = true, transp = 0.2, life = 3 })
			end
			copies[i] = { base = base, cubes = cubes, on = true }
		end
		-- le copie tremolano a scatti, come un video che si blocca
		S.loop(function(dt, t)
			local any = false
			for i = 1, 3 do
				local cp = copies[i]
				if cp.on then
					any = true
					local face = S.face(cp.base, G.flatDir(cp.base, center))
					local jx = (math.floor(t * 12 + i) % 3 - 1) * 0.35
					for j = 1, #cp.cubes do
						local q = cp.cubes[j]
						if q.Parent then
							q.CFrame = face * CFrame.new(SHAPE[j][1] + Vector3.new(jx * ((j % 2 == 0) and 1 or -1), 0, 0))
						end
					end
				end
			end
			return any
		end, 3)
		-- crollano una alla volta sul centro
		for i = 1, 3 do
			S.seq({ { 0.9 + (i - 1) * 0.35, function()
				local cp = copies[i]
				cp.on = false
				for j = 1, #cp.cubes do
					local q = cp.cubes[j]
					if q.Parent then
						S.fly(q, q.Position, center + UP * (1 + j * 0.3), 0.2, 2, function()
							S.fly(q, q.Position, S.ground(center + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))) + UP * 0.4, 0.4, 3, function()
								S.fade(q, 0.3)
							end)
						end, 1)
					end
				end
				S.seq({ { 0.2, function()
					S.show("label", center + UP * 5, { tx = WORDS[i], c = (i % 2 == 0) and c2 or c1 })
					if not u.alive then
						return
					end
					local _, list = S.hit(u, center, 5, 4 * k, { knock = 8, fx = item.fx, bag = bag })
					for j = 1, #(list or {}) do
						local t = list[j].u
						S.status(t, "confuse", 1.5, 1, u)
						S.show("glitch", t, { c = c1, c2 = c2, dur = 0.8 })
						if j == 1 then
							stretch(t, (i % 2 == 0) and c2 or c1)
						end
					end
				end } })
			end } })
		end
		S.seq({ { 2.2, function()
			if u.alive then
				S.show("glitch", u, { c = c1, c2 = c2, dur = 0.4 })
				S.say(u.model, "RIAVVIO OK", c1, 0.8)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- un attimo dopo lo scatto, cosi' la mira parte da dove sei arrivato
			G.after(0.25, function()
				split(ps, item)
			end, "firma glitch")
		end,
	}
end
