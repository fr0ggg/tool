-- FORMULA SEGRETA (stella O, transform): bevi la formula e diventi una pozza viva, come sempre. In piu'
-- sopra il nemico si srotola il foglio TOP SECRET con la formula scritta in grossi segni fosforescenti,
-- e i segni saltano giu' dal foglio uno alla volta (ognuno col suo cerchio d'avviso): "PIU'!" la croce
-- gli casca in testa, "PER!" la X gli gira addosso come una trottola, "UGUALE...": le due sbarre lo
-- stringono da destra e da sinistra. "RISULTATO: BOOM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 236, 205)
	local RED = Color3.fromRGB(225, 45, 45)

	-- un segno = due sbarre con la loro posa relativa
	local function sign(rel, size, color, L)
		local s = { p = {}, rel = rel }
		for i = 1, 2 do
			s.p[i] = S.part({ size = size, color = color, neon = true, life = L })
		end
		return s
	end
	local function put(s, cf)
		for i = 1, 2 do
			if s.p[i].Parent then
				s.p[i].CFrame = cf * s.rel[i]
			end
		end
	end

	local function formula(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(80, 255, 120)
		local cV = item.colors[2] or Color3.fromRGB(160, 80, 220)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local Q = P + UP * 11
		local B = CFrame.lookAt(Q, Q + d)
		local sheet = S.part({ size = Vector3.new(0.2, 5, 0.1), color = PAPER, mat = "Fabric", life = L })
		local rolls = {}
		for i = 1, 2 do
			rolls[i] = S.part({ shape = "Cylinder", size = Vector3.new(5.6, 0.8, 0.8), color = cV, life = L })
		end
		local bar = Vector3.new(2.6, 0.6, 0.6)
		local rz = CFrame.Angles(0, 0, math.pi / 2)
		local plus = sign({ CFrame.new(), rz }, bar, c, L)
		local times = sign({ CFrame.Angles(0, 0, math.pi / 4), CFrame.Angles(0, 0, -math.pi / 4) }, bar, c, L)
		local eq = sign({ CFrame.new(0, 0.55, 0), CFrame.new(0, -0.55, 0) }, bar, c, L)
		local st = { w = 0.2 }
		local free = { false, false, false }
		local signs = { plus, times, eq }
		S.loop(function()
			if not sheet.Parent then
				return false
			end
			sheet.Size = Vector3.new(st.w, 5, 0.1)
			sheet.CFrame = B
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				rolls[i].CFrame = B * CFrame.new(s * st.w / 2, 0, 0) * rz
			end
			for i = 1, 3 do
				if not free[i] then
					put(signs[i], B * CFrame.new((i - 2) * 3 * st.w / 9, 0, 0.3))
				end
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.w = 0.2 + 8.8 * S.ease.out(a)
		end)
		S.show("label", Q + UP * 4, { tx = "TOP SECRET", c = RED, size = 1 })
		S.say(Q + UP * 1, "NON SBIRCIARE!", cV, 0.7)
		-- PIU': la croce cade
		S.warn(P, 3, 0.6, c)
		S.seq({
			{ 0.75, function()
				free[1] = true
				S.show("label", P + UP * 6, { tx = "PIU'!", c = c, size = 1 })
				local from = B * CFrame.new(-3, 0, 0.3)
				S.anim(0.25, function(a)
					put(plus, CFrame.new(from.Position:Lerp(P + UP * 1.5, a * a)) * (B - B.Position))
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 5 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = bag })
				for i = 1, 2 do
					S.fade(plus.p[i], 0.4)
				end
				S.warn(P, 3.2, 0.6, c)
			end },
			-- PER: la X scende e gira come una trottola
			{ 1.2, function()
				free[2] = true
				S.show("label", P + UP * 6, { tx = "PER!", c = c, size = 1.1 })
				local from = (B * CFrame.new(0, 0, 0.3)).Position
				S.anim(0.6, function(a)
					local p = from:Lerp(P + UP * 2.2, math.min(1, a * 2))
					put(times, CFrame.new(p) * CFrame.Angles(0, a * 14, 0) * CFrame.Angles(math.pi / 2, 0, 0))
				end, function()
					for i = 1, 2 do
						S.fade(times.p[i], 0.3)
					end
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("sparkle", P + UP * 2, { c = c, n = 8 })
				S.hit(u, P, 3.2, 5 * k, { knock = 8, fx = item.fx, bag = bag })
			end },
			-- UGUALE: le due sbarre arrivano ai lati e stringono
			{ 1.85, function()
				free[3] = true
				S.warn(P, 3.6, 0.75, cV)
				S.say(P + UP * 6, "UGUALE...", cV, 0.7)
				local from = (B * CFrame.new(3, 0, 0.3)).Position
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					local to = P + side * s * 4 + UP * 2.5
					local p0 = eq.p[i]
					S.anim(0.35, function(a)
						local p = from:Lerp(to, S.ease.out(a))
						p0.Size = Vector3.new(2.6 + 2 * a, 0.6 + 2.4 * a, 0.6)
						p0.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
					end)
				end
			end },
			{ 2.45, function()
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					local p0 = eq.p[i]
					S.anim(0.15, function(a)
						local p = P + side * s * (4 - 3 * a) + UP * 2.5
						p0.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
					end)
				end
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "RISULTATO: BOOM!", c = RED, size = 1.3 })
				S.boom(u, P + UP, 3.6, 8 * k, { knock = 18, stun = 0.6, c = c, fx = item.fx, bag = bag })
				for i = 1, 2 do
					S.fade(eq.p[i], 0.4)
				end
				S.fade(sheet, 0.6)
				S.fade(rolls[1], 0.6)
				S.fade(rolls[2], 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			formula(ps, item)
		end,
	}
end
