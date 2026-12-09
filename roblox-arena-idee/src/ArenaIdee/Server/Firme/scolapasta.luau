-- SCOLAPASTA (stella H, buff): in testa ti fa da elmo come sempre. In piu' ne spunta un secondo, gigante,
-- che vola sopra il nemico pieno di pasta appena cotta: si accende il cerchio a terra e "SCOLA!": dai
-- buchi piovono getti d'acqua bollente e spaghetti che lo inzuppano e lo lasciano appiccicato. Poi lo
-- scolapasta si capovolge e gli cade in testa: "DONG!", lo stordisce un attimo e rimbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(170, 220, 255)
	local PASTA = Color3.fromRGB(245, 215, 110)
	local N = 6

	local function strain(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[1] or Color3.fromRGB(200, 200, 210)
		local c = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local Hh = 9
		local col = S.model(item, { height = 2.6 * sz })
		S.remove(col, 3.2)
		local st = { p = G.pos(u) + UP * 3, flip = 0, pour = false }
		local streams = {}
		for i = 1, N * 2 do
			local water = i <= N
			streams[i] = S.part({ size = water and Vector3.new(0.35, 1, 0.35) or Vector3.new(0.18, 1.6, 0.18), color = water and c or PASTA, neon = water, transp = 1, life = 2.6 })
		end
		S.loop(function(dt, t)
			if not col.Parent then
				return false
			end
			-- flip = 1: la conca in alto (piena di pasta); flip = 0: come un elmo
			if not st.free then
				S.place(col, CFrame.new(st.p) * CFrame.Angles(math.pi * st.flip, t * 1.5, 0))
			end
			for i = 1, N * 2 do
				local s = streams[i]
				if st.pour then
					local a = i * 2.4 + t * 3
					local r = 0.5 + (i % 3) * 0.7
					local len = st.p.Y - P.Y
					local yy = (i <= N) and len / 2 or (len * (1 - ((t * 2 + i * 0.3) % 1)))
					s.Transparency = (i <= N) and 0.35 or 0
					s.Size = (i <= N) and Vector3.new(0.35, len, 0.35) or Vector3.new(0.18, 1.6, 0.18)
					s.CFrame = CFrame.new(P.X + math.cos(a) * r, P.Y + yy, P.Z + math.sin(a) * r) * CFrame.Angles(0.3 * math.sin(t * 8 + i), 0, 0)
				else
					s.Transparency = 1
				end
			end
			return true
		end, 3.2)
		local from = st.p
		S.say(u.model, "PASTA PRONTA!", PASTA, 0.7)
		S.anim(0.5, function(a)
			st.p = from:Lerp(P + UP * Hh, S.ease.out(a)) + UP * 4 * a * (1 - a) * 3
			st.flip = a
		end)
		S.seq({
			{ 0.5, function()
				S.warn(P, 4, 1.15, c)
				S.show("smoke", P + UP * (Hh + 1), { c = Color3.fromRGB(240, 240, 240), n = 4 })
			end },
			{ 1.25, function()
				st.pour = true
				if not u.alive then
					return
				end
				S.show("label", P + UP * (Hh + 3), { tx = "SCOLA!", c = c, size = 1.2 })
				local n, list = S.hit(u, P, 4, 6 * k, { knock = 0, burn = 1, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.3, 1, u)
					S.say(list[i].u.model, "SCOTTA!", PASTA, 0.6)
				end
			end },
			{ 1.6, function()
				if u.alive then
					S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				end
				S.warn(P, 2.6, 0.7, cS)
			end },
			-- si capovolge e gli cade in testa
			{ 1.9, function()
				st.pour = false
				local p0 = st.p
				S.anim(0.4, function(a)
					st.flip = 1 - a
					st.p = p0:Lerp(P + UP * 4.6, a * a)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "DONG!", c = cS, size = 1.3 })
				S.show("ring", P + UP * 4, { c = cS, r = 4 })
				S.hit(u, P, 2.6, 6 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
				st.free = true
				local p0 = st.p
				S.fly(col, p0, P + Vector3.new(4, 0.5, 3), 0.5, 5, nil, 2)
				S.fade(col, 0.7)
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
				strain(ps, item)
			end, "scolapasta")
		end,
	}
end
