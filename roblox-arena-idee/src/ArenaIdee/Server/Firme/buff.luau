-- BUFF (stella G, potere): il potenziamento di squadra normale resta. In piu' sopra la tua testa si
-- impilano uno sull'altro cinque "+" verdi e dorati, "+1! +2! +3!...", e la pila traballa sempre di piu'.
-- Cinque sono troppi: "OVERBUFF!". Sul nemico si accende il cerchio e la torre di piu' gli crolla
-- addosso: la cima, il "+" piu' grosso, gli cade in testa con un "BOING!" e gli altri si schiantano in
-- fila dietro di lui, uno dopo l'altro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 230, 110)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local N = 5

	local function tower(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local green = item.colors[1] or GREEN
		local gold = item.colors[2] or GOLD
		local fxc = G.fxColor(item.fx, green)
		-- un "+" = due barre
		local plus = {}
		local function makePlus(i)
			local col = (i % 2 == 1) and green or gold
			local s = (i == N) and 1.4 or 1
			plus[i] = {
				S.part({ size = Vector3.new(2.2, 0.6, 0.6) * s, color = col, neon = true, life = 3.4 }),
				S.part({ size = Vector3.new(0.6, 2.2, 0.6) * s, color = col, neon = true, life = 3.4 }),
				s = s,
			}
		end
		local function put(i, cf)
			local p = plus[i]
			if p and p[1].Parent then
				p[1].CFrame = cf
				p[2].CFrame = cf
			end
		end
		local count, mode = 0, "stack"
		for i = 1, N do
			G.after((i - 1) * 0.22, function()
				if not u.alive then
					return
				end
				makePlus(i)
				count = i
				S.show("label", G.pos(u) + UP * (4 + i * 1.8), { tx = "+" .. i .. "!", c = (i % 2 == 1) and green or gold, size = 0.7 })
			end, "buff")
		end
		S.loop(function(dt, t)
			if mode ~= "stack" or not (u.alive and u.root) then
				return false
			end
			local wob = math.sin(t * 9) * 0.04 * count
			for i = 1, count do
				local cf = CFrame.new(G.pos(u) + UP * 3) * CFrame.Angles(0, 0, wob) * CFrame.new(0, i * 1.8, 0) * CFrame.Angles(0, t * 2, 0)
				put(i, cf)
			end
			return t < 3
		end, 3)
		G.after(1.25, function()
			if not (u.alive and u.root) then
				return
			end
			S.say(u.model, "OVERBUFF!", gold, 0.9)
			S.show("sparkle", u, { c = green, n = 8 })
			local e = S.enemy(u, 45)
			if not e then
				mode = "pop"
				S.show("confetti", G.pos(u) + UP * 8, { c = green, c2 = gold, n = 12 })
				for i = 1, N do
					if plus[i] then
						S.fade(plus[i][1], 0.3)
						S.fade(plus[i][2], 0.3)
					end
				end
				return
			end
			local at = S.ground(G.pos(e)); print("DBG lock", G.now(), at, G.pos(u), e.isFighter, e.item and e.item.id); S.loop(function(dt,t) print("DBG e", t, G.pos(e), G.pos(u)) return t < 1 end, 1.1)
			local d = G.flatDir(G.pos(u), at)
			S.warn(at - d * 2.4, 6, 0.75, fxc)
			-- crolla: la cima cade per prima, sul nemico; le altre in fila verso di te
			G.after(0.6, function()
				mode = "fall"
				if not u.alive then
					return
				end
				for i = N, 1, -1 do
					local p = plus[i]
					local spot = at - d * (N - i) * 1.2
					if p and p[1].Parent then
						local from = p[1].Position
						G.after((N - i) * 0.1, function()
							if not (p[1].Parent and u.alive) then
								return
							end
							S.fly(p[1], from, spot + UP * 1.2, 0.3, 3, nil, 1)
							S.fly(p[2], from, spot + UP * 1.2, 0.3, 3, function()
								if not u.alive then
									return
								end
								S.fx("thud", { pos = spot, r = 2.5 }); print("DBG land", i, G.now(), spot, e.alive and G.pos(e))
								if i == N then
									S.show("label", at + UP * 5, { tx = "BOING!", c = gold, size = 1.2 })
									S.hit(u, at, 3.5, 9 * k, { knock = 35, up = 15, fx = item.fx, bag = bag })
								else
									S.hit(u, spot, 2.5, 3 * k, { knock = 8, fx = item.fx, bag = bag })
								end
								S.fade(p[1], 0.5)
								S.fade(p[2], 0.5)
							end, 1)
						end, "buff")
					end
				end
			end, "buff")
		end, "buff")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			tower(ps, item)
		end,
	}
end
