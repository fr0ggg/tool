-- SQUALO MARTELLO (stella E, arma): le martellate normali restano. Al 3o colpo (e poi ogni 3) alzi lo
-- squalo sopra la testa ("SU... E GIU'!"): davanti a te si segna la corsia con quattro cerchi blu.
-- La testa a T affonda nel terreno ("TUNF!", piccolo cratere) e dal punto d'impatto si alza un'onda
-- d'acqua che corre in avanti con una pinna di squalo sulla cresta: chi la incontra viene travolto
-- e spinto lontano ("SPLASH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 140, 220)
	local FOAM = Color3.fromRGB(220, 245, 255)
	local GREY = Color3.fromRGB(120, 130, 140)

	local function slam(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		local look = S.dir(u, ps.aim)
		local side = Vector3.new(-look.Z, 0, look.X)
		local L = 20 * math.clamp(math.sqrt(item.size or 1), 0.9, 1.4)
		local a0 = S.ground(G.pos(u))
		item.ready = G.now() + 1.7
		S.say(u.model, "SU... E GIU'!", c, 0.7)
		for i = 1, 4 do
			S.warn(a0 + look * (3 + (L - 3) * (i - 1) / 3), 3.2, 0.7, c)
		end
		-- la testa a T sale sopra di te
		local head = S.part({ size = Vector3.new(4, 0.8, 1.2), color = item.colors[1] or GREY, life = 1.2 })
		S.anim(0.7, function(a)
			if head.Parent and u.root then
				local up = (a < 0.75) and (a / 0.75) or (1 - (a - 0.75) / 0.25)
				local p = G.pos(u) + UP * (2 + 4 * up) + look * (1 + 2 * (1 - up))
				head.CFrame = S.face(p, look) * CFrame.Angles(-up * 1.2, 0, 0)
			end
		end, function()
			S.fade(head, 0.3)
			if not (u.alive and u.root) then
				return
			end
			local imp = a0 + look * 3
			S.fx("crater", { pos = imp, r = 3 })
			S.shake(imp, 1.5)
			S.show("label", imp + UP * 4, { tx = "TUNF!", c = FOAM })
			S.hit(u, imp, 3, 5 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = w })
			-- l'onda che corre in avanti con la pinna sulla cresta
			local wave = {}
			for i = 1, 3 do
				wave[i] = S.part({ shape = (i ~= 2) and "Wedge" or nil, size = Vector3.new(6, 2.4 + (i == 2 and 0.6 or 0), 1.6), color = (i == 3) and FOAM or c, transp = 0.25, life = 1.4 })
			end
			local fin = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.6, 1.4), color = GREY, life = 1.4 })
			local seen, last = {}, imp
			S.anim(0.7, function(a)
				if not wave[1].Parent then
					return
				end
				local p = imp + look * (L - 3) * a
				local h = math.sin(math.min(1, a * 1.4) * math.pi * 0.5)
				local base = S.face(p, look)
				wave[1].CFrame = base * CFrame.new(0, 1.2 * h, 0.8) * CFrame.Angles(0, math.pi, 0)
				wave[2].CFrame = base * CFrame.new(0, 1.4 * h, -0.4)
				wave[3].CFrame = base * CFrame.new(0, 2.8 * h, -1.1)
				fin.CFrame = base * CFrame.new(math.sin(a * 12) * 0.6, 3.2 * h + 0.6, -0.4)
				local hits = S.sweep(u, last, p, 3.2, 7 * k, { knock = 75, up = 15, fx = item.fx, bag = w }, seen)
				if #hits > 0 then
					S.show("label", p + UP * 4, { tx = "SPLASH!", c = FOAM })
				end
				last = p
			end, function()
				S.fx("geyser", { pos = last, r = 3, c = c })
				for i = 1, 3 do
					S.fade(wave[i], 0.3)
				end
				S.fade(fin, 0.3)
			end)
			S.fx("pop", { pos = imp + side, r = 2, c = FOAM })
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 0 then
				return false
			end
			return slam(ps, item, w)
		end,
	}
end
