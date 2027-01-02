-- PENNA D'OCA (stella S, shoot): i pennini a raffica restano. Al primo colpo e poi ogni cinque arriva una
-- PENNA D'OCA gigante che per terra attorno al nemico scrive una FIRMA tutta riccioli: "FIRMA QUI..." (la
-- riga d'inchiostro e' l'avviso), e lo svolazzo bagnato gli appiccica i piedi. Poi la penna si gira dalla
-- parte della piuma e gli fa il SOLLETICO, "AH AH AH!", lasciandolo tutto confuso. Per finire torna in alto
-- col pennino in giu': "E IL PUNTO!", e una gocciona d'inchiostro gli cade in testa: "PLOK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local NIGHT = Color3.fromRGB(30, 35, 80)
	local INK = Color3.fromRGB(20, 20, 30)
	local NS = 12

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.quillT = G.now() + 3.4
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cN = item.colors[2] or NIGHT
		local cI = item.colors[3] or INK
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local nib = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.5, 1), color = cI, mat = "Metal", life = L })
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.25, 0.25), color = cW, life = L })
		local feather = S.part({ size = Vector3.new(1.5, 0.15, 4.4), color = cW, mat = "Fabric", life = L })
		local function quill(tip, ax)
			local side = ax:Cross(UP)
			if side.Magnitude < 0.1 then
				side = sd
			end
			nib.CFrame = CFrame.lookAt(tip + ax * 0.5, tip, side)
			local sm = tip + ax * 3
			shaft.CFrame = CFrame.lookAt(sm, sm + ax, side) * CFrame.Angles(0, math.pi / 2, 0)
			local fm = tip + ax * 4.2
			feather.CFrame = CFrame.lookAt(fm, fm + ax, side)
		end
		local AX = (UP - d * 0.5).Unit
		-- la firma: un ricciolo che gira attorno al nemico
		local function sig(s)
			local a = s * math.pi * 6
			return S.ground(P + sd * (-7 + 14 * s + 1.4 * math.sin(a)) + d * (2.2 * math.cos(a))) + UP * 0.06
		end
		S.say(P + UP * 7, "FIRMA QUI...", cN, 0.8)
		S.warn(P, 3.2, 0.95, c)
		local ink = {}
		for i = 1, NS do
			G.after((i - 1) * 0.06, function()
				local a, b = sig((i - 1) / NS), sig(i / NS)
				quill(b, AX)
				local p = S.part({ size = Vector3.new(0.5, 0.08, math.max((b - a).Magnitude, 0.1)), color = cI, life = 1.6 })
				p.CFrame = CFrame.lookAt((a + b) / 2, b)
				ink[i] = p
			end, "penna firma")
		end
		G.after(0.95, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = "SVOLAZZO!", c = cN, size = 1 })
			local seen = {}
			for i = 1, NS do
				if ink[i] then
					ink[i].Color = c
				end
				S.sweep(u, sig((i - 1) / NS) + UP * 2, sig(i / NS) + UP * 2, 1.8, 4 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = w }, seen)
			end
		end, "penna svolazzo")
		-- il solletico con la piuma
		local st = { tick = false }
		G.after(1.15, function()
			if not u.alive then
				return
			end
			st.tick = true
			S.warn(P, 2.8, 0.6, c)
			S.loop(function(dt, t)
				if not (st.tick and nib.Parent) then
					return false
				end
				local ax = (-UP + sd * 0.45 * math.sin(t * 28)).Unit
				quill(P + UP * 9.5, ax)
				return true
			end, 1)
		end, "penna giro")
		G.after(1.75, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 6, "AH AH AH!", cW, 0.6)
			S.show("glyphs", P + UP * 3, { tx = "HI", c = cW, n = 6, mode = "spin" })
			local n, list = S.hit(u, P, 2.8, 3 * k, { knock = 2, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "confuse", 1.5, 1, u)
			end
		end, "penna solletico")
		-- il punto finale
		G.after(2.05, function()
			st.tick = false
			quill(P + UP * 11, AX)
			S.say(P + UP * 13, "E IL PUNTO!", cN, 0.6)
			S.warn(P, 3, 0.6, c)
			for i = 1, NS do
				if ink[i] then
					S.fade(ink[i], 0.3)
				end
			end
		end, "penna su")
		G.after(2.6, function()
			if not u.alive then
				return
			end
			local drop = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = cI, life = 0.6 })
			S.anim(0.18, function(a)
				drop.CFrame = CFrame.new(P + UP * (10.5 - 9 * a * a))
			end, function()
				if not u.alive then
					return
				end
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6, 6), color = cI, life = 1, cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
				S.show("label", P + UP * 5, { tx = "PLOK!", c = cN, size = 1.3 })
				S.hit(u, P, 3, 7 * k, { knock = 10, fx = item.fx, bag = w })
				S.fade(drop, 0.2)
				S.fade(nib, 0.3)
				S.fade(shaft, 0.3)
				S.fade(feather, 0.3)
			end)
		end, "penna goccia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.quillT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
