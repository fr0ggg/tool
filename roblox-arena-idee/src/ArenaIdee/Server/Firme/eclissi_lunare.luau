-- ECLISSI LUNARE (stella P, aura): il buio che acceca i nemici e ti rende piu' forte resta. In piu' sotto il
-- nemico si allarga l'OMBRA DELLA TERRA, tonda e scura come una piscina, e accanto spunta un trampolino da
-- tuffi con sopra la luna, bianca e con gli occhioni: "CHE BELLA PISCINA BUIA!". Rimbalza "UNO!", "DUE!"
-- e "TRE!": si tuffa a palla (il cerchio e' l'avviso) e mentre entra nell'ombra diventa rosso rame, "SPLASH!".
-- Poi riaffiora tutta rossa e tremante: "BRRR... SONO DIVENTATA ROSSA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(235, 238, 250)
	local COPPER = Color3.fromRGB(200, 80, 45)
	local DARK = Color3.fromRGB(30, 22, 40)
	local BOARD = Color3.fromRGB(90, 160, 220)

	local function dive(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or COPPER
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 3.2 * math.clamp(item.size or 1, 0.8, 1.3)
		local L = 3.6
		local T = P + side * 8 + UP * 11
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = item.colors[2] or DARK, transp = 0.15, life = L })
		local pillar = S.part({ size = Vector3.new(0.8, 11, 0.8), cf = CFrame.new(T + side * 0.6 - UP * 5.5), color = Color3.fromRGB(230, 230, 230), life = L })
		local board = S.part({ size = Vector3.new(1.6, 0.3, 4.4), color = BOARD, life = L })
		local moon = S.part({ shape = "Ball", size = Vector3.new(R, R, R), color = WHITE, mat = "Slate", life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(20, 20, 30), life = L })
		end
		local all = { pool, pillar, board, moon, eyes[1], eyes[2] }
		-- r = raggio della piscina, bend = trampolino piegato, hop = saltello, at = posizione della luna (nil = sul trampolino)
		local st = { r = 0.5, bend = 0, hop = 0, at = nil, eyes = true, red = 0 }
		S.loop(function(dt, t)
			if not moon.Parent then
				return false
			end
			pool.Size = Vector3.new(0.2, st.r * 2, st.r * 2)
			pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			board.CFrame = CFrame.lookAt(T, T - side) * CFrame.Angles(-st.bend, 0, 0) * CFrame.new(0, 0, -2.2)
			local tip = T + (-side * math.cos(st.bend) - UP * math.sin(st.bend)) * 4
			local mp = st.at or (tip + UP * (R / 2 + 0.2 + st.hop))
			moon.CFrame = CFrame.new(mp)
			moon.Color = WHITE:Lerp(cR, st.red)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				eyes[i].CFrame = CFrame.new(mp - d * R * 0.42 + side * sx * R * 0.18 + UP * R * 0.15)
				eyes[i].Transparency = st.eyes and 0 or 1
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.r = 0.5 + 4.5 * S.ease.out(a)
		end)
		S.say(T + UP * 4, "CHE BELLA PISCINA BUIA!", WHITE, 0.8)
		local function bounce(word, at)
			G.after(at, function()
				S.show("label", T + UP * 5, { tx = word, c = BOARD, size = 0.8 })
				S.anim(0.38, function(a)
					if a < 0.4 then
						st.bend = 0.25 * math.sin(a / 0.4 * math.pi)
						st.hop = 0
					else
						st.bend = 0
						st.hop = 1.6 * math.sin((a - 0.4) / 0.6 * math.pi)
					end
				end)
			end, "eclissi salto")
		end
		bounce("UNO!", 0.4)
		bounce("DUE!", 0.8)
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", T + UP * 5, { tx = "TRE!", c = BOARD, size = 1 })
				S.warn(P, 4.5, 0.75, c)
				local from = moon.Position
				st.eyes = false
				S.anim(0.7, function(a)
					st.at = from:Lerp(P + UP * 0.5, a) + UP * 9 * 4 * a * (1 - a) * (1 - a * 0.3)
					st.red = math.clamp((a - 0.55) / 0.4, 0, 1)
					st.bend = 0.2 * (1 - a)
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPLASH!", c = cR, size = 1.4 })
				S.show("props", P + UP * 1, { c = item.colors[2] or DARK, n = 10, mode = "ball" })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 10 * k, { knock = 6, up = 14, fx = item.fx, bag = bag })
				S.warn(P, 8, 0.55, c)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("ring", P + UP * 0.5, { c = cR, r = 8, n = 2, dur = 0.5 })
				S.hit(u, P, 8, 3 * k, { knock = 16, slow = 1.5, fx = item.fx, bag = bag })
				st.eyes = true
				S.say(P + UP * 6, "BRRR... SONO DIVENTATA ROSSA!", cR, 0.9)
				S.anim(0.9, function(a)
					st.at = P + UP * (0.5 + 7 * a) + side * math.sin(a * 20) * 0.3
				end)
			end },
			{ 3.3, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
					end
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
			G.after(0.15, function()
				dive(ps, item)
			end, "eclissi_lunare")
		end,
	}
end
