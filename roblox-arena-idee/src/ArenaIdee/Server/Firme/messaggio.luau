-- MESSAGGIO (stella T, shoot): i messaggi che trovano sempre il destinatario restano. Al primo tiro e poi
-- ogni cinque, accanto al nemico spunta un PALO DEI SEGNALI con due braccia e due bandierine a due colori,
-- come quelle dei marinai: "MESSAGGIO IN ARRIVO!". Le braccia sbracciano lettera per lettera, "C!", "I!",
-- "A!", e a ogni lettera una bandierina gli passa sopra con una sventolata (il cerchio e' l'avviso).
-- All'ultima lettera, "O!", le due bandiere gli calano addosso insieme: "FINE MESSAGGIO!", e lo spediscono via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 50, 50)
	local YEL = Color3.fromRGB(255, 210, 50)
	local POLE = Color3.fromRGB(245, 245, 245)
	local LEN = 4.6

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.messaggioT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[2] or RED
		local c2 = YEL
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 4
		local tw = -side
		local SH = Q + UP * 6.5
		local L = 3.6
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.6, 0.6), color = item.colors[1] or POLE, life = L })
		pole.CFrame = CFrame.new(Q + UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2)
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c1, life = L, pos = SH + UP * 0.8 })
		local arm, fa, fb = {}, {}, {}
		for i = 1, 2 do
			arm[i] = S.part({ size = Vector3.new(0.35, LEN, 0.35), color = item.colors[1] or POLE, life = L })
			fa[i] = S.part({ size = Vector3.new(0.12, 1.7, 0.85), color = c1, life = L })
			fb[i] = S.part({ size = Vector3.new(0.12, 1.7, 0.85), color = c2, life = L })
		end
		-- ang[i] = angolo del braccio (0 = in su, 90 = verso il nemico, 180 = in giu')
		local st = { ang = { 20, 20 } }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			for i = 1, 2 do
				local a = math.rad(st.ang[i])
				local v = UP * math.cos(a) + tw * math.sin(a)
				local n = UP * -math.sin(a) + tw * math.cos(a)
				local o = SH + d * (i == 1 and 0.5 or -0.5)
				arm[i].CFrame = CFrame.fromMatrix(o + v * (LEN / 2), d, v)
				local f = o + v * (LEN - 0.85) + n * math.sin(t * 9 + i) * 0.1
				fa[i].CFrame = CFrame.fromMatrix(f + n * 0.43, d, v)
				fb[i].CFrame = CFrame.fromMatrix(f + n * 1.28, d, v)
			end
			return u.alive
		end, L)
		local function swing(i, to, time)
			local from = st.ang[i]
			S.anim(time, function(a)
				st.ang[i] = from + (to - from) * S.ease.inOut(a)
			end)
		end
		-- una lettera: un braccio passa sopra il nemico e torna su
		local function letter(tx, i, back)
			S.show("label", SH + UP * 3, { tx = tx, c = i == 1 and c1 or c2, size = 1.1 })
			swing(i, 115, 0.22)
			G.after(0.2, function()
				if u.alive and S.alive(w) ~= false then
					S.hit(u, P, 3.2, 3 * k, { knock = 8, fx = item.fx, bag = bag })
				end
				swing(i, back, 0.25)
			end, "messaggio")
		end
		S.say(SH + UP * 3, "MESSAGGIO IN ARRIVO!", c1, 1)
		S.warn(P, 3.4, 1.0, c)
		S.seq({
			{ 0.8, function()
				letter("C!", 1, 45)
			end },
			{ 1.3, function()
				letter("I!", 2, 0)
			end },
			{ 1.8, function()
				letter("A!", 1, 160)
			end },
			{ 2.2, function()
				S.warn(P, 3.6, 0.65, c)
				swing(1, 10, 0.4)
				swing(2, 10, 0.4)
			end },
			{ 2.65, function()
				S.show("label", SH + UP * 3, { tx = "O!", c = c2, size = 1.2 })
				swing(1, 95, 0.2)
				swing(2, 95, 0.2)
			end },
			{ 2.85, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "FINE MESSAGGIO!", c1, 0.9)
				S.show("confetti", P + UP * 3, { c = c1, c2 = c2, n = 10 })
				S.hit(u, Q, 6, 8 * k, { knock = 26, up = 16, fx = item.fx, bag = bag })
			end },
			{ 3.2, function()
				S.fade(pole, 0.35)
				S.fade(cap, 0.35)
				for i = 1, 2 do
					S.fade(arm[i], 0.35)
					S.fade(fa[i], 0.35)
					S.fade(fb[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.messaggioT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
