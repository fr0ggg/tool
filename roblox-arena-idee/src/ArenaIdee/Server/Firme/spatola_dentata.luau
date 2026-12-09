-- SPATOLA DENTATA (stella Q, melee): le spatolate che lasciano righe di colla restano. Al primo colpo e
-- poi ogni quarto una spatola gigante gira attorno al nemico pettinando la colla in cerchi sempre piu'
-- stretti (il cerchio e' l'avviso): righe, righe, righe... "SEMBRA UN DISCO!". Lui resta incollato al
-- centro, il disco di colla comincia a girare come un giradischi, e la spatola ci passa sopra di
-- traverso come una puntina: "SCRATCH!", e il disco lo sputa via di lato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local GLUE = Color3.fromRGB(205, 200, 180)
	local GLUE2 = Color3.fromRGB(150, 145, 130)
	local L = 3
	local RADII = { 4.6, 3.4, 2.2 }

	local function record(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.discT = G.now() + L
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[2] or Color3.fromRGB(60, 90, 200)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local blade = S.part({ size = Vector3.new(3.4, 0.2, 2.4), color = item.colors[1] or STEEL, mat = "Metal", life = L })
		local grip = S.part({ size = Vector3.new(0.8, 2, 0.8), color = cB, life = L })
		local teeth = {}
		for i = 1, 4 do
			teeth[i] = S.part({ size = Vector3.new(0.45, 0.2, 0.5), color = item.colors[1] or STEEL, mat = "Metal", life = L })
		end
		local discs = {}
		for i = 1, 3 do
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, RADII[i] * 2, RADII[i] * 2), color = (i % 2 == 1) and GLUE2 or GLUE, mat = "SmoothPlastic", transp = 1, life = L })
		end
		local label = S.part({ shape = "Cylinder", size = Vector3.new(0.14, 1.4, 1.4), color = c, transp = 1, life = L })
		local stripe = S.part({ size = Vector3.new(0.3, 0.13, RADII[1] * 2 - 0.4), color = GLUE, transp = 1, life = L })
		local st = { ang = 0, r = RADII[1], spin = 0, sx = nil }
		S.loop(function()
			if not blade.Parent then
				return false
			end
			local p
			if st.sx then
				p = st.sx
			else
				p = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.r
			end
			local tan = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			local cf = CFrame.lookAt(p + UP * 0.4, p + UP * 0.4 + tan) * CFrame.Angles(-0.5, 0, 0)
			blade.CFrame = cf
			grip.CFrame = cf * CFrame.new(0, 1.1, 0.6)
			for i = 1, 4 do
				teeth[i].CFrame = cf * CFrame.new(-1.35 + (i - 1) * 0.9, 0, -1.4)
			end
			for i = 1, 3 do
				discs[i].CFrame = CFrame.new(P + UP * (0.06 + i * 0.02)) * CFrame.Angles(0, st.spin, math.pi / 2)
			end
			label.CFrame = CFrame.new(P + UP * 0.14) * CFrame.Angles(0, st.spin, math.pi / 2)
			stripe.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, st.spin, 0)
			return u.alive
		end, L)
		S.say(P + UP * 7, "RIGHE DI COLLA...", GLUE, 0.6)
		S.warn(P, 4.6, 1.1, c)
		local shown = 0
		S.anim(1, function(a)
			st.ang = a * math.pi * 4
			st.r = RADII[1] - (RADII[1] - RADII[3]) * a
			local want = math.min(3, math.floor(a * 3) + 1)
			while shown < want do
				shown = shown + 1
				discs[shown].Transparency = 0
			end
		end)
		S.seq({
			{ 1.1, function()
				label.Transparency = 0
				stripe.Transparency = 0
				S.show("label", P + UP * 6, { tx = "SEMBRA UN DISCO!", c = c, size = 1 })
				S.show("glyphs", P + UP * 3, { tx = "♪", c = c, mode = "spin", n = 5 })
				if u.alive then
					local _, list = S.hit(u, P, 4.6, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1)
						S.status(list[i].u, "confuse", 1.2)
					end
				end
				S.warn(P, 4.6, 0.75, c)
				S.anim(1.3, function(a)
					st.spin = a * a * math.pi * 6
				end)
			end },
			{ 1.6, function()
				-- la spatola si mette di traverso come una puntina
				local side = Vector3.new(-d.Z, 0, d.X)
				local from = P - side * 5
				S.anim(0.25, function(a)
					st.sx = from:Lerp(P - side * 3.5, a)
					st.ang = math.atan2(side.Z, side.X) - math.pi / 2
				end)
			end },
			{ 1.85, function()
				local side = Vector3.new(-d.Z, 0, d.X)
				local from = st.sx or P
				S.anim(0.2, function(a)
					st.sx = from:Lerp(P + side * 4, a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SCRATCH!", c = cB, size = 1.3 })
				S.fx("swing", { c = c, model = blade, n = 1, reach = 4, arc = 120 })
				S.hit(u, P, 4.6, 8 * k, { knock = 22, up = 9, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for _, p in ipairs({ blade, grip, label, stripe, discs[1], discs[2], discs[3] }) do
					S.fade(p, 0.4)
				end
				for i = 1, 4 do
					S.fade(teeth[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.discT or 0) then
				return
			end
			record(ps, item, w)
		end,
	}
end
