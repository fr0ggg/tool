-- ESPLORATORE (stella G, movimento): la frusta che ti tira lontano resta. In piu' tiri fuori la tua vecchia
-- MAPPA: vola via e si apre per terra proprio sotto il nemico, con la X rossa e il sentierino tratteggiato
-- (il bordo della mappa e' l'avviso). "SEI QUI!"... e la mappa si PIEGA in due di colpo: chi ci stava
-- sopra resta schiacciato tra le pagine e stordito. Poi si ripiega ancora, si arrotola e torna in tasca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(230, 205, 150)
	local INK = Color3.fromRGB(200, 30, 30)
	local LEATHER = Color3.fromRGB(120, 80, 40)

	local function map(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local paper = item.colors[2] or PAPER
		local red = G.fxColor(item.fx, INK)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		local face = S.dir(u, ps.aim)
		local side = Vector3.new(-face.Z, 0, face.X)
		local P = S.ground(G.pos(u) + face * 12)
		local halfL = S.part({ size = Vector3.new(R, 0.1, 2 * R), color = paper, mat = "Fabric", life = 3 })
		local halfR = S.part({ size = Vector3.new(R, 0.1, 2 * R), color = paper, mat = "Fabric", life = 3 })
		local x1 = S.part({ size = Vector3.new(0.35, 0.05, 2), color = red, neon = true, life = 3 })
		local x2 = S.part({ size = Vector3.new(0.35, 0.05, 2), color = red, neon = true, life = 3 })
		local dots = {}
		for i = 1, 3 do
			dots[i] = S.part({ size = Vector3.new(0.3, 0.05, 0.6), color = LEATHER, life = 3 })
		end
		-- la mappa: perno al centro, la meta' destra gira attorno alla piega
		local center, open, fold = G.pos(u) + face * 2 + UP * 3, 0, 0
		S.loop(function(dt, t)
			if not halfL.Parent then
				return false
			end
			local hinge = S.face(center, face)
			local o = math.max(0.05, open)
			halfL.CFrame = hinge * CFrame.Angles(0, 0, -(1 - o) * math.pi * 0.5) * CFrame.new(-R / 2, 0, 0)
			halfR.CFrame = hinge * CFrame.Angles(0, 0, (1 - o) * math.pi * 0.5 + fold * math.pi) * CFrame.new(R / 2, 0, 0)
			local top = hinge * CFrame.new(-R / 2, 0.08, 0)
			x1.CFrame = top * CFrame.Angles(0, math.rad(45), 0)
			x2.CFrame = top * CFrame.Angles(0, math.rad(-45), 0)
			for i = 1, 3 do
				dots[i].CFrame = halfL.CFrame * CFrame.new(-R * 0.3 + i * 0.1, 0.08, R * 0.9 - i * 0.9)
			end
			return t < 2.9
		end, 3.2)
		S.say(u.model, "DOVE SIAMO?", LEATHER, 0.6)
		S.seq({
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				if e then
					P = S.ground(G.pos(e))
				end
				-- la piega della mappa passa sul nemico: lui sta sulla meta' sinistra (quella con la X)
				local target = P + side * (R / 2) + UP * 0.1
				local start = center
				S.anim(0.4, function(a)
					center = start:Lerp(target, S.ease.out(a)) + UP * (3 * 4 * a * (1 - a))
					open = a
				end)
				S.warn(P, R, 0.9, red)
			end },
			{ 0.65, function()
				S.show("label", P + UP * 4, { tx = "SEI QUI!", c = red, size = 1 })
			end },
			{ 1.1, function()
				S.fade(x1, 0.1)
				S.fade(x2, 0.1)
				S.anim(0.15, function(a)
					fold = a
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = R })
				S.show("label", P + UP * 5, { tx = "PIEGATO!", c = LEATHER, size = 1.2 })
				local _, list = S.hit(u, P, R, 11 * k, { knock = 8, stun = 1, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.show("bubble", list[j].u, { tx = "SONO UN SEGNALIBRO!", c = paper })
				end
			end },
			{ 1.7, function()
				-- si arrotola e torna da te
				local start = center
				S.anim(0.5, function(a)
					if not u.alive then
						return
					end
					center = start:Lerp(G.pos(u) + UP * 2, a) + UP * (4 * 4 * a * (1 - a))
					open = 1 - a * 0.9
				end, function()
					S.fade(halfL, 0.2)
					S.fade(halfR, 0.2)
					for i = 1, 3 do
						S.remove(dots[i])
					end
					if u.alive then
						S.say(u.model, "TROVATO!", LEATHER, 0.6)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			map(ps, item)
		end,
	}
end
