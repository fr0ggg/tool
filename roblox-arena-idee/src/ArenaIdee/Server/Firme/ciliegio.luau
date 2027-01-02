-- CILIEGIO (stella H, aura): la pioggia di petali che fa innamorare resta. In piu' dal ciliegio si stacca
-- una coppia di ciliegie col picciolo, che ti gira sopra la testa come una fionda ("CILIEGINE IN COPPIA!").
-- Sotto il nemico si accende un cerchio rosa e le ciliegie volano roteando fino a lui: si arrotolano
-- attorno alle sue gambe e lo legano ("LEGATO!"). Poi scoppiano una dopo l'altra in petali: "POP! POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 20, 40)
	local STEM = Color3.fromRGB(90, 140, 50)
	local PINK = Color3.fromRGB(255, 180, 210)

	local function bola(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local pink = G.fxColor(item.fx, item.colors[1] or PINK)
		local e = S.enemy(u, 36)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local balls = {}
		for i = 1, 2 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = RED, mat = "Glass", life = 3 })
		end
		local stem = S.part({ size = Vector3.new(0.18, 0.18, 2.4), color = STEM, life = 3 })
		local st = { c = G.pos(u) + UP * 4.5, r = 1.4, spin = 0 }
		local function put()
			local off = Vector3.new(math.cos(st.spin), 0, math.sin(st.spin)) * st.r
			local a, b = st.c + off, st.c - off
			if balls[1].Parent then
				balls[1].CFrame = CFrame.new(a)
			end
			if balls[2].Parent then
				balls[2].CFrame = CFrame.new(b)
			end
			if stem.Parent then
				stem.Size = Vector3.new(0.18, 0.18, st.r * 2)
				stem.CFrame = CFrame.lookAt(st.c, a)
			end
		end
		S.say(u.model, "CILIEGINE IN COPPIA!", RED, 0.9)
		S.warn(P, 3.5, 0.95, pink)
		S.show("spot", P, { c = pink, r = 3, dur = 0.95 })
		-- gira sopra la testa, poi vola roteando verso il nemico
		local from = st.c
		S.anim(0.35, function(a, dt)
			st.spin = st.spin + dt * 14
			if u.alive then
				st.c = G.pos(u) + UP * 4.5
				from = st.c
			end
			put()
		end, function()
			S.anim(0.6, function(a, dt)
				st.spin = st.spin + dt * 16
				st.c = from:Lerp(P + UP * 1.2, a) + UP * (7 * 4 * a * (1 - a))
				put()
			end, function()
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, 3.5, 8 * k, { knock = 0, fx = item.fx, bag = bag })
				local v = list and list[1] and list[1].u
				if v then
					S.status(v, "glue", 1.3, 1, u)
				end
				S.show("label", P + UP * 5, { tx = "LEGATO!", c = RED, size = 1 })
				S.warn(P, 2.5, 1.1, RED)
				-- si arrotolano attorno alle gambe
				S.anim(1.1, function(a, dt)
					st.spin = st.spin + dt * 10
					st.r = 1.4 - 0.5 * a
					st.c = (v and v.alive) and (G.pos(v) - UP * 1.5) or (P + UP * 1)
					put()
				end, function()
					for i = 1, 2 do
						G.after((i - 1) * 0.25, function()
							local b = balls[i]
							if not b.Parent then
								return
							end
							local bp = b.Position
							S.remove(b)
							S.fx("pop", { pos = bp, r = 2, c = RED })
							S.show("confetti", bp, { c = pink, c2 = Color3.new(1, 1, 1), n = 8 })
							S.show("label", bp + UP * 3, { tx = "POP!", c = RED, size = 0.8 })
							if u.alive then
								S.hit(u, bp, 2.5, 4 * k, { knock = 22, fx = item.fx, bag = bag })
							end
						end, "ciliegie")
					end
					S.remove(stem, 0.3)
				end)
			end)
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bola(ps, item)
		end,
	}
end
