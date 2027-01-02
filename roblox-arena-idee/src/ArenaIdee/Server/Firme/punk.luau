-- PUNK (stella K, buff): la carica che ti fa picchiare piu' forte e correre di piu' resta. In piu' parte il
-- conto velocissimo "UN-DUE-TRE-QUATTRO!" e dal pavimento, da te fino al nemico, si alza un'ONDA DISTORTA
-- verde fluo a dente di sega: sbarre storte che vibrano sempre piu' alte (la corsia accesa e' l'avviso).
-- "SKRAAANG!": l'onda satura e frusta tutta la corsia, poi le sbarre volano attorno al nemico come un
-- recinto seghettato che si stringe di colpo: "FEEDBACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 255, 60)
	local BLACK = Color3.fromRGB(25, 25, 25)
	local NB = 10

	local function riff(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 50)
		local A = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (A + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(6, (Vector3.new(P.X, 0, P.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude)
		local B = A + d * dist
		local life = 3
		local lane = S.part({ size = Vector3.new(2.6, 0.1, dist), cf = S.face(A + d * (dist / 2) + UP * 0.1, d), color = c, transp = 0.6, neon = true, life = 1.5 })
		local st = { amp = 0, jit = 0, mix = 0, R = 3.6, lean = -0.35 }
		local bars = {}
		for i = 1, NB do
			bars[i] = S.part({ size = Vector3.new(0.4, 1, 0.4), color = (i % 3 == 0) and BLACK or cG, neon = i % 3 ~= 0, life = life })
		end
		S.loop(function(dt, t)
			if st.done or not bars[1].Parent then
				return false
			end
			for i = 1, NB do
				local h = 0.6 + 4.4 * st.amp
				local f = 1.5 + (dist - 1.5) * (i - 1) / (NB - 1)
				local tilt = ((i % 2 == 0) and 0.55 or -0.55) + math.sin(t * 50 + i) * st.jit
				local p1 = A + d * f + UP * (h / 2)
				local cfA = CFrame.lookAt(p1, p1 + side) * CFrame.Angles(0, 0, tilt)
				local a = i * math.pi * 2 / NB
				local p2 = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.R + UP * 2
				local cfB = CFrame.lookAt(p2, Vector3.new(P.X, p2.Y, P.Z)) * CFrame.Angles(st.lean, 0, 0)
				bars[i].Size = Vector3.new(0.4, h, 0.4)
				bars[i].CFrame = cfA:Lerp(cfB, st.mix)
			end
			return t < life - 0.1
		end, life)
		local cnt = { "UN-", "DUE-", "TRE-", "QUATTRO!" }
		for i = 1, 4 do
			G.after((i - 1) * 0.13, function()
				if u.alive then
					S.show("label", G.pos(u) + UP * (5 + i * 0.6), { tx = cnt[i], c = cG, size = 0.6 + i * 0.15 })
				end
			end, "punk conto")
		end
		S.warn(P, 4.5, 2.1, c)
		S.anim(0.75, function(a)
			st.amp = a
			st.jit = 0.25 * a
		end)
		S.seq({
			{ 0.4, function()
				S.say(bars[NB], "DISTORSIONE!", cG, 0.6)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				st.jit = 0
				S.show("label", A + d * (dist / 2) + UP * 6, { tx = "SKRAAANG!", c = cG, size = 1.2 })
				S.fx("line", { c = c, from = A + UP * 1.5, to = B + UP * 1.5, w = 1.2 })
				S.line(u, A + UP, B + UP, 2, 5 * k, { knock = 10, up = 8, fx = item.fx, bag = bag })
			end },
			{ 1.15, function()
				S.anim(0.4, function(a)
					st.mix = S.ease.out(a)
					st.amp = 1 - 0.4 * a
				end)
				S.warn(P, 4.5, 0.85, Color3.fromRGB(255, 60, 60))
			end },
			{ 1.75, function()
				S.anim(0.18, function(a)
					st.R = 3.6 - 2.4 * a
					st.lean = -0.35 - 0.6 * a
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FEEDBACK!", c = cG, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = cG, n = 10 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.5, 7 * k, { knock = 26, up = 12, stun = 0.6, fx = item.fx, bag = bag })
				st.done = true
				for i = 1, NB do
					local b = bars[i]
					if b.Parent then
						local out = P + (b.Position - P) * 4 + UP * 5
						S.fly(b, b.Position, out, 0.5, 2, function()
							S.fade(b, 0.2)
						end, 2)
					end
				end
			end },
		})
		if lane.Parent then
			S.fade(lane, 1.4)
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				riff(ps, item)
			end, "punk")
		end,
	}
end
