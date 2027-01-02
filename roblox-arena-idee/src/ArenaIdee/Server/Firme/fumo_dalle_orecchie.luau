-- FUMO DALLE ORECCHIE (stella M, aura): il fumo che acceca chi ti sta vicino e ti carica resta. In piu' gli
-- sbuffi che ti escono dalle orecchie, "GRRR...", si radunano sopra la tua testa e prendono la forma di un
-- grosso PUGNO DI FUMO grigio. Il pugno vola sul nemico (prima il cerchio) e gli molla un "PAFF!", poi si
-- alza, si carica e scende di martello: "PUFFONE!", in una nuvola scura. Tu intanto ti sei sfogato: "AAAH, MEGLIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(130, 130, 135)
	local RED = Color3.fromRGB(230, 60, 50)
	-- forma del pugno: palmo, quattro nocche, pollice
	local FIST = {
		{ Vector3.new(0, 0, 0), 2.6 }, { Vector3.new(-1.2, 0.9, -1.1), 1.3 }, { Vector3.new(-0.4, 1.1, -1.3), 1.3 },
		{ Vector3.new(0.4, 1.1, -1.3), 1.3 }, { Vector3.new(1.2, 0.9, -1.1), 1.3 }, { Vector3.new(1.5, -0.3, -0.6), 1.2 },
	}

	local function fume(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREY
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local L = 3.4
		local puffs, scatter = {}, {}
		for i = 1, #FIST do
			local s = FIST[i][2]
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cG, transp = 0.25, mat = "SmoothPlastic", life = L })
			local ear = (i % 2 == 0) and 1 or -1
			scatter[i] = Vector3.new(ear * (1.2 + math.random() * 1.5), 2.2 + math.random() * 1.5, math.random() * 2 - 1)
		end
		local st = { form = 0, pos = G.pos(u) + UP * 6, look = S.dir(u, ps.aim), roll = 0, grow = 0.2 }
		S.loop(function(dt, t)
			if not (puffs[1].Parent and u.alive) then
				return false
			end
			local head = G.pos(u) + UP * 2.5
			local cf = S.face(st.pos, st.look) * CFrame.Angles(st.roll, 0, 0)
			for i = 1, #FIST do
				local fistPos = (cf * CFrame.new(FIST[i][1])).Position
				local earPos = head + scatter[i] + UP * math.sin(t * 6 + i) * 0.3
				puffs[i].CFrame = CFrame.new(earPos:Lerp(fistPos, st.form))
				local s = FIST[i][2] * (st.grow + math.sin(t * 9 + i) * 0.06)
				puffs[i].Size = Vector3.new(s, s, s)
			end
			return true
		end, L)
		S.say(u.model, "GRRR...", cR, 0.7)
		for i = 0, 2 do
			G.after(i * 0.2, function()
				if u.alive then
					S.show("smoke", G.pos(u) + UP * 3, { c = cG, n = 3 })
				end
			end, "orecchie sbuffo")
		end
		S.anim(0.6, function(a)
			st.grow = 0.2 + 0.8 * a
			st.form = S.ease.inOut(a)
		end)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = st.look
		end
		st.look = d
		S.seq({
			{ 0.65, function()
				S.warn(P, 3.5, 0.75, c)
				S.say(puffs[1], "PUGNO DI FUMO!", cG, 0.6)
				local from = st.pos
				S.anim(0.25, function(a)
					st.pos = from - d * 2 * a
				end)
			end },
			{ 1.05, function()
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from:Lerp(P + UP * 2 - d * 1.5, a * a)
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PAFF!", c = cG, size = 1.1 })
				S.fx("poof", { c = cG, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3.5, 5 * k, { knock = 14, fx = item.fx, bag = bag })
			end },
			{ 1.55, function()
				S.warn(P, 4.2, 0.75, c)
				local from = st.pos
				S.anim(0.45, function(a)
					st.pos = from:Lerp(P + UP * 9, S.ease.out(a))
					st.roll = a * math.pi / 2
					st.grow = 1 + 0.4 * a
				end)
			end },
			{ 2.1, function()
				local from = st.pos
				S.anim(0.2, function(a)
					st.pos = from:Lerp(P + UP * 2, a * a)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PUFFONE!", c = cR, size = 1.4 })
				S.show("smoke", P + UP * 2, { c = Color3.fromRGB(60, 60, 65), n = 10 })
				S.show("flash", P, { c = Color3.fromRGB(40, 40, 45), r = 6 })
				S.shake(P, 0.7)
				S.hit(u, P, 4.2, 8 * k, { knock = 8, up = 10, stun = 0.5, fx = item.fx, bag = bag })
				for i = 1, #FIST do
					S.fade(puffs[i], 0.6)
				end
			end },
			{ 2.8, function()
				if u.alive then
					S.say(u.model, "AAAH, MEGLIO!", cG, 0.7)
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
				fume(ps, item)
			end, "fumo dalle orecchie")
		end,
	}
end
