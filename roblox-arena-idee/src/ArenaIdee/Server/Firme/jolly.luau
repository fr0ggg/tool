-- JOLLY (stella F, trasformazione): diventi un supereroe come sempre, ma prima sopra la tua testa un mazzo
-- gigante si mescola da solo ("FRRRT!") e ti da' tre carte coperte, che volano una alla volta ai piedi del
-- nemico col loro cerchio d'avviso. Si girano sempre piu' forti: il "2" fa un botto piccolo, il "7" uno
-- medio, e l'ultima e' il JOLLY: "AH-AH!", esplode in coriandoli e sbalza via tutti, confusi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BACK = Color3.fromRGB(130, 60, 200)
	local FACE = Color3.fromRGB(250, 250, 245)
	local CARDS = {
		{ tx = "2", r = 2.5, dmg = 3, knock = 10 },
		{ tx = "7", r = 3.5, dmg = 5, knock = 25 },
		{ tx = "JOLLY!", r = 5, dmg = 12, knock = 55 },
	}

	local function deal(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local back = item.colors[1] or BACK
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(80, 220, 120))
		-- il mazzo che si mescola sopra la testa: le carte fanno il ponte
		local deck = {}
		for i = 1, 6 do
			deck[i] = S.part({ size = Vector3.new(1.4, 0.06, 2), color = (i % 2 == 0) and back or FACE, life = 1 })
		end
		S.say(u.model, "FRRRT!", c, 0.7)
		S.anim(0.6, function(a)
			if not (u.alive and u.root) then
				return
			end
			local head = G.pos(u) + UP * 5
			for i = 1, 6 do
				local f = (a * 3 + i / 6) % 1
				local side = (i % 2 == 0) and 1 or -1
				local p = head + Vector3.new(side * (1 - math.abs(f - 0.5) * 2) * 1.2, f * 1.5, 0)
				if deck[i].Parent then
					deck[i].CFrame = CFrame.new(p) * CFrame.Angles(0, 0, side * (0.5 - f))
				end
			end
		end, function()
			for i = 1, 6 do
				S.remove(deck[i])
			end
		end)
		-- tre carte, una ogni mezzo secondo circa, sempre dove si trova il nemico
		for i = 1, 3 do
			local spec = CARDS[i]
			S.seq({ { 0.5 + (i - 1) * 0.45, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 45)
				local at = e and S.ground(G.pos(e)) or S.front(u, 8 + i * 4, ps.aim)
				local card = S.part({ size = Vector3.new(1.4 * (1 + i * 0.3), 0.08, 2 * (1 + i * 0.3)), color = back, neon = i == 3, life = 2 })
				local face = S.face(at + UP * 0.1, G.flatDir(G.pos(u), at))
				S.fly(card, G.pos(u) + UP * 5, at + UP * 0.1, 0.3, 4, function()
					if card.Parent then
						card.CFrame = face
					end
				end)
				S.warn(at, spec.r, 0.95, c)
				S.seq({
					{ 0.75, function()
						-- si gira
						S.anim(0.2, function(a)
							if card.Parent then
								card.CFrame = face * CFrame.new(0, a * (1 - a) * 3, 0) * CFrame.Angles(0, 0, a * math.pi)
								if a > 0.5 then
									card.Color = FACE
								end
							end
						end)
					end },
					{ 0.95, function()
						if not u.alive then
							return
						end
						S.show("label", at + UP * 3, { tx = spec.tx, c = (i == 3) and c or back, size = 0.8 + i * 0.25 })
						local n, list = S.hit(u, at, spec.r, spec.dmg * k, { knock = spec.knock, up = (i == 3) and 20 or 0, fx = item.fx, bag = bag })
						if i == 3 then
							S.say(at, "AH-AH!", c, 1)
							S.show("confetti", at + UP * 2, { c = c, c2 = back, n = 16 })
							S.fx("blast", { pos = at + UP, r = spec.r, c = c })
							for j = 1, math.min(#list, 4) do
								S.status(list[j].u, "confuse", 1.4, 1, u)
							end
						else
							S.fx("pop", { pos = at + UP, r = spec.r, c = back })
						end
						S.fade(card, 0.5)
					end },
				})
			end } })
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			deal(ps, item)
		end,
	}
end
