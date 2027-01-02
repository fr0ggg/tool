-- MAZZA DA GOLF (stella D, arma): i colpi normali restano. Al primo colpo e poi ogni quarto prendi la mira
-- sul nemico PIU' LONTANO (con la lingua di fuori, "MMM..."): li' spunta una buca con la bandierina e il
-- cerchio d'avviso. "SWING!" la pallina vola altissima e ricade dritta in testa a chi e' rimasto nel cerchio:
-- "BUCA IN UNO!" con coriandoli. Se si sposta in tempo: "FUORI DI UN SOFFIO...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GREEN = Color3.fromRGB(60, 190, 80)
	local FLAGC = Color3.fromRGB(255, 60, 60)
	local GOLD = Color3.fromRGB(255, 220, 80)
	local TONGUE = Color3.fromRGB(255, 120, 150)

	local function holeInOne(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		-- il nemico piu' lontano entro 60
		local list = G.targets(u.team, G.pos(u), 60)
		local far = list[#list] and list[#list].u
		local land = far and S.ground(G.pos(far)) or S.front(u, 20, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		S.say(u.model, "MMM... MIRA", WHITE, 0.8)
		S.show("meter", u, { tx = "POTENZA", c = GOLD, dur = 0.7 })
		-- la lingua di fuori
		local tongue = S.part({ size = Vector3.new(0.35, 0.12, 0.5), color = TONGUE, life = 0.8 })
		S.anim(0.75, function()
			if tongue.Parent and u.root then
				tongue.CFrame = u.root.CFrame * CFrame.new(0.25, 1.15, -0.75)
			end
		end)
		-- buca e bandierina (avviso per tutto il volo)
		S.warn(land, 3.5, 1.6, c)
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), cf = CFrame.new(land + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(15, 15, 15), life = 2.8 })
		local pole = S.part({ size = Vector3.new(0.18, 4, 0.18), color = WHITE, life = 2.8 })
		local flag = S.part({ size = Vector3.new(0.1, 1, 1.6), color = (item.colors and item.colors[3]) or FLAGC, neon = true, life = 2.8 })
		S.anim(0.4, function(a)
			local y = -4 + 4 * S.ease.back(a)
			if pole.Parent then
				pole.CFrame = CFrame.new(land + UP * (2 + y) + Vector3.new(0.9, 0, 0))
			end
			if flag.Parent then
				flag.CFrame = CFrame.new(land + UP * (3.4 + y) + Vector3.new(0.9, 0, 0.8))
			end
		end)
		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root) then
					return
				end
				S.fx("swing", { model = u.model, c = c, arc = 120, reach = 4, n = 1 })
				S.show("label", G.pos(u) + UP * 4, { tx = "SWING!", c = WHITE })
				local ball = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, life = 2 })
				local from = G.pos(u) + S.dir(u, ps.aim) * 1.5 - UP * 2
				S.fly(ball, from, land + UP * 0.4, 0.9, 30, function()
					S.remove(ball)
					if not u.alive then
						return
					end
					local n = S.hit(u, land, 3.5, 14 * k, { knock = 15, up = 25, stun = 0.8, fx = item.fx, bag = w })
					S.fx("pop", { pos = land + UP, r = 2, c = WHITE })
					if n > 0 then
						S.show("label", land + UP * 5, { tx = "BUCA IN UNO!", c = GOLD })
						S.show("confetti", land + UP * 3, { c = GOLD, c2 = GREEN, n = 18 })
						S.say(u.model, "SIII!", GOLD, 0.8)
					else
						S.say(land + UP * 3, "FUORI DI UN SOFFIO...", Color3.fromRGB(200, 200, 200), 1)
					end
					if flag.Parent then
						S.fade(flag, 0.8)
						S.fade(pole, 0.8)
						S.fade(hole, 0.8)
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return holeInOne(ps, item, w)
		end,
	}
end
