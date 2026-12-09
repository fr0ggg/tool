-- ATMOSFERA (stella T, shield): ti avvolge la tua bolla d'aria, come sempre. In piu' l'Atmosfera in persona,
-- una nuvolona azzurra con gli occhi, si affaccia sopra il nemico e gli fa fare il GIRO DEGLI STRATI: sopra
-- di lui si aprono quattro dischi trasparenti, "TROPOSFERA", "STRATOSFERA", "MESOSFERA", "TERMOSFERA" (il
-- cerchio e' l'avviso). "SI SALE!": una corrente d'aria lo spara su attraverso gli strati, che si illuminano
-- al suo passaggio. "TROPPO IN ALTO, SI SCENDE!": gli strati ricadono uno sull'altro e lo rimettono giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAYERS = {
		{ "TROPOSFERA", Color3.fromRGB(170, 225, 255) },
		{ "STRATOSFERA", Color3.fromRGB(120, 185, 250) },
		{ "MESOSFERA", Color3.fromRGB(80, 130, 230) },
		{ "TERMOSFERA", Color3.fromRGB(60, 80, 190) },
	}
	local WHITE = Color3.fromRGB(250, 250, 255)

	local function tour(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or LAYERS[1][2]
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.7
		local discs = {}
		for i = 1, 4 do
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.2, 0.2), color = LAYERS[i][2], transp = 0.55, life = L })
		end
		local face = S.part({ shape = "Ball", size = Vector3.new(5, 4, 4), color = c1, transp = 0.2, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 1, 0.8), color = WHITE, life = L })
		end
		-- y[i] = altezza di ogni strato, r = quanto sono aperti, glow = strato acceso
		local st = { y = { 3, 6.5, 10, 13.5 }, r = 0, glow = 0 }
		local sd = Vector3.new(-d.Z, 0, d.X)
		S.loop(function(dt, t)
			if not face.Parent then
				return false
			end
			for i = 1, 4 do
				local D = 7 * st.r
				discs[i].Size = Vector3.new(0.3, D + 0.1, D + 0.1)
				discs[i].CFrame = CFrame.new(P + UP * st.y[i]) * CFrame.Angles(0, 0, math.pi / 2)
				discs[i].Material = (st.glow == i) and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
			local F = P + UP * (st.y[4] + 4) - d * 3 + UP * math.sin(t * 3) * 0.3
			face.CFrame = CFrame.lookAt(F, F - d)
			eyes[1].CFrame = CFrame.new(F - d * 1.9 + sd * 0.9 + UP * 0.4)
			eyes[2].CFrame = CFrame.new(F - d * 1.9 - sd * 0.9 + UP * 0.4)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.r = S.ease.back(a)
		end)
		for i = 1, 4 do
			G.after(0.1 + i * 0.12, function()
				S.show("label", P + UP * st.y[i] + sd * 5, { tx = LAYERS[i][1], c = LAYERS[i][2], size = 0.6 })
			end, "atmosfera strato")
		end
		S.say(face, "SI SALE!", c1, 0.7)
		S.warn(P, 3.5, 0.75, c)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.show("smoke", P + UP, { c = WHITE, n = 8 })
				S.show("ring", P + UP * 0.5, { c = c1, r = 4 })
				S.hit(u, P, 3.5, 6 * k, { knock = 0, up = 22, fx = item.fx, bag = bag })
				for i = 1, 4 do
					G.after(i * 0.12, function()
						st.glow = i
					end, "atmosfera luce")
				end
			end },
			{ 1.15, function()
				st.glow = 0
				S.say(face, "TROPPO IN ALTO, SI SCENDE!", c1, 0.8)
				S.warn(P, 4, 0.6, c)
			end },
			{ 1.45, function()
				for i = 4, 1, -1 do
					local y0 = st.y[i]
					G.after((4 - i) * 0.06, function()
						S.anim(0.25, function(a)
							st.y[i] = y0 + (0.4 + (i - 1) * 0.35 - y0) * a * a
						end)
					end, "atmosfera giu")
				end
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "STRATO SU STRATO!", c = LAYERS[3][2], size = 1.1 })
				S.fx("pulse", { c = c, pos = P, r = 4 })
				S.hit(u, P, 4, 8 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.show("sparkle", P + UP * 2, { c = WHITE, n = 8 })
				for i = 1, 4 do
					S.fade(discs[i], 0.35)
				end
				S.fade(face, 0.35)
				S.fade(eyes[1], 0.35)
				S.fade(eyes[2], 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				tour(ps, item)
			end, "atmosfera")
		end,
	}
end
