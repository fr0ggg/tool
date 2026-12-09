-- FORCINE (stella L, shoot): il ventaglio di forcine resta. Al primo colpo e poi ogni cinque lanci una
-- FORCINA gigante che vola girando e si pianta per terra accanto al nemico con le due punte in su, come
-- un DIAPASON (prima il cerchio d'avviso). Le punte si stringono, "CRIIIC...", e poi scattano: "TWANG!".
-- Vibrano cosi' forte che l'onda di suono lo stordisce e lo fa girare confuso, poi rimbomba ancora:
-- "UUUMMM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HP = 8

	local function twang(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or Color3.fromRGB(35, 35, 40)
		local cT = item.colors[2] or Color3.fromRGB(240, 195, 80)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 220, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 2.8
		local F = CFrame.lookAt(Q, Q - d)
		local T = 3.2
		local prongs, tips = {}, {}
		for i = 1, 2 do
			prongs[i] = S.part({ size = Vector3.new(0.45, HP, 0.45), color = cP, mat = "Metal", life = T })
			tips[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cT, life = T })
		end
		local bend = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.9, 1.9), color = cP, mat = "Metal", life = T })
		local st = { fly = 0, from = G.pos(u) + UP * 2, pinch = 0, amp = 0, t0 = 0 }
		S.loop(function(dt, t)
			if not bend.Parent then
				return false
			end
			local base
			if st.fly < 1 then
				local a = st.fly
				local p = st.from:Lerp(Q, a) + UP * (6 * 4 * a * (1 - a))
				base = CFrame.lookAt(p, p - d) * CFrame.Angles(0, 0, (1 - a) * math.pi * 4)
			else
				base = F
			end
			bend.CFrame = base * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, math.pi / 2, 0)
			local vib = st.amp * math.sin((t - st.t0) * 55)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				local lean = sx * (0.06 - 0.06 * st.pinch + vib)
				local pc = base * CFrame.new(sx * 0.8 * (1 - 0.6 * st.pinch), 0.5, 0) * CFrame.Angles(0, 0, -lean)
				prongs[i].CFrame = pc * CFrame.new(0, HP / 2, 0)
				tips[i].CFrame = pc * CFrame.new(0, HP, 0)
			end
			return t < T - 0.05
		end, T)
		S.anim(0.45, function(a)
			st.fly = a
		end, function()
			st.fly = 1
			S.fx("thud", { pos = Q, r = 2.5 })
			S.say(Q + UP * (HP + 2), "DIAPASON!", cT, 0.7)
		end)
		S.warn(P, 5, 1.2, c)
		S.seq({
			{ 0.6, function()
				S.say(Q + UP * (HP - 2), "CRIIIC...", cP, 0.6)
				S.anim(0.5, function(a)
					st.pinch = S.ease.inOut(a)
				end)
			end },
			{ 1.2, function()
				st.pinch = 0
				st.amp = 0.3
				st.t0 = G.now()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * (HP + 1), { tx = "TWANG!", c = cT, size = 1.4 })
				S.show("ring", Q + UP * 4, { c = c, r = 7 })
				S.shake(Q, 0.8)
				local _, list = S.hit(u, P, 5, 7 * k, { knock = 12, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.4)
				end
				S.warn(P, 5, 1.0, c)
				S.anim(1.6, function(a)
					st.amp = 0.3 * (1 - a)
				end)
			end },
			{ 1.75, function()
				if u.alive then
					S.show("ring", Q + UP * 4, { c = c, r = 6 })
					S.hit(u, P, 5, 3 * k, { knock = 8, fx = item.fx, bag = w })
				end
			end },
			{ 2.2, function()
				if u.alive then
					S.say(Q + UP * (HP + 1), "UUUMMM!", c, 0.6)
					S.show("ring", Q + UP * 4, { c = c, r = 8 })
					S.hit(u, P, 5, 3 * k, { knock = 16, up = 6, fx = item.fx, bag = w })
				end
			end },
			{ 2.7, function()
				for _, p in ipairs({ prongs[1], prongs[2], tips[1], tips[2], bend }) do
					if p.Parent then
						S.fade(p, 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			twang(ps, item, w)
		end,
	}
end
