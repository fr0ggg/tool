-- IBERNAZIONE (stella R, shoot): le schegge criogeniche che surgelano restano. Al primo tiro e poi ogni
-- cinque, al nemico tocca la NANNA CRIOGENICA: una nuvoletta di brina gli scende sulla testa (il cerchio
-- e' l'avviso), "BRRR...", e lui si appisola. Russando gli escono tre grosse Z di ghiaccio che se ne vanno
-- a spasso pigre, ognuna da una parte, girando piano su se stesse. Poi si accorgono che dorme troppo:
-- tornano indietro una alla volta e gli bussano in testa, "TOC!", "TOC!", "TOC! SVEGLIA!" (il cerchio
-- avvisa), e si sciolgono in fiocchi. Lui si sveglia di soprassalto: "EH?! E' GIA' PRIMAVERA?".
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
		local L = 3.6
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6), color = CLOUD, transp = 0.3, life = L })
		end
		-- ogni Z: barra sopra, diagonale, barra sotto; r = distanza dalla testa, on = visibile
		local zs = {}
		for j = 1, 3 do
			local z = { r = 0, on = false, an = j * math.pi * 2 / 3 + 0.5 }
			for b = 1, 3 do
				local len = (b == 2) and 2.7 or 2
				z[b] = S.part({ size = Vector3.new(len, 0.45, 0.45), color = cI, transp = 1, mat = "Ice", life = L })
			end
			zs[j] = z
		end
		local st = { cy = 9 }
		local HEAD = P + UP * 4.6
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			for i = 1, 3 do
				local an = t * 1.5 + i * 2.1
				puffs[i].CFrame = CFrame.new(P + UP * st.cy + side * math.cos(an) * 1.2 + d * math.sin(an) * 1.2)
			end
			for j = 1, 3 do
				local z = zs[j]
				local rad = Vector3.new(math.cos(z.an), 0, math.sin(z.an))
				local base = HEAD + rad * z.r + UP * (z.r * 0.25 + 0.3 * math.sin(t * 2 + j))
				local cf = CFrame.fromMatrix(base, rad:Cross(UP), UP) * CFrame.Angles(0, t * 1.2 + j, 0)
				z[1].CFrame = cf * CFrame.new(0, 0.9, 0)
				z[3].CFrame = cf * CFrame.new(0, -0.9, 0)
				z[2].CFrame = cf * CFrame.Angles(0, 0, 0.73)
				for b = 1, 3 do
					z[b].Transparency = z.on and 0.1 or 1
				end
			end
			return u.alive
		end, L)
		S.say(P + UP * 10, "NANNA CRIOGENICA!", cI, 0.8)
		S.warn(P, 3.2, 0.8, c)
		S.anim(0.8, function(a)
			st.cy = 9 - 3.5 * S.ease.out(a)
		end)
		-- una Z esce dalla testa e va a spasso pigra
		local function wander(j, at)
			G.after(at, function()
				local z = zs[j]
				z.on = true
				S.show("label", HEAD + UP * 2, { tx = "Z", c = cI, size = 0.7 })
				S.anim(0.6, function(a)
					z.r = 6 * S.ease.out(a)
					z.an = z.an + 0.01
				end)
			end, "ibernazione z")
		end
		-- torna indietro di corsa e bussa in testa
		local function knock(j, at, dmg, word, last)
			G.after(at, function()
				local z = zs[j]
				S.anim(0.16, function(a)
					z.r = 6 * (1 - a * a) + 0.6 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", HEAD + UP * 2.5, { tx = word, c = CYAN, size = last and 1.3 or 0.9 })
					S.hit(u, P, 3.5, dmg * k, { knock = last and 12 or 2, stun = last and 0.5 or nil, fx = item.fx, bag = bag })
					z.on = false
					S.show("sparkle", HEAD, { c = cI, n = last and 10 or 4 })
				end)
			end, "ibernazione toc")
		end
		wander(1, 1.0)
		wander(2, 1.15)
		wander(3, 1.3)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "BRRR... RONF", cI, 0.5)
				local _, list = S.hit(u, P, 3.2, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 1.4)
				end
				for i = 1, 3 do
					S.fade(puffs[i], 0.6)
				end
			end },
			{ 1.6, function()
				S.say(HEAD + UP * 6, "DORME TROPPO!", cI, 0.6)
				S.warn(P, 3.5, 1.4, c)
			end },
		})
		knock(1, 2.25, 3, "TOC!", false)
		knock(2, 2.5, 3, "TOC!", false)
		knock(3, 2.75, 6, "TOC! SVEGLIA!", true)
		G.after(3.1, function()
			S.say(P + UP * 6, "EH?! E' GIA' PRIMAVERA?", CLOUD, 0.6)
		end, "ibernazione sveglia")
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
