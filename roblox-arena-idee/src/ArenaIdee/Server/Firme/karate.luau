-- KARATE (stella E, arma da mischia): i colpi di taglio normali restano. Al primo colpo e poi ogni quarto
-- ti inchini ("OSS...") e davanti al nemico spunta una pila di tavolette di legno su due mattoni (con un
-- cerchio a terra: l'avviso). Una grande mano di luce si alza sopra la pila e cala di taglio: "HAI-YA!",
-- le tavolette si spezzano a meta' e volano via a pezzi, e chi c'era dietro viene sbalzato indietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(205, 160, 105)
	local BRICK = Color3.fromRGB(165, 75, 55)
	local WHITE = Color3.fromRGB(255, 250, 235)

	local function chop(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WHITE)
		local dir = S.dir(u, ps.aim)
		local foe = G.nearestEnemy(u.team, G.pos(u) + dir * 8, 12)
		local spot = S.ground(foe and G.pos(foe) or (G.pos(u) + dir * 6))
		dir = G.flatDir(G.pos(u), spot)
		-- la pila sta tra te e lui, un passo davanti al nemico
		local stack = S.ground(spot - dir * 1.5)
		local face = S.face(stack, dir)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		S.say(u.model, "OSS...", WHITE, 0.6)
		S.show("bubble", u, { tx = "...", c = WHITE, dur = 0.5 })
		S.warn(spot, 3.5, 0.7, c)
		local parts = {}
		for i = -1, 1, 2 do
			parts[#parts + 1] = S.part({ size = Vector3.new(0.9, 1.2, 1.4), cf = face * CFrame.new(i * 1.2, 0.6, 0), color = BRICK, mat = "Brick", life = 2 })
		end
		local boards = {}
		for j = 1, 4 do
			local b = S.part({ size = Vector3.new(3.4, 0.25, 1.3), cf = face * CFrame.new(0, 1.2 + j * 0.28, 0), color = WOOD, mat = "Wood", life = 2 })
			boards[j] = b
		end
		-- la mano di taglio: si alza piano, poi cala di colpo
		local hand = S.part({ size = Vector3.new(0.5, 3, 1.6), color = c, neon = true, transp = 0.2, life = 1.6 })
		local top = face * CFrame.new(0, 8, 0)
		local low = face * CFrame.new(0, 2.2, 0)
		local high = face * CFrame.new(0, 9, 0)
		S.anim(0.55, function(a)
			if hand.Parent then
				hand.CFrame = top:Lerp(high, a) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end, function()
			S.anim(0.12, function(a)
				if hand.Parent then
					hand.CFrame = high:Lerp(low, a) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end)
		end)
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", stack + UP * 5, { tx = "HAI-YA!", c = c, size = 1.3 })
				S.shake(stack, 0.7)
				S.fade(hand, 0.3)
				-- ogni tavoletta si spezza in due meta' che volano ai lati
				for j = 1, #boards do
					local b = boards[j]
					if b.Parent then
						local cf = b.CFrame
						b:Destroy()
						for s = -1, 1, 2 do
							local half = S.part({ size = Vector3.new(1.6, 0.25, 1.3), cf = cf * CFrame.new(s * 0.85, 0, 0), color = WOOD, mat = "Wood", life = 1.2 })
							local to = S.ground((cf * CFrame.new(s * (3 + j), 0, -2)).Position)
							S.fly(half, half.Position, to + UP * 0.3, 0.6, 2 + j * 0.6, nil, s * 1.5)
						end
					end
				end
				S.show("props", stack + UP * 2, { c = WOOD, n = 6 })
				S.fx("pop", { pos = stack + UP * 2, r = 3, c = WOOD })
				S.cone(u, stack - dir * 1.5, dir, 6, 80, 10 * k, { knock = 70, up = 15, fx = item.fx, bag = w })
				for i = 1, #parts do
					S.fade(parts[i], 0.6)
				end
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
			return chop(ps, item, w)
		end,
	}
end
