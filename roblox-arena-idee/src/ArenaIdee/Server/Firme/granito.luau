-- GRANITO (stella J, transform): diventi una statua di granito, lenta e durissima, come sempre. In piu'
-- attorno ai piedi del nemico sale dal terreno un enorme MORTAIO di granito, e sopra di lui compare il
-- pestello gigante: "SI FA IL PESTO!". Il pestello pesta tre volte, ogni volta col suo cerchio a terra:
-- "PESTA!" "PESTA!" e alla terza "PESTOOO!" piu' forte, che lo stordisce. Poi il mortaio si sbriciola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(110, 105, 105)
	local SPECK = Color3.fromRGB(190, 180, 175)
	local BASIL = Color3.fromRGB(80, 170, 60)
	local NW = 8

	local function pesto(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local stone = item.colors[1] or STONE
		local c = G.fxColor(item.fx, item.colors[2] or SPECK)
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local R = 4.2
		-- le pareti del mortaio: otto lastre in tondo che salgono dal terreno
		local walls = {}
		for i = 1, NW do
			local a = i * 2 * math.pi / NW
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			walls[i] = { p = S.part({ size = Vector3.new(3.4, 2.6, 0.7), color = (i % 2 == 0) and stone or SPECK, mat = "Granite", life = 3.6 }), out = out }
		end
		S.anim(0.4, function(a)
			for i = 1, NW do
				local wl = walls[i]
				if wl.p.Parent then
					local pos = P + wl.out * R + UP * (1.3 - 2.6 * (1 - S.ease.back(a)))
					wl.p.CFrame = CFrame.lookAt(pos, pos + wl.out)
				end
			end
		end)
		S.fx("quake", { pos = P, r = 5 })
		S.say(u.model, "SI FA IL PESTO!", BASIL, 0.8)
		-- il pestello: manico + testa tonda, sospeso sopra il nemico
		local hi = P + UP * 9
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.2, 1.2), color = stone, mat = "Granite", life = 3.6 })
		local head = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = stone, mat = "Granite", life = 3.6 })
		local function put(y, tilt)
			if handle.Parent then
				local base = P + UP * y
				local cf = CFrame.new(base) * CFrame.Angles(tilt, 0, tilt * 0.5)
				head.CFrame = cf
				handle.CFrame = cf * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end
		put(9, 0)
		local TX = { "PESTA!", "PESTA!", "PESTOOO!" }
		for i = 1, 3 do
			local t0 = 0.3 + (i - 1) * 0.8
			local big = (i == 3)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.warn(P, big and 4 or 3, 0.6, big and BASIL or c)
				S.anim(0.6, function(a)
					put((i == 1) and 9 or (1.6 + 7.4 * S.ease.out(a)), math.sin(a * 20) * 0.08)
				end)
			end, "granito alza")
			G.after(t0 + 0.6, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					put(9 - 7.4 * a, 0)
				end, function()
					S.show("label", P + UP * (6 + i), { tx = TX[i], c = big and BASIL or c, size = big and 1.4 or 1 })
					S.show("props", P + UP, { c = BASIL, c2 = SPECK, n = big and 12 or 6, mode = "wedge", size = 0.4 })
					S.fx("thud", { pos = P, r = big and 4 or 3 })
					S.shake(P, big and 1.2 or 0.5)
					S.hit(u, P, big and 4 or 3, (big and 8 or 4) * k, { knock = big and 18 or 4, stun = big and 0.8 or 0.2, fx = item.fx, bag = bag })
				end)
			end, "granito pesta")
		end
		-- il mortaio si sbriciola
		G.after(2.95, function()
			S.fade(handle, 0.5)
			S.fade(head, 0.5)
			for i = 1, NW do
				local wl = walls[i]
				if wl.p.Parent then
					S.fly(wl.p, wl.p.Position, P + wl.out * (R + 3) - UP * 1, 0.5, 2)
					S.fade(wl.p, 0.5)
				end
			end
			S.show("smoke", P + UP, { c = SPECK, n = 8, r = 4 })
		end, "granito")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				pesto(ps, item)
			end, "granito")
		end,
	}
end
