-- SUPEREROE (stella B, potere): ti spunta un mantello coi colori dell'oggetto e voli (il potere
-- normale). Prima pero' l'entrata da eroe: salti in alto e atterri in ginocchio con il pugno a terra,
-- crepe a raggiera e una spinta (niente danni). Poi:
--  - PUGNO VOLANTE: il pugno si accende, sulla corsia davanti a te compaiono i cerchi e parti come un
--    proiettile a pugno teso, lasciando sagome trasparenti: chi e' sulla corsia vola via.
--  - VENTO DEL MANTELLO: il mantello si gonfia e ti gira attorno (cerchio d'avviso); un vortice di vento
--    solleva un attimo chi ti sta vicino. "MISSIONE COMPIUTA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local BLUE = Color3.fromRGB(50, 90, 220)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local WIND = Color3.fromRGB(225, 240, 255)

	local function okU(u)
		return u and u.alive and u.root and u.model and u.model.Parent
	end

	local function cracks(at, r, n)
		for i = 1, n do
			local a = i * math.pi * 2 / n + math.random() * 0.3
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			local len = r * (0.5 + math.random() * 0.5)
			local p = at + d * (len / 2) + UP * 0.08
			local cr = S.part({ size = Vector3.new(0.3, 0.1, len), cf = CFrame.lookAt(p, p + d), color = Color3.fromRGB(60, 55, 50), mat = "Slate", life = 2.2 })
			S.seq({ { 1.4, function()
				if cr.Parent then
					S.fade(cr, 0.7)
				end
			end } })
		end
	end

	local function hero(ps, item)
		local u = ps.unit
		if not okU(u) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or BLUE
		local c3 = item.colors[3] or GOLD
		local sz = math.clamp(item.size or 1, 0.7, 2)

		-- mantello (due teli) + pugno luminoso: seguono il giocatore
		local capeA = S.part({ size = Vector3.new(2, 2.6, 0.15), color = c1, mat = "Fabric", life = 6.5 })
		local capeB = S.part({ size = Vector3.new(2.2, 1.6, 0.15), color = c1, mat = "Fabric", life = 6.5 })
		local fist = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c3, neon = true, transp = 1, life = 6.5 })
		local st = { flap = 0.3, spin = 0, glow = 0 }
		S.loop(function(dt, t)
			if not (okU(u) and capeA.Parent) or t > 6.3 then
				S.remove(capeA)
				S.remove(capeB)
				S.remove(fist)
				return false
			end
			local cf = u.root.CFrame * CFrame.Angles(0, st.spin, 0)
			local wave = math.sin(t * 10) * 0.15
			local a1 = cf * CFrame.new(0, 1.2, 0.6) * CFrame.Angles(st.flap + wave, 0, 0) * CFrame.new(0, -1.3, 0)
			capeA.CFrame = a1
			capeB.CFrame = a1 * CFrame.new(0, -1.2, 0) * CFrame.Angles(st.flap * 0.8 + wave * 1.5, 0, 0) * CFrame.new(0, -0.8, 0)
			fist.CFrame = u.root.CFrame * CFrame.new(1, 0.4, -1.4)
			fist.Transparency = 1 - st.glow
			return true
		end, 6.5)

		-- 1) entrata da eroe: su, poi atterraggio in posa
		local p0 = G.pos(u)
		G.motion(u, "impulse", UP * 50)
		S.say(u.model, "C'E' BISOGNO DI ME?", c3, 1)
		S.anim(0.5, function(a)
			st.flap = 0.3 + 1.0 * a
		end)
		S.seq({
			{ 0.7, function()
				if okU(u) then
					G.motion(u, "dash", UP * -90, 0.25)
				end
			end },
			{ 0.95, function()
				if not okU(u) then
					return
				end
				local g = S.ground(G.pos(u))
				st.flap = 0.2
				cracks(g, 7 * sz, 7)
				S.fx("quake", { pos = g, r = 8 })
				S.fx("thud", { pos = g, r = 5 })
				S.show("label", g + UP * 5, { tx = "SBADABUM!", c = c3 })
				for _, e in ipairs(G.targets(u.team, g, 8)) do
					G.knock(e.u, G.flatDir(g, G.pos(e.u)) * 40 + UP * 15)
				end
			end },
			-- 2) pugno volante
			{ 1.5, function()
				if not okU(u) then
					return
				end
				local e = S.enemy(u, 40)
				local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
				local start = G.pos(u)
				local len = 30 * sz
				st.dir, st.start, st.len = d, start, len
				S.anim(0.5, function(a)
					st.glow = a
				end)
				S.say(u.model, "PUGNO VOLANTE!", c3, 0.8)
				S.fx("line", { from = start, to = start + d * len, c = c3, w = 0.2 })
				for i = 1, 4 do
					S.warn(S.ground(start + d * (len * i / 4)), 3, 0.7, c3)
				end
			end },
			{ 2.2, function()
				if not (okU(u) and st.dir) then
					return
				end
				local d, start, len = st.dir, st.start, st.len
				G.motion(u, "dash", d * (len / 0.35) + UP * 4, 0.35)
				st.flap = 1.4
				local seen = {}
				local last = start
				local ghostAt = 0
				S.anim(0.35, function(a)
					local p = start + d * (len * a)
					local hits = S.sweep(u, last, p, 2.5, 11 * k, { knock = 75, up = 20, fx = item.fx, bag = bag }, seen)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "POW!", c = c3 })
					end
					last = p
					if a >= ghostAt then
						ghostAt = a + 0.3
						local gh = S.part({ size = Vector3.new(2, 3, 1), cf = S.face(p, d), color = c2, transp = 0.6, life = 0.6 })
						S.fade(gh, 0.5)
					end
				end, function()
					st.glow = 0
					st.flap = 0.4
					S.fx("nova", { pos = start + d * len, r = 5, c = WIND })
				end)
			end },
			-- 3) vento del mantello
			{ 3.0, function()
				if okU(u) then
					S.warn(S.ground(G.pos(u)), 8, 0.7, WIND)
					S.say(u.model, "VENTO DEL MANTELLO!", WIND, 0.9)
					S.anim(0.9, function(a)
						st.spin = a * math.pi * 6
						st.flap = 1.5
					end, function()
						st.spin = 0
						st.flap = 0.3
					end)
				end
			end },
			{ 3.7, function()
				if not okU(u) then
					return
				end
				local at = G.pos(u)
				S.fx("vortex", { pos = at, r = 8, c = WIND, time = 0.8 })
				S.show("ring", S.ground(at), { c = WIND, r = 8, n = 3 })
				local n, list = S.hit(u, S.ground(at), 8, 4 * k, { knock = 35, up = 30, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "lift", 0.8, 1, u)
				end
			end },
			{ 4.6, function()
				if okU(u) then
					S.say(u.model, "MISSIONE COMPIUTA!", c3, 1.2)
					S.show("sparkle", u.model, { c = c3, n = 10 })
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
			hero(ps, item)
		end,
	}
end
