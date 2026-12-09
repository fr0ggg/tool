-- SCUDO ESAGONALE (stella S, shield): la cupola di esagoni luminosi si accende attorno a te come sempre. In
-- piu' sei esagoni si staccano dalla cupola, "STAC! STAC!", volano fino al nemico e si rizzano in piedi
-- tutt'intorno a lui: una CELLA DA FLIPPER a sei lati, come quella di un alveare (l'anello e' l'avviso).
-- Ogni lato e' un respingente: "PING! PONG! PANG!", lo rimbalzano da una parete all'altra mentre sale il
-- punteggio. Alla fine "SUPER PUNTEGGIO!": le sei pareti si stringono di colpo e si riaprono a molla, sparandolo in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local BLUE = Color3.fromRGB(40, 110, 255)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local R = 1.6

	local function cell(ps, item)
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
		local cC = item.colors[1] or CYAN
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local L = 3
		local tiles = {}
		for i = 1, 6 do
			local t = {}
			for j = 1, 3 do
				t[j] = S.part({ size = Vector3.new(R, R * 1.732, 0.3), color = cC, neon = true, transp = 0.35, life = L })
			end
			tiles[i] = t
		end
		local from = G.pos(u) + UP * 3
		local st = { go = 0, r = 4.2, lit = 0 }
		S.loop(function(dt, tt)
			if not (tiles[1][1].Parent and u.alive) then
				return false
			end
			for i = 1, 6 do
				local a = (i - 1) * math.pi / 3 + tt * 0.4
				local spot = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (R + 0.2)
				local pos = from:Lerp(spot, S.ease.out(st.go)) + UP * (4 * st.go * (1 - st.go))
				local cf = CFrame.lookAt(pos, P + UP * (R + 0.2)) * CFrame.Angles(0, 0, tt * 2 * (1 - st.go))
				local col = (st.lit == i) and WHITE or cC
				for j = 1, 3 do
					tiles[i][j].CFrame = cf * CFrame.Angles(0, 0, (j - 1) * math.pi / 3)
					tiles[i][j].Color = col
				end
			end
			return true
		end, L)
		S.say(u.model, "STAC! STAC!", cC, 0.6)
		S.anim(0.55, function(a)
			st.go = a
		end)
		S.warn(P, 4.2, 0.9, c)
		local hits = { { 1, "PING! +100" }, { 4, "PONG! +500" }, { 2, "PANG! +1000" } }
		for n = 1, 3 do
			G.after(0.65 + n * 0.33, function()
				if not u.alive then
					return
				end
				local i = hits[n][1]
				st.lit = i
				local a = (i - 1) * math.pi / 3 + (0.65 + n * 0.33) * 0.4
				local wall = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.2
				S.show("label", P + UP * (6 + n * 0.5), { tx = hits[n][2], c = cB, size = 0.9 + n * 0.1 })
				S.fx("pulse", { c = cC, pos = wall + UP * R, r = 2.5 })
				S.hit(u, wall, 6, 3 * k, { knock = 16, stun = 0.35, fx = item.fx, bag = bag })
			end, "scudo_esagonale ping")
		end
		S.seq({
			{ 0.65, function()
				S.show("ring", P + UP * 0.3, { c = cC, r = 4.5, n = 1 })
				S.warn(P, 4.2, 1.5, c)
			end },
			{ 1.9, function()
				st.lit = 0
				S.show("label", P + UP * 8, { tx = "SUPER PUNTEGGIO!", c = WHITE, size = 1.5 })
				S.anim(0.15, function(a)
					st.r = 4.2 - 2.4 * a
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("confetti", P + UP * 3, { c = cC, c2 = cB, n = 14 })
				S.hit(u, P, 4.4, 8 * k, { knock = 10, up = 32, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.r = 1.8 + 4.5 * S.ease.back(a)
				end)
			end },
			{ 2.5, function()
				for i = 1, 6 do
					for j = 1, 3 do
						S.fade(tiles[i][j], 0.3)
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
			G.after(0.1, function()
				cell(ps, item)
			end, "scudo_esagonale")
		end,
	}
end
