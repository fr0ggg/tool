-- PENNA TOUCH (stella O, melee): le stoccate velocissime restano. Al primo colpo e poi ogni cinque una
-- PENNINA gigante vola sopra il nemico e gli scarabocchia attorno un cerchio storto e tremolante,
-- "SCARABOCCHIO...". Lo schermo ci pensa un attimo e "FORMA RICONOSCIUTA: CERCHIO!": lo scarabocchio
-- diventa un anello perfetto che si stringe e lo blocca. Poi la penna fa "TAP TAP!" e lo zoom lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(70, 200, 255)
	local N = 12

	local function draw(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.penT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local cI = G.fxColor(item.fx, INK)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local segs, jit = {}, {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.35, 0.35, 2.2), color = cI, neon = true, transp = 1, life = L })
			jit[i] = (math.random() - 0.5) * 2.4
		end
		local pen = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 0.6, 0.6), color = cP, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(60, 60, 70), life = L })
		local st = { r = 4.2, mess = 1, drawn = 0, ang = 0, penOn = true, penPos = G.pos(u) + UP * 4 }
		S.loop(function(dt, t)
			if st.done or not (pen.Parent and u.alive) then
				return false
			end
			for i = 1, N do
				local a0 = (i - 1) / N * math.pi * 2
				local a1 = i / N * math.pi * 2
				local r0 = st.r + jit[i] * st.mess
				local r1 = st.r + jit[(i % N) + 1] * st.mess
				local p0 = P + Vector3.new(math.cos(a0) * r0, 1.2 + jit[i] * 0.2 * st.mess, math.sin(a0) * r0)
				local p1 = P + Vector3.new(math.cos(a1) * r1, 1.2, math.sin(a1) * r1)
				local len = (p1 - p0).Magnitude
				segs[i].Size = Vector3.new(0.35, 0.35, len + 0.3)
				segs[i].CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
				segs[i].Transparency = (i <= st.drawn) and 0 or 1
			end
			if st.penOn then
				local tp = st.penPos
				local mid = tp + Vector3.new(0.6, 2.2, 0.4).Unit * 2.4
				pen.CFrame = CFrame.lookAt(mid, tp) * CFrame.Angles(0, math.pi / 2, 0)
				tip.CFrame = CFrame.new(tp)
			end
			return true
		end, L)
		S.say(P + UP * 6, "SCARABOCCHIO...", cP, 0.6)
		S.warn(P, 4.6, 0.85, cI)
		-- la penna gira attorno al nemico e disegna i pezzi uno a uno
		S.anim(0.6, function(a)
			st.drawn = math.floor(a * N + 0.5)
			local ang = a * math.pi * 2
			local r = st.r + jit[math.max(1, st.drawn)] * st.mess
			st.penPos = P + Vector3.new(math.cos(ang) * r, 1.4, math.sin(ang) * r)
		end)
		S.seq({
			{ 0.65, function()
				S.show("label", P + UP * 7, { tx = "FORMA RICONOSCIUTA: CERCHIO!", c = cI, size = 0.8 })
				st.drawn = N
				S.anim(0.2, function(a)
					st.mess = 1 - a
					st.r = 4.2 - 2 * S.ease.out(a)
				end)
				st.penPos = P + UP * 6
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.show("ring", P + UP * 1.2, { c = cI, r = 3 })
				S.hit(u, P, 4.6, 6 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = bag })
				S.warn(P, 5, 0.6, cI)
			end },
			{ 1.0, function()
				S.anim(0.12, function(a)
					st.penPos = P + UP * (6 - 4 * a)
				end, function()
					S.show("label", P + UP * 6, { tx = "TAP", c = cP, size = 0.7 })
					S.anim(0.12, function(a)
						st.penPos = P + UP * (2 + 4 * a)
					end)
				end)
			end },
			{ 1.3, function()
				S.anim(0.12, function(a)
					st.penPos = P + UP * (6 - 4 * a)
				end, function()
					S.show("label", P + UP * 7, { tx = "TAP TAP! ZOOM!", c = cI, size = 1.1 })
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.r = 2.2 + 8 * S.ease.out(a)
				end)
				S.fx("pulse", { c = cI, pos = P + UP, r = 6 })
				S.hit(u, P, 5, 6 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				st.done = true
				for i = 1, N do
					S.fade(segs[i], 0.3)
				end
				S.fly(pen, pen.Position, G.pos(u) + UP * 3, 0.4, 3)
				S.fade(pen, 0.5)
				S.fade(tip, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.penT or 0) then
				return
			end
			draw(ps, item, w)
		end,
	}
end
