-- EMAIL (stella L, shoot): l'email velocissima che passa attraverso tutti resta. Al primo colpo e poi ogni
-- quattro parte anche l'ALLEGATO: una graffetta gigante che vola girando fino al nemico (il cerchio e'
-- l'avviso) e gli si infila addosso in piedi, "ALLEGATO!", tenendolo fermo. Un attimo dopo "INVIA!": la
-- graffetta schizza via in avanti portandoselo dietro, e sparisce lontano con un "INVIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 200, 215)
	local SKY = Color3.fromRGB(90, 180, 255)

	-- il filo della graffetta: punti in piano (x lungo, y largo), poi segmenti fra un punto e l'altro
	local PTS = {}
	local function arc(cx, cy, r, a0, a1)
		for i = 1, 3 do
			local a = a0 + (a1 - a0) * i / 3
			PTS[#PTS + 1] = Vector2.new(cx + math.cos(a) * r, cy + math.sin(a) * r)
		end
	end
	PTS[1] = Vector2.new(-1.6, -0.5)
	PTS[2] = Vector2.new(2.6, -0.5)
	arc(2.6, 0.15, 0.65, -math.pi / 2, math.pi / 2)
	PTS[#PTS + 1] = Vector2.new(-3.0, 0.8)
	arc(-3.0, -0.25, 1.05, math.pi / 2, 3 * math.pi / 2)
	PTS[#PTS + 1] = Vector2.new(3.4, -1.3)
	arc(3.4, -0.1, 1.2, -math.pi / 2, math.pi / 2)
	PTS[#PTS + 1] = Vector2.new(0.8, 1.1)

	local function attach(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		w.mailBusy = G.now() + 3
		local k = S.mul(item)
		local sc = 1.4 * math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[2] or STEEL
		local cA = item.colors[1] or SKY
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 2.6
		local segs = {}
		for i = 1, #PTS - 1 do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.45, 0.45), color = cS, mat = "Metal", life = L })
		end
		local st = { cf = CFrame.new(G.pos(u) + UP * 3) }
		local function draw()
			for i = 1, #segs do
				local a = st.cf * CFrame.new(PTS[i].X * sc, PTS[i].Y * sc, 0)
				local b = st.cf * CFrame.new(PTS[i + 1].X * sc, PTS[i + 1].Y * sc, 0)
				local m = (a.Position + b.Position) / 2
				local len = (b.Position - a.Position).Magnitude
				if len > 0.05 then
					segs[i].Size = Vector3.new(len + 0.4, 0.45, 0.45)
					segs[i].CFrame = CFrame.lookAt(m, b.Position) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
		end
		local A = G.pos(u) + UP * 3
		local hover = P + UP * 9
		S.say(u.model, "ALLEGO...", cA, 0.7)
		S.warn(P, 3.5, 1.1, c)
		-- vola girando fino sopra il nemico
		S.anim(0.55, function(a)
			local p = A:Lerp(hover, a) + UP * math.sin(a * math.pi) * 5
			st.cf = S.face(p, d) * CFrame.Angles(0, math.pi / 2 + a * 4 * math.pi, 0) * CFrame.Angles(math.pi / 2, 0, 0)
			draw()
		end)
		local seen = {}
		S.seq({
			{ 0.6, function()
				-- si mette in piedi e scende sul nemico
				S.anim(0.4, function(a)
					local p = hover:Lerp(P + UP * 3.2, S.ease.out(a))
					st.cf = S.face(p, d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(math.pi / 2 * (1 - a), 0, 0) * CFrame.Angles(0, 0, math.pi / 2 * a)
					draw()
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "ALLEGATO!", c = cA, size = 1.1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = w })
				S.warn(P + d * 2, 3.5, 0.75, c)
			end },
			{ 1.3, function()
				S.say(P + UP * 7, "INVIA!", cA, 0.6)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				local from = P + UP * 3.2
				local last = from
				S.anim(0.5, function(a)
					local p = from + d * (26 * a * a) + UP * (6 * a)
					st.cf = S.face(p, d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					draw()
					if u.alive then
						S.sweep(u, last, p, 3, 7 * k, { knock = 40, up = 10, fx = item.fx, bag = w }, seen)
					end
					last = p
				end, function()
					S.show("label", from + d * 26 + UP * 9, { tx = "INVIATO!", c = cA, size = 1 })
					S.show("sparkle", from + d * 26 + UP * 6, { c = cA, n = 8 })
					for i = 1, #segs do
						S.fade(segs[i], 0.25)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.mailBusy or 0) then
				return
			end
			attach(ps, item, w)
		end,
	}
end
