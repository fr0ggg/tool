-- MODALITA' FACILE (stella O, buff): i colpi ti fanno meno male e ti rigeneri, come sempre. In piu' il gioco
-- ti aiuta a mirare: tra te e il nemico si gonfiano due SPONDE morbide a strisce (la corsia e' l'avviso),
-- "MODALITA' FACILE: ATTIVATA!". Parte una pallona soffice che rimbalza da una sponda all'altra, "BOING!
-- BOING!", e arriva per forza sul nemico: "IMPOSSIBILE SBAGLIARE!". Poi fa un saltello e gli ricade in
-- testa piano piano, "PLOF!", e a te arriva un "AIUTINO!" di vita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function easy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local A0 = S.ground(G.pos(u))
		local d = G.flatDir(A0, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = A0 + d * 3
		local len = math.max(4, (P - A).Magnitude + 3)
		local mid = A + d * (len / 2)
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(150, 235, 140)
		local c = G.fxColor(item.fx, cG)
		local L = 2.8
		local bump = {}
		for i = 1, 2 do
			bump[i] = S.part({ shape = "Cylinder", size = Vector3.new(len, 0.2, 0.2), color = (i == 1) and cG or WHITE, mat = "SmoothPlastic", life = L })
		end
		local lane = S.part({ size = Vector3.new(4.4, 0.08, len), color = c, neon = true, transp = 0.6, cf = S.face(mid + UP * 0.06, d), life = 1.6 })
		local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = WHITE, mat = "SmoothPlastic", transp = 1, life = L })
		local st = { fat = 0.2, pos = A + UP * 1.3, squish = { 0, 0 } }
		S.loop(function()
			if not ball.Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local w = st.fat * (1 - 0.4 * st.squish[i])
				bump[i].Size = Vector3.new(len, w, w)
				bump[i].CFrame = S.face(mid + side * s * (2.8 + st.squish[i] * 0.3) + UP * w / 2, d) * CFrame.Angles(0, math.pi / 2, 0)
			end
			ball.CFrame = CFrame.new(st.pos)
			return u.alive
		end, L)
		S.say(u.model, "MODALITA' FACILE: ATTIVATA!", cG, 0.7)
		S.anim(0.4, function(a)
			st.fat = 0.2 + 1.4 * S.ease.back(a)
		end)
		S.warn(P, 3, 1.3, c)
		local seen = {}
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				ball.Transparency = 0
				local prev = st.pos
				local hits = 0
				S.anim(0.8, function(a)
					local wave = math.sin(a * math.pi * 3)
					st.pos = A + d * ((P - A).Magnitude * a) + side * wave * 1.5 + UP * 1.3
					local which = (wave > 0) and 1 or 2
					st.squish[1] = math.max(0, wave)
					st.squish[2] = math.max(0, -wave)
					if math.abs(wave) > 0.98 and hits < 3 then
						hits = hits + 1
						S.show("label", st.pos + side * ((which == 1) and 1 or -1) * 1.5 + UP * 3, { tx = "BOING!", c = cG, size = 0.6 })
					end
					S.sweep(u, prev, st.pos, 1.6, 7 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = bag }, seen)
					prev = st.pos
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3, 7 * k, { skip = seen, knock = 6, stun = 0.4, fx = item.fx, bag = bag })
				S.show("label", P + UP * 7, { tx = "IMPOSSIBILE SBAGLIARE!", c = cG, size = 1 })
				S.warn(P, 3, 0.65, c)
				local from = st.pos
				S.anim(0.65, function(a)
					st.pos = from:Lerp(P + UP * 1.3, a) + UP * 9 * math.sin(a * math.pi)
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLOF!", c = WHITE, size = 1.1 })
				S.fx("pop", { c = cG, pos = P + UP, r = 3 })
				S.hit(u, P, 3, 4 * k, { knock = 14, fx = item.fx, bag = bag })
				S.say(u.model, "AIUTINO!", cG, 0.6)
				S.show("sparkle", u.model, { c = cG, n = 8 })
				G.heal(u, 4 * k)
			end },
			{ 2.2, function()
				S.fade(ball, 0.3)
				S.anim(0.4, function(a)
					st.fat = 1.6 * (1 - a) + 0.05
				end, function()
					S.remove(bump[1])
					S.remove(bump[2])
				end)
			end },
		})
		S.remove(lane, 1.6)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				easy(ps, item)
			end, "modalita_facile")
		end,
	}
end
