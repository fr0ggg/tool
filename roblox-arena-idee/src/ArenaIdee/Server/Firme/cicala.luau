-- CICALA (stella N, aura): il frinire d'estate stordisce chi ti sta attorno, come sempre. In piu' accanto al
-- nemico c'e' una cicala marrone aggrappata a un rametto che sbuffa "UFF... MI STA STRETTO!": fa la MUTA,
-- "CRAC!", e dalla schiena esce una cicala nuova di zecca, verde e con le ali di vetro. Il guscio vuoto
-- resta li', e lei lo usa come altoparlante: ci si siede sopra, "PROVA, PROVA...", il guscio vibra (il
-- cerchio e' l'avviso) e poi "FRIIIIII!": il canto amplificato stordisce tutti e il guscio va in briciole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(150, 100, 50)
	local GREEN = Color3.fromRGB(90, 170, 80)
	local GLASS = Color3.fromRGB(210, 240, 235)
	local WOOD = Color3.fromRGB(100, 70, 40)

	local function molt(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cW = GLASS
		local c = G.fxColor(item.fx, cG)
		local L = 3.8
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P + side * 4.5
		local base = CFrame.lookAt(A, A - d)
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.5, 0.5), color = WOOD, mat = "Wood", life = L, cf = base * CFrame.new(0, 3, 0.5) * CFrame.Angles(0, 0, math.pi / 2) })
		local shB = S.part({ shape = "Ball", size = Vector3.new(1.3, 2, 1.1), color = SHELL, mat = "Glass", life = L })
		local shH = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.8, 0.9), color = SHELL, mat = "Glass", life = L })
		local claws = {}
		for i = 1, 2 do
			claws[i] = S.part({ size = Vector3.new(0.2, 0.9, 0.2), color = SHELL, life = L })
		end
		local nB = S.part({ shape = "Ball", size = Vector3.new(1, 1.6, 0.9), color = cG, life = L, transp = 1 })
		local nH = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 0.8), color = cG, life = L, transp = 1 })
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(0.08, 1.8, 0.8), color = cW, mat = "Glass", life = L, transp = 1 })
		end
		-- wig = la muta che si dimena, out = quanto e' uscita la nuova (0..1), buzz = vibrazione del guscio
		local st = { wig = 0, out = 0, wing = 0, buzz = 0, fly = nil }
		S.loop(function(dt, t)
			if not stick.Parent then
				return false
			end
			if st.broken then
				local nc0 = CFrame.lookAt(st.fly or nB.Position, (st.fly or nB.Position) + d)
				nB.CFrame = nc0
				nH.CFrame = nc0 * CFrame.new(0, 0.95, -0.05)
				local f0 = 0.85 + math.sin(t * 40) * 0.3
				wings[1].CFrame = nc0 * CFrame.new(-0.4, -0.2, 0.45) * CFrame.Angles(0, f0, 0.2)
				wings[2].CFrame = nc0 * CFrame.new(0.4, -0.2, 0.45) * CFrame.Angles(0, -f0, -0.2)
				return u.alive
			end
			local sh = base * CFrame.new(math.sin(t * 50) * 0.08 * st.buzz, 2.8, 0) * CFrame.Angles(0, 0, math.sin(t * 25) * 0.15 * st.wig)
			shB.CFrame = sh
			shH.CFrame = sh * CFrame.new(0, 1.2, -0.05)
			claws[1].CFrame = sh * CFrame.new(-0.55, 0.8, 0.4) * CFrame.Angles(0.6, 0, 0.3)
			claws[2].CFrame = sh * CFrame.new(0.55, 0.8, 0.4) * CFrame.Angles(0.6, 0, -0.3)
			local nc
			if st.fly then
				nc = CFrame.lookAt(st.fly, st.fly + d)
			else
				-- esce dalla schiena e sale sopra il guscio
				nc = sh * CFrame.new(0, 0.3 + st.out * 2.2, -0.3 - st.out * 0.2) * CFrame.Angles(-st.out * 0.4, 0, 0)
			end
			nB.CFrame = nc
			nH.CFrame = nc * CFrame.new(0, 0.95, -0.05)
			local f = 0.25 + st.wing * 0.6 + ((st.fly or st.buzz > 0) and math.sin(t * 40) * 0.3 or 0)
			wings[1].CFrame = nc * CFrame.new(-0.4, -0.2, 0.45) * CFrame.Angles(0, f, 0.2)
			wings[2].CFrame = nc * CFrame.new(0.4, -0.2, 0.45) * CFrame.Angles(0, -f, -0.2)
			return u.alive
		end, L)
		S.fx("spawn", { c = SHELL, pos = A, r = 2 })
		S.say(shH, "UFF... MI STA STRETTO!", SHELL, 0.8)
		G.after(0.2, function()
			st.wig = 1
		end, "cicala dimena")
		-- la muta: CRAC!
		G.after(0.5, function()
			st.wig = 0
			S.show("label", A + UP * 6, { tx = "CRAC!", c = SHELL, size = 1 })
			nB.Transparency = 0
			nH.Transparency = 0
			wings[1].Transparency = 0.35
			wings[2].Transparency = 0.35
			S.anim(0.3, function(a)
				st.out = S.ease.back(a)
			end, function()
				S.anim(0.25, function(a)
					st.wing = math.sin(a * math.pi)
				end)
			end)
		end, "cicala muta")
		-- il guscio diventa un altoparlante
		G.after(0.85, function()
			if not u.alive then
				return
			end
			-- il cerchio si blocca qui, dove sta ora il nemico
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.say(nH, "PROVA, PROVA...", cG, 0.7)
			S.warn(P, 5, 0.8, c)
			st.buzz = 0.5
		end, "cicala prova")
		G.after(1.2, function()
			st.buzz = 1
			S.show("ring", A + UP * 3, { c = cG, r = 2.5 })
			S.show("label", A + UP * 5, { tx = "fri... fri...", c = cG, size = 0.6 })
		end, "cicala prova 2")
		G.after(1.65, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "FRIIIIII!", c = c, size = 1.3 })
			S.show("ring", P + UP * 2, { c = cG, r = 6 })
			S.show("glyphs", P + UP * 3, { tx = "FRI!", c = cG, n = 8, mode = "burst" })
			S.shake(P, 0.5)
			S.hit(u, P, 5, 12 * k, { knock = 35, stun = 1, fx = item.fx, bag = bag })
			-- il guscio va in briciole
			st.buzz = 0
			st.broken = true
			for _, p in ipairs({ shB, shH, claws[1], claws[2] }) do
				local from = p.Position
				S.fly(p, from, from + Vector3.new(math.random(-2, 2), -2.5, math.random(-2, 2)), 0.4, 1.5)
				S.fade(p, 0.45)
			end
			S.fx("poof", { c = SHELL, pos = A + UP * 2.5, r = 2 })
		end, "cicala frinire")
		-- vola via
		G.after(2.3, function()
			st.fly = nB.Position
			local from = st.fly
			S.say(nH, "CHE VOCE, EH?", cG, 0.7)
			S.anim(0.8, function(a)
				st.fly = from + UP * a * 9 + d * a * 4
			end, function()
				for _, p in ipairs({ nB, nH, wings[1], wings[2], stick }) do
					S.fade(p, 0.2)
				end
			end)
		end, "cicala via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				molt(ps, item)
			end, "cicala")
		end,
	}
end
