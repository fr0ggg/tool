-- GIRI DI CAMPO (stella P, buff): tu e gli alleati correte di piu', come sempre. In piu' attorno al nemico
-- si disegna una pista d'atletica rossa tutta tonda (la pista e' l'avviso), e tre paia di scarpe
-- da ginnastica senza nessuno dentro ci corrono intorno, sempre piu' veloci e sempre piu' strette:
-- "PRIMO GIRO!", "SECONDO GIRO!", "ULTIMO GIRO!", pestandogli i piedi a ogni passaggio. Alla fine si tende il
-- nastro del traguardo proprio su di lui e le scarpe lo sfondano: "TRAGUARDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRACK = Color3.fromRGB(200, 70, 55)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SEG = 10
	local LAPS = { { at = 0.95, tx = "PRIMO GIRO!", r = 3.2, dmg = 2 }, { at = 1.45, tx = "SECONDO GIRO!", r = 3.2, dmg = 3 } }

	local function laps(ps, item)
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
		local cS = item.colors[2] or Color3.fromRGB(60, 110, 230)
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, cS)
		local L = 3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R0 = 5.5
		local track = {}
		for i = 1, SEG do
			local an = i * math.pi * 2 / SEG
			local o = Vector3.new(math.cos(an), 0, math.sin(an))
			track[i] = S.part({ size = Vector3.new(3.6, 0.2, 1.6), cf = S.face(P + o * R0 + UP * 0.1, Vector3.new(-o.Z, 0, o.X)), color = TRACK, life = L })
		end
		local shoes = {}
		for i = 1, 6 do
			shoes[i] = S.part({ size = Vector3.new(0.7, 0.6, 1.4), color = (i % 2 == 0) and cW or cS, life = L })
		end
		local st = { ang = 0, speed = 5, r = R0 }
		S.loop(function(dt, t)
			if not shoes[1].Parent then
				return false
			end
			st.ang = st.ang + dt * st.speed
			for p = 1, 3 do
				local an = st.ang + p * math.pi * 2 / 3
				local o = Vector3.new(math.cos(an), 0, math.sin(an))
				local fw = Vector3.new(-o.Z, 0, o.X)
				for s = 0, 1 do
					local ph = math.sin(t * st.speed * 4 + s * math.pi)
					local pos = P + o * (st.r + (s - 0.5) * 0.9) + fw * (ph * 0.6) + UP * (0.4 + math.max(0, ph) * 0.6)
					shoes[(p - 1) * 2 + s + 1].CFrame = S.face(pos, fw)
				end
			end
			return true
		end, L)
		S.say(P + UP * 5, "PRONTI... VIA!", cS, 0.5)
		S.warn(P, R0, 0.9, c)
		G.after(0.9, function()
			S.warn(P, 3.2, 0.55, c)
		end, "giri avviso")
		S.anim(1.8, function(a)
			st.speed = 5 + 10 * a
			st.r = R0 - 3.3 * a
		end)
		for i = 1, #LAPS do
			local lp = LAPS[i]
			G.after(lp.at, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = lp.tx, c = cS, size = 0.9 })
				S.show("smoke", P, { c = Color3.fromRGB(220, 200, 170), n = 6, r = 4 })
				S.hit(u, P, lp.r, lp.dmg * k, { knock = 2, slow = 1, fx = item.fx, bag = bag })
			end, "giri giro")
		end
		-- ultimo giro: il nastro del traguardo
		local tape
		G.after(1.45, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "ULTIMO GIRO!", c = cW, size = 1 })
			tape = S.part({ size = Vector3.new(6, 0.25, 0.1), cf = S.face(P + UP * 2.5, d), color = cW, neon = true, life = 1.5 })
			S.warn(P, 3.6, 0.6, c)
		end, "giri nastro")
		G.after(2.05, function()
			if not u.alive then
				return
			end
			if tape and tape.Parent then
				local a = tape.Position
				S.fly(tape, a, a + side * 6 + UP * 2, 0.4, 2)
				S.fade(tape, 0.4)
			end
			S.show("label", P + UP * 6, { tx = "TRAGUARDO!", c = cS, size = 1.4 })
			S.show("confetti", P + UP * 3, { c = cS, c2 = cW, n = 14 })
			S.hit(u, P, 3.6, 8 * k, { knock = 30, up = 12, fx = item.fx, bag = bag })
		end, "giri traguardo")
		G.after(2.5, function()
			for i = 1, SEG do
				S.fade(track[i], 0.4)
			end
			for i = 1, 6 do
				S.fade(shoes[i], 0.4)
			end
		end, "giri fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				laps(ps, item)
			end, "giri_di_campo")
		end,
	}
end
