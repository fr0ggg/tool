-- RAP (stella K, shoot): la raffica di rime veloci che confonde resta. Al primo colpo e poi ogni cinque
-- parte la STROFA: la base batte "BUM... TSS..." e a ogni battuta dal microfono esce un grosso FUMETTO con
-- una parola gentile che rima con le altre, "CUORE!", "FIORE!", "COLORE!". I fumetti rimbalzano due volte
-- a tempo e atterrano attorno al nemico (il cerchio e' l'avviso), scoppiando in coriandoli; l'ultimo, il
-- piu' grande, "SPLENDORE!", gli cade proprio in testa e lo lascia a girare confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local WORDS = { "CUORE!", "FIORE!", "COLORE!", "SPLENDORE!" }
	local TINT = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(120, 210, 90), Color3.fromRGB(90, 160, 255), Color3.fromRGB(255, 200, 50) }
	local BEAT = 0.35

	local function verse(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots = { P + side * 2.6, P - side * 2.6, P + d * 2.6, P }
		S.warn(P, 4.6, 2.2, c)
		for b = 1, 6 do
			G.after(0.1 + (b - 1) * BEAT, function()
				if u.alive then
					S.show("label", G.pos(u) + UP * 6 + side * ((b % 2 == 0) and 1.5 or -1.5), { tx = (b % 2 == 1) and "BUM" or "TSS", c = WHITE, size = 0.55 })
				end
			end, "rap base")
		end
		for i = 1, 4 do
			G.after(0.1 + (i - 1) * BEAT, function()
				if not (u.alive and u.root) then
					return
				end
				local big = (i == 4)
				local s = big and 3.2 or 2.2
				local bub = S.part({ shape = "Ball", size = Vector3.new(s, s * 0.8, s), color = WHITE, transp = 0.1, life = 1.8 })
				local dot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, transp = 0.1, life = 1.8 })
				local from = G.pos(u) + UP * 3
				local to = spots[i] + UP * 1.2
				local mid = from:Lerp(to, 0.5)
				mid = Vector3.new(mid.X, to.Y, mid.Z)
				S.say(bub, WORDS[i], TINT[i], 1.5)
				local follow = true
				S.loop(function()
					if not (follow and dot.Parent and bub.Parent) then
						return false
					end
					dot.CFrame = bub.CFrame * CFrame.new(s * 0.3, -s * 0.45, 0)
					return true
				end, 1.8)
				local function land()
					follow = false
					S.remove(dot)
					if not u.alive then
						S.fade(bub, 0.2)
						return
					end
					S.fx("pop", { c = TINT[i], pos = to, r = big and 4 or 2.5 })
					S.show("confetti", to + UP, { c = TINT[i], c2 = WHITE, n = big and 16 or 8 })
					S.fade(bub, 0.25)
					if big then
						S.show("label", P + UP * 7, { tx = "CHE SPLENDORE!", c = cG, size = 1.3 })
						local _, list = S.hit(u, P, 3.6, 7 * k, { knock = 14, up = 10, fx = item.fx, bag = w })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.6, 1, u)
						end
					else
						S.hit(u, spots[i], 3, 2.5 * k, { knock = 4, fx = item.fx, bag = w })
					end
				end
				-- due rimbalzi a tempo di base
				S.fly(bub, from, mid, BEAT, 3, function()
					if bub.Parent then
						S.fly(bub, mid, to, BEAT, big and 5 or 3, land)
					end
				end)
			end, "rap fumetto")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			verse(ps, item, w)
		end,
	}
end
