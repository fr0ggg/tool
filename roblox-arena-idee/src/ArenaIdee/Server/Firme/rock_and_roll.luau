-- ROCK AND ROLL (stella P, beam): il riff distorto che frigge tutto resta. Al primo colpo e poi ogni quarto
-- il nome della musica si prende alla lettera: accanto al nemico piomba un SASSO tondo con gli occhietti e
-- una chitarrina a tracolla. Prima fa il ROCK, "ROCK! ROCK!": salta sul posto scuotendo la testa a tempo e
-- fa tremare il terreno. Poi si accende la corsia (l'avviso) e "...AND ROLL!": parte rotolando e travolge
-- il nemico, si ferma in fondo con una scivolata e alza la chitarrina: "YEAH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(130, 125, 120)
	local RED = Color3.fromRGB(220, 40, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function rock(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.rockT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cG = GREY
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 2.2 * math.clamp(item.size or 1, 0.8, 1.5)
		local A = P + side * 8
		local B = P - side * 9
		local L = 3.3
		local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cG, mat = "Slate", life = L })
		local eyes, pups = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = WHITE, life = L })
			pups[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = L })
		end
		local body = S.part({ size = Vector3.new(1.6, 1.1, 0.3), color = cR, life = L })
		local neck = S.part({ size = Vector3.new(2.2, 0.25, 0.2), color = BLACK, life = L })
		-- st.pos = centro del sasso, st.roll = quanto ha rotolato, st.bang = scuotere la testa
		local st = { pos = A + UP * 18, roll = 0, bang = 0 }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local look = CFrame.lookAt(st.pos, st.pos - side)
			ball.CFrame = look * CFrame.Angles(st.roll, 0, 0)
			local head = look * CFrame.Angles(math.sin(t * 18) * st.bang, 0, 0)
			for i = 1, 2 do
				local x = (i == 1) and -0.6 or 0.6
				local ce = head * CFrame.new(x, R * 0.35, -R * 0.85)
				eyes[i].CFrame = ce
				pups[i].CFrame = ce * CFrame.new(0, 0, -0.3)
			end
			body.CFrame = head * CFrame.new(0.4, -R * 0.3, -R * 0.95) * CFrame.Angles(0, 0, 0.5)
			neck.CFrame = body.CFrame * CFrame.new(1.7, 0, 0)
			return true
		end, L)
		S.warn(S.ground(A), R + 1, 0.55, c)
		S.anim(0.55, function(a)
			st.pos = (A + UP * 18):Lerp(A + UP * R, a * a)
		end, function()
			S.fx("thud", { pos = S.ground(A), r = R + 1 })
			S.say(ball, "ROCK!", cR, 0.5)
		end)
		-- ROCK! ROCK!: salta a tempo scuotendo la testa
		for i = 1, 2 do
			G.after(0.6 + (i - 1) * 0.4, function()
				st.bang = 0.5
				S.anim(0.35, function(a)
					st.pos = A + UP * (R + 2.5 * 4 * a * (1 - a))
				end, function()
					S.shake(A, 0.4)
					S.show("ring", S.ground(A), { c = cR, r = 5, n = 1 })
					S.show("label", A + UP * (R + 3), { tx = "ROCK!", c = cR, size = 0.9 })
				end)
			end, "rock salto")
		end
		-- la corsia accesa e' l'avviso
		G.after(0.9, function()
			if not u.alive then
				return
			end
			local mid = (A + B) / 2
			S.part({ size = Vector3.new(R * 2, 0.1, (A - B).Magnitude), color = c, neon = true, transp = 0.55, life = 0.8, cf = CFrame.lookAt(S.ground(mid) + UP * 0.08, S.ground(mid) + UP * 0.08 + side) })
			S.warn(P, R + 1.5, 0.8, c)
		end, "rock corsia")
		G.after(1.7, function()
			if not u.alive then
				return
			end
			st.bang = 0
			S.show("label", P + UP * 7, { tx = "...AND ROLL!", c = WHITE, size = 1.2 })
			local seen = {}
			local prev = st.pos
			local from = A + UP * R
			S.anim(0.5, function(a)
				st.pos = from:Lerp(B + UP * R, a)
				st.roll = -a * ((A - B).Magnitude / R)
				S.sweep(u, prev, st.pos, R + 0.6, 9 * k, { knock = 18, up = 8, fx = item.fx, bag = bag }, seen)
				prev = st.pos
			end, function()
				S.show("smoke", S.ground(B), { c = Color3.fromRGB(200, 190, 170), n = 5 })
				S.say(ball, "YEAH!", cR, 0.7)
				S.show("confetti", B + UP * 3, { c = cR, c2 = BLACK, n = 10 })
				st.bang = 0.3
			end)
		end, "rock roll")
		G.after(2.8, function()
			S.fade(ball, 0.4)
			S.fade(body, 0.4)
			S.fade(neck, 0.4)
			for i = 1, 2 do
				S.fade(eyes[i], 0.4)
				S.fade(pups[i], 0.4)
			end
		end, "rock via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.rockT or 0) then
				return
			end
			G.after(0.1, function()
				rock(ps, item, w)
			end, "rock_and_roll")
		end,
	}
end
