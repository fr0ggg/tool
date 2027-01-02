-- BATTUTA DA EROE (stella Q, aura): la battutina che lascia i nemici a bocca aperta resta. In piu' la tua
-- battuta esce dalla bocca come un vero fumetto gigante, bianco e tondo, con la frase scritta dentro. Il
-- fumetto vola dal nemico (cerchio d'avviso) e gli si gonfia attorno: resta chiuso li' dentro, "...", a bocca
-- aperta. Il fumetto si gonfia, si gonfia... e "POP!": scoppia e lo sbalza via tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(40, 40, 60)
	local YEL = Color3.fromRGB(255, 220, 60)
	local JOKES = {
		"LA GIUSTIZIA E' SERVITA... CON CONTORNO!",
		"SEI PROPRIO ALLA FRUTTA... MACEDONIA!",
		"OGGI IL MENU' DEL GIORNO E'... LA SCONFITTA!",
		"CATTIVO? ORA SEI UN CATTIVINO!",
		"TI SPIEGO TUTTO... A PUNTINO!",
	}

	local function quip(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[2] or WHITE
		local cY = item.colors[1] or YEL
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cW, transp = 0.1, life = L })
		local tail = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.4, 1.2), color = cW, transp = 0.1, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.1, 1.1), color = INK, life = L })
		local st = { pos = G.pos(u) + UP * 3 + d * 1.5, r = 1, wob = 0 }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local r = st.r * (1 + math.sin(t * 18) * 0.04 * st.wob)
			ball.Size = Vector3.new(r, r * 0.8, r)
			ball.CFrame = CFrame.new(st.pos)
			local F = CFrame.lookAt(st.pos, st.pos + d)
			tail.CFrame = F * CFrame.new(-r * 0.25, -r * 0.42, 0) * CFrame.Angles(math.pi, 0, 0.4)
			tail.Size = Vector3.new(0.4, r * 0.35, r * 0.3)
			rim.Size = Vector3.new(0.15, r * 1.02, r * 1.02)
			rim.CFrame = F * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		local joke = JOKES[math.random(1, #JOKES)]
		S.anim(0.35, function(a)
			st.r = 1 + 3 * S.ease.back(a)
			st.pos = G.pos(u) + UP * (3 + 2 * a) + d * 1.5
		end)
		S.show("bubble", G.pos(u) + UP * 3, { tx = joke, c = cY, dur = 1.4 })
		S.say(ball, joke, INK, 1.1)
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.warn(P, 3.5, 0.75, c)
				local p0 = st.pos
				S.anim(0.6, function(a)
					st.pos = p0:Lerp(P + UP * 3, a) + UP * math.sin(a * math.pi) * 3
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.r = 4 + 3.5 * a
				end)
				st.wob = 1
				S.show("label", P + UP * 8, { tx = "BOCCA APERTA!", c = cY, size = 1.1 })
				S.show("glyphs", P + UP * 4, { tx = "...", c = INK, n = 4, mode = "rise" })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = bag })
				S.warn(P, 4, 0.85, c)
				S.say(P + UP * 6, "CAPITA? CAPITA?", INK, 0.8)
			end },
			{ 1.35, function()
				S.anim(0.75, function(a)
					st.r = 7.5 + 2 * a
					st.wob = 1 + 3 * a
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "POP!", c = cY, size = 1.6 })
				S.show("props", P + UP * 3, { c = cW, n = 10, mode = "ball" })
				S.show("confetti", P + UP * 3, { c = cY, c2 = cW, n = 12 })
				local n, list = S.hit(u, P, 4, 6 * k, { knock = 10, up = 20, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
				S.remove(ball)
				S.remove(tail)
				S.remove(rim)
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
				quip(ps, item)
			end, "battuta_eroe")
		end,
	}
end
