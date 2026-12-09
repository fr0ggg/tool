-- IBERNAZIONE (stella R, shoot): le schegge criogeniche che surgelano restano. Al primo tiro e poi ogni
-- cinque, al nemico tocca la NANNA CRIOGENICA: una nuvoletta di brina gli scende sulla testa (il cerchio
-- e' l'avviso), "BRRR...", e lui si appisola. Ogni volta che russa gli esce dalla testa una grossa Z di
-- ghiaccio che resta sospesa sopra di lui, una sopra l'altra: "Z", "ZZ", "ZZZ". La pila pesa troppo, si
-- stacca e gli piomba in testa: "Z-Z-ZONK!". E lui si sveglia di soprassalto: "EH?! CHE ORE SONO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local CYAN = Color3.fromRGB(80, 210, 255)
	local CLOUD = Color3.fromRGB(240, 250, 255)

	local function nap(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.napT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or ICE
		local c = G.fxColor(item.fx, CYAN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP)
		local L = 3.8
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6), color = CLOUD, transp = 0.3, life = L })
		end
		-- ogni Z: barra sopra, diagonale, barra sotto
		local zs = {}
		for j = 1, 3 do
			local z = {}
			for b = 1, 3 do
				local len = (b == 2) and 2.7 or 2
				z[b] = S.part({ size = Vector3.new(len, 0.45, 0.45), color = cI, transp = 1, mat = "Ice", life = L })
			end
			zs[j] = z
		end
		-- cy = altezza della nuvoletta, shown = Z visibili, fall = caduta della pila (0..1)
		local st = { cy = 9, shown = 0, fall = 0 }
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			for i = 1, 3 do
				local an = t * 1.5 + i * 2.1
				puffs[i].CFrame = CFrame.new(P + UP * st.cy + side * math.cos(an) * 1.2 + d * math.sin(an) * 1.2)
			end
			for j = 1, 3 do
				local h = 6 + 2.6 * j
				local base = P + UP * (h + (2 - h) * st.fall * st.fall) + side * (0.5 * (j - 2)) + UP * 0.15 * math.sin(t * 3 + j)
				local cf = CFrame.fromMatrix(base, side, UP)
				local z = zs[j]
				z[1].CFrame = cf * CFrame.new(0, 0.9, 0)
				z[3].CFrame = cf * CFrame.new(0, -0.9, 0)
				z[2].CFrame = cf * CFrame.Angles(0, 0, 0.73)
				for b = 1, 3 do
					z[b].Transparency = (j <= st.shown) and 0.1 or 1
				end
			end
			return u.alive
		end, L)
		S.say(P + UP * 10, "NANNA CRIOGENICA!", cI, 0.8)
		S.warn(P, 3.2, 0.8, c)
		S.anim(0.8, function(a)
			st.cy = 9 - 3.5 * S.ease.out(a)
		end)
		local function snore(j)
			st.shown = j
			S.show("label", P + UP * (6.5 + 2.6 * j), { tx = string.rep("Z", j), c = cI, size = 0.7 + 0.2 * j })
			S.show("sparkle", P + UP * (6 + 2.6 * j), { c = cI, n = 4 })
		end
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "BRRR...", cI, 0.5)
				local _, list = S.hit(u, P, 3.2, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 1.6)
				end
				for i = 1, 3 do
					S.fade(puffs[i], 0.6)
				end
			end },
			{ 1.05, function()
				snore(1)
			end },
			{ 1.45, function()
				snore(2)
			end },
			{ 1.85, function()
				snore(3)
				S.warn(P, 3.5, 0.85, c)
			end },
			{ 2.5, function()
				S.say(P + UP * 15, "TROPPE Z...", cI, 0.5)
			end },
			{ 2.55, function()
				S.anim(0.22, function(a)
					st.fall = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "Z-Z-ZONK!", c = CYAN, size = 1.4 })
					S.show("props", P + UP * 2, { mode = "cube", c = cI, n = 9, size = 0.4 })
					S.hit(u, P, 3.5, 9 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
					-- le Z vanno in pezzi (il ciclo le nasconde)
					st.shown = 0
				end)
			end },
			{ 3.0, function()
				S.say(P + UP * 6, "EH?! CHE ORE SONO?", CLOUD, 0.7)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.napT or 0) then
				return
			end
			nap(ps, item, w)
		end,
	}
end
