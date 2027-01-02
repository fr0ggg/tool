-- INSETTICIDA (stella J, aura): la nuvola tossica attorno a te resta. In piu' al nemico spuntano in testa
-- due ANTENNE da insetto che si agitano ("BZZ?") e sopra di lui compare una bomboletta spray gigante.
-- Cerchio verde (l'avviso), poi "PSSST!": una spruzzatina che lo fa tossire. La bomboletta si agita,
-- "CIAC CIAC!", nuovo cerchio... "PSSSSHHH!": nube enorme e lui finisce A ZAMPE ALL'ARIA, stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 220, 60)
	local YEL = Color3.fromRGB(255, 220, 50)
	local DARK = Color3.fromRGB(35, 35, 35)

	local function spray(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local c2 = item.colors[2] or YEL
		local ant = {}
		for i = 1, 2 do
			ant[i] = {
				rod = S.part({ size = Vector3.new(0.15, 1.6, 0.15), color = DARK, life = 3.2 }),
				tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c2, neon = true, life = 3.2 }),
			}
		end
		local can = S.prop("can", "spray", { c, c2, DARK }, 3.2)
		S.remove(can, 3)
		local st = { shake = 0 }
		S.say(G.pos(e) + UP * 4, "BZZ?", c2, 0.8)
		-- antenne in testa al nemico e bomboletta che lo segue dall'alto
		S.loop(function(dt, t)
			if not (e.alive and can.Parent) or t > 2.9 then
				return false
			end
			local head = G.pos(e) + UP * 2.6
			for i = 1, (st.free and 0 or 2) do
				local sg = (i == 1) and 1 or -1
				local wig = math.sin(t * 22 + i) * 0.3
				local cf = CFrame.new(head + Vector3.new(0.4 * sg, 0, 0)) * CFrame.Angles(0, 0, -sg * (0.35 + wig)) * CFrame.new(0, 0.8, 0)
				ant[i].rod.CFrame = cf
				ant[i].tip.CFrame = cf * CFrame.new(0, 0.85, 0)
			end
			local jit = Vector3.new(math.sin(t * 60), math.cos(t * 50), 0) * st.shake
			S.place(can, CFrame.new(head + Vector3.new(2.5, 3.5, 0) + jit) * CFrame.Angles(0, 0, 0.5))
			return true
		end, 3)
		local P
		local function puff(big)
			if not (u.alive and P) then
				return
			end
			local r = big and 7 or 5
			S.fx("cone", { c = c, dir = Vector3.new(-0.5, -1, 0), from = S.cf(can).Position, range = 6 })
			S.fx("cloud", { c = c, pos = P + UP * 2, r = r, time = big and 1.2 or 0.6 })
			S.show("smoke", P + UP * 2, { c = c, n = big and 12 or 6 })
			if big then
				S.show("label", P + UP * 7, { tx = "PSSSSHHH!", c = c, size = 1.3 })
				S.hit(u, P, r, 6 * k, { knock = 14, up = 18, stun = 0.8, fx = item.fx, bag = bag })
			else
				S.show("label", P + UP * 6, { tx = "PSSST!", c = c, size = 0.9 })
				S.hit(u, P, r, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				if e.alive then
					S.say(G.pos(e) + UP * 3, "COF COF!", c2, 0.6)
				end
			end
		end
		S.seq({
			{ 0.4, function()
				if e.alive then
					P = S.ground(G.pos(e))
					S.warn(P, 5, 0.6, c)
				end
			end },
			{ 1.0, function()
				puff(false)
			end },
			{ 1.4, function()
				if not (u.alive and e.alive) then
					return
				end
				st.shake = 0.35
				S.say(can, "CIAC CIAC!", c2, 0.6)
				P = S.ground(G.pos(e))
				S.warn(P, 7, 0.7, c)
			end },
			{ 2.1, function()
				st.shake = 0
				st.free = true
				puff(true)
				if P then
					S.say(P + UP * 5, "A ZAMPE ALL'ARIA!", c2, 0.9)
				end
				for i = 1, 2 do
					local a = ant[i]
					if a.tip.Parent then
						local p = a.tip.Position
						S.fly(a.tip, p, S.ground(p + Vector3.new((i == 1) and 3 or -3, 0, 2)), 0.5, 3)
						S.fade(a.rod, 0.3)
						S.fade(a.tip, 0.6)
					end
				end
			end },
			{ 2.6, function()
				if can.Parent then
					S.fade(can, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spray(ps, item)
		end,
	}
end
