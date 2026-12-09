-- PALLONCINO A ELIO (stella R, move): ti attacchi ai palloncini e plani sull'arena, come sempre. In piu'
-- tre palloncini si staccano dal tuo mazzo e volano dondolando sopra il nemico (il cerchio avvisa). I fili
-- scendono e gli si annodano addosso: "LEGATO!", e piano piano lo sollevano da terra, "SU... SU... SU!".
-- Arrivato in alto i palloncini salutano, "NOI SALIAMO, TU SCENDI!", sciolgono il nodo e se ne volano in cielo...
-- e lui ricade giu' dove si accende il secondo cerchio: "TUMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(230, 50, 60), Color3.fromRGB(250, 210, 50), Color3.fromRGB(90, 180, 240) }
	local STRING = Color3.fromRGB(245, 245, 245)
	local N = 3

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function lift(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or COLS[3])
		local P = S.ground(G.pos(e))
		local L = 3
		local balls, strings, offs = {}, {}, {}
		for i = 1, N do
			local a = i * math.pi * 2 / N
			offs[i] = Vector3.new(math.cos(a), 0, math.sin(a)) * 1.4
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = item.colors[i] or COLS[i], mat = "Glass", life = L })
			strings[i] = S.part({ size = Vector3.new(0.1, 0.1, 1), color = STRING, life = L })
		end
		local st = { C = G.pos(u) + UP * 6, knot = G.pos(u) + UP * 2, tied = false, free = false, fly = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and balls[1].Parent) then
				return false
			end
			if st.tied and e.alive then
				st.knot = G.pos(e) + UP * 1.5
				st.C = st.knot + UP * 5
			end
			for i = 1, N do
				local B = st.C + offs[i] + UP * (math.sin(t * 3 + i * 2) * 0.4 + st.fly * (6 + i * 3))
				balls[i].CFrame = CFrame.new(B)
				local low = st.free and (B - UP * 3) or st.knot
				bar(strings[i], B - UP * 1.1, low, 0.1)
			end
			return true
		end, L)
		S.warn(P, 3.5, 0.7, c)
		local fromC, fromK = st.C, st.knot
		S.anim(0.6, function(a)
			local s = S.ease.inOut(a)
			st.C = fromC:Lerp(P + UP * 6.5, s) + UP * math.sin(a * math.pi) * 3
			st.knot = fromK:Lerp(P + UP * 1.5, s)
		end)
		S.seq({
			{ 0.7, function()
				st.tied = true
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "LEGATO!", c = COLS[1], size = 1.1 })
				local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 28, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "lift", 1.3)
				end
			end },
			{ 1.0, function()
				S.say(st.C + UP * 3, "SU... SU... SU!", COLS[2], 0.8)
				S.show("sparkle", st.knot, { c = Color3.new(1, 1, 1), n = 6, r = 2 })
			end },
			{ 1.5, function()
				local Q = S.ground(e.alive and G.pos(e) or P)
				st.Q = Q
				S.warn(Q, 4, 0.6, c)
				S.say(st.C + UP * 4, "NOI SALIAMO, TU SCENDI!", COLS[3], 0.8)
				st.tied = false
				st.free = true
				S.anim(1.2, function(a)
					st.fly = a * a
				end)
			end },
			{ 2.1, function()
				if not (u.alive and st.Q) then
					return
				end
				S.show("label", st.Q + UP * 6, { tx = "TUMP!", c = COLS[1], size = 1.3 })
				S.fx("thud", { pos = st.Q, r = 4 })
				S.hit(u, st.Q, 4, 8 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				st.on = false
				for i = 1, N do
					S.fade(balls[i], 0.4)
					S.fade(strings[i], 0.3)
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
				lift(ps, item)
			end, "palloncini_elio")
		end,
	}
end
