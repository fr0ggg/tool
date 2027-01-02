-- BORSA DELLA SPESA (stella P, melee): le borsate normali restano. Al primo colpo e poi ogni quarto fai
-- girare la borsa piena sopra la testa come un lanciatore del martello, "GIRA... GIRA...", finche' un manico
-- si strappa, "STRAP!", e la borsa vola ad arco sul nemico (il cerchio e' l'avviso): "TUNF!". Si rovescia e
-- la spesa schizza fuori: una mela, una pagnotta e un cavolo gli rimbalzano addosso uno dopo l'altro
-- (ognuno col suo cerchietto). "SPESA FATTA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CANVAS = Color3.fromRGB(225, 210, 170)
	local FOOD = {
		{ "Ball", Vector3.new(1.2, 1.2, 1.2), Color3.fromRGB(220, 40, 40), "MELA!" },
		{ "Cylinder", Vector3.new(2.4, 0.9, 0.9), Color3.fromRGB(205, 150, 80), "PAGNOTTA!" },
		{ "Ball", Vector3.new(1.6, 1.5, 1.6), Color3.fromRGB(120, 200, 90), "CAVOLO!" },
	}

	local function hammer(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.borsaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or CANVAS
		local cG = item.colors[2] or Color3.fromRGB(70, 150, 80)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local L = 3
		local sack = S.part({ size = Vector3.new(1.8, 2, 1), color = cB, mat = "Fabric", life = L })
		local strap = S.part({ size = Vector3.new(0.2, 0.2, 3.5), color = cG, mat = "Fabric", life = L })
		local st = { a = 0, w = 6, spin = true }
		S.loop(function(dt)
			if not (sack.Parent and u.alive and u.root) then
				return false
			end
			if st.spin then
				st.a = st.a + st.w * (dt or 0.03)
				local hand = u.root.Position + UP * 2.5
				local p = hand + Vector3.new(math.cos(st.a), 0.15, math.sin(st.a)) * 4
				sack.CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(st.a), 0, math.cos(st.a)))
				strap.CFrame = CFrame.lookAt((hand + p) / 2, p)
			end
			return true
		end, L)
		S.anim(0.8, function(a)
			st.w = 6 + 14 * a
		end)
		S.say(u.model, "GIRA... GIRA...", cG, 0.7)
		S.warn(P, 3, 1.35, c)
		S.seq({
			{ 0.8, function()
				if not (u.alive and sack.Parent) then
					return
				end
				st.spin = false
				S.show("label", G.pos(u) + UP * 5, { tx = "STRAP!", c = cG, size = 0.8 })
				S.fly(strap, strap.Position, strap.Position + UP * 4, 0.4, 1, nil, 2)
				S.fade(strap, 0.4)
				S.fly(sack, sack.Position, P + UP * 1, 0.55, 6, nil, 2)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5.5, { tx = "TUNF!", c = cB, size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 6 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag })
			end },
		})
		-- la spesa esce dalla borsa e rimbalza sul nemico, un pezzo alla volta
		for i = 1, 3 do
			local f = FOOD[i]
			local tHit = 1.95 + (i - 1) * 0.3
			S.seq({
				{ tHit - 0.55, function()
					if not u.alive then
						return
					end
					local Q = P + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.8
					S.warn(Q, 2.4, 0.55, f[3])
					local p = S.part({ shape = f[1], size = f[2], color = f[3], life = 1.6 })
					S.fly(p, P + UP * 1.5, Q + UP * 1.5, 0.55, 5, function()
						S.fly(p, Q + UP * 1.5, S.ground(Q + (Q - P).Unit * 5) + UP * 0.6, 0.4, 2)
						S.fade(p, 0.6)
					end, 2)
				end },
				{ tHit, function()
					if not u.alive then
						return
					end
					local Q = P + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.8
					S.show("label", Q + UP * (4.5 + i * 0.4), { tx = f[4], c = f[3], size = 0.7 })
					S.hit(u, Q, 2.4, 3 * k, { knock = (i == 3) and 18 or 5, up = (i == 3) and 8 or 3, fx = item.fx, bag = bag })
				end },
			})
		end
		S.seq({
			{ 2.65, function()
				S.say(P + UP * 6, "SPESA FATTA!", cG, 0.5)
				S.fade(sack, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.borsaT or 0) then
				return
			end
			hammer(ps, item, w)
		end,
	}
end
