-- ORTENSIA (stella Q, shield): ti nascondi nella grande palla di fiori come sempre. In piu' dal cespuglio
-- saltano via quattro pomponi di ortensia BLU che atterrano in cerchio attorno al nemico (il cerchio e'
-- l'avviso). Poi fanno quello che fanno le ortensie vere quando cambia la terra: CAMBIANO COLORE, uno
-- dopo l'altro, "BLU..." "VIOLA..." "ROSA!", come una miccia colorata. Quando sono tutti rosa gli
-- saltano stretti attorno e "TUTTE ROSA!", scoppiano insieme in una nuvola di fiorellini che lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(110, 160, 255)
	local VIOLET = Color3.fromRGB(170, 120, 230)
	local PINK = Color3.fromRGB(255, 130, 190)
	local LEAF = Color3.fromRGB(70, 150, 70)
	local N = 4

	local function pompons(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cR = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local R = 3.4
		local balls, leaves = {}, {}
		local col = {}
		local st = {}
		for i = 1, N do
			local a = i * math.pi * 2 / N
			local Q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 1.2
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = cB, mat = "Pebble", life = 3.4, pos = G.pos(u) + UP * 3 })
			leaves[i] = S.part({ size = Vector3.new(2.6, 0.2, 1), color = LEAF, mat = "Grass", transp = 1, life = 3.4, cf = CFrame.new(Q - UP * 1) * CFrame.Angles(0, a, 0) })
			col[i] = 0
			G.after(0.08 * i, function()
				if balls[i].Parent then
					S.fly(balls[i], balls[i].Position, Q, 0.4, 6, function()
						leaves[i].Transparency = 0
						S.fx("poof", { c = cB, pos = Q, r = 1.2 })
					end)
				end
			end, "ortensia salto")
		end
		S.say(G.pos(u) + UP * 6, "CAMBIO DI TERRA!", LEAF, 0.8)
		S.warn(P, R + 1.6, 1.1, cR)
		-- la miccia di colore: ogni pompon passa da blu a viola a rosa, uno dopo l'altro
		S.loop(function(dt, t)
			if not balls[1].Parent then
				return false
			end
			for i = 1, N do
				local x = math.clamp((t - 0.5 - (i - 1) * 0.18) / 0.4, 0, 1)
				col[i] = x
				local cc = (x < 0.5) and cB:Lerp(VIOLET, x * 2) or VIOLET:Lerp(cR, (x - 0.5) * 2)
				if t > 0.45 then
					balls[i].Color = cc
					balls[i].Size = Vector3.new(2.4, 2.4, 2.4) * (1 + 0.15 * math.abs(math.sin(t * 9 + i)) * x)
				end
			end
			return t < 1.6
		end, 1.7)
		S.seq({
			{ 0.6, function()
				S.show("label", P + UP * 6, { tx = "BLU...", c = cB, size = 0.8 })
				local _, list = S.hit(u, P, R + 1.6, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.show("glyphs", list[j].u, { tx = "*", c = cB, n = 4, mode = "rise" })
				end
			end },
			{ 0.95, function()
				S.show("label", P + UP * 6.5, { tx = "VIOLA...", c = VIOLET, size = 0.9 })
			end },
			{ 1.3, function()
				S.show("label", P + UP * 7, { tx = "ROSA!", c = cR, size = 1 })
			end },
			{ 1.5, function()
				-- i pomponi rosa saltano stretti attorno a dove e' adesso il nemico
				if e.alive and (G.pos(e) - P).Magnitude < 10 then
					st.P2 = S.ground(G.pos(e))
				end
				local Q2 = st.P2 or P
				for i = 1, N do
					local a = i * math.pi * 2 / N
					if balls[i].Parent then
						S.fly(balls[i], balls[i].Position, Q2 + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.4 + UP * 1.2, 0.3, 3)
					end
					S.fade(leaves[i], 0.3)
				end
				S.warn(Q2, R + 0.6, 0.6, cR)
			end },
			{ 2.1, function()
				for i = 1, N do
					if balls[i].Parent then
						S.fx("pop", { c = cR, pos = balls[i].Position, r = 2 })
						S.remove(balls[i])
					end
				end
				if not u.alive then
					return
				end
				local Q2 = st.P2 or P
				S.show("label", Q2 + UP * 8, { tx = "TUTTE ROSA!", c = cR, size = 1.3 })
				S.show("props", Q2 + UP * 2, { mode = "ball", c = cR, c2 = VIOLET, n = 14, size = 0.45 })
				S.hit(u, Q2, R + 0.6, 9 * k, { knock = 24, up = 14, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				pompons(ps, item)
			end, "ortensia")
		end,
	}
end
