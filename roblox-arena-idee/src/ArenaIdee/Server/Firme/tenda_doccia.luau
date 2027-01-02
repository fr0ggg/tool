-- TENDA DELLA DOCCIA (stella N, shield): la tendina a paperelle dove i colpi restano impigliati resta. In
-- piu' sopra il nemico compare un'asta rotonda con gli anellini e la tenda corre tutto attorno a lui,
-- "SCIUFF!", chiudendolo dentro come in una cabina (il cerchio e' l'avviso). Intanto i proiettili che ti
-- arrivano vicino finiscono impigliati e volano dentro la cabina come bolle. Dentro e' tutto un "POP! POP!"
-- di bolle e poi "TA-DAA!": la tenda si spalanca e una doccia di schiuma lo spinge fuori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUCK = Color3.fromRGB(255, 215, 50)
	local N = 8
	local RAD = 3.6

	local function cabin(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(150, 210, 255)
		local cB = item.colors[2] or Color3.fromRGB(250, 250, 250)
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local panels, dots = {}, {}
		for i = 1, N do
			panels[i] = S.part({ size = Vector3.new(2.9, 6, 0.15), color = (i % 2 == 0) and cB or cA, mat = "Fabric", transp = 0.1, life = L })
			if i % 2 == 0 then
				dots[#dots + 1] = { p = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.3), color = DUCK, life = L }), i = i }
			end
		end
		local rail = S.part({ shape = "Cylinder", size = Vector3.new(0.2, RAD * 2 + 0.6, RAD * 2 + 0.6), color = Color3.fromRGB(200, 205, 215), mat = "Metal", transp = 0.5, life = L, cf = CFrame.new(P + UP * 6.6) * CFrame.Angles(0, 0, math.pi / 2) })
		local st = { open = 0, r = RAD, y = 0, caught = 0 }
		S.loop(function(dt, t)
			if not rail.Parent then
				return false
			end
			for i = 1, N do
				local a = (i - 1) / N * math.pi * 2 * st.open + st.open * 0.6
				local pos = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (3.4 + st.y)
				local cf = CFrame.lookAt(pos, Vector3.new(P.X, pos.Y, P.Z)) * CFrame.Angles(math.sin(t * 8 + i) * 0.04, 0, 0)
				panels[i].CFrame = cf
				for j = 1, #dots do
					if dots[j].i == i then
						dots[j].p.CFrame = cf * CFrame.new(0, 0.6, 0.15)
					end
				end
			end
			return true
		end, L)
		-- la tenda corre attorno al nemico (avviso)
		S.warn(P, RAD, 0.95, c)
		S.say(P + UP * 8, "SCIUFF!", cA, 0.7)
		S.anim(0.6, function(a)
			st.open = S.ease.out(a)
		end)
		-- i proiettili vicino a te restano impigliati e volano nella cabina
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 1.6 then
				return false
			end
			local list = S.projectiles(u, G.pos(u), 12)
			for i = 1, #list do
				local p = list[i]
				local from = p.pos
				S.absorb(p)
				st.caught = st.caught + 1
				local b = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cA, mat = "Glass", transp = 0.4, life = 1.5 })
				S.fly(b, from, P + UP * 3, 0.5, 4, function()
					S.fade(b, 0.2)
				end)
				S.say(from, "IMPIGLIATO!", cA, 0.6)
			end
			return true
		end, 1.7)
		for i = 1, 2 do
			G.after(0.95 + (i - 1) * 0.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (5 + i), { tx = "POP! POP!", c = cB, size = 0.8 })
				S.show("props", P + UP * 3, { mode = "ball", c = cA, c2 = cB, n = 6, size = 0.4 })
				S.hit(u, P, RAD, 3 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
			end, "tenda pop")
		end
		G.after(1.45, function()
			S.warn(P, RAD + 1.5, 0.7, c)
			S.say(P + UP * 8, "E ADESSO...", DUCK, 0.6)
		end, "tenda avviso")
		G.after(2.15, function()
			if not u.alive then
				return
			end
			local extra = math.min(st.caught, 4) * 1.5
			S.show("label", P + UP * 7, { tx = "TA-DAA!", c = DUCK, size = 1.4 })
			S.show("confetti", P + UP * 4, { c = cA, c2 = DUCK, n = 16 })
			S.fx("geyser", { c = cB, pos = P, r = 4 })
			S.hit(u, P, RAD + 1.5, (6 + extra) * k, { knock = 35, up = 8, slow = 1.2, fx = item.fx, bag = bag })
			S.anim(0.5, function(a)
				st.r = RAD + a * 6
				st.y = a * 4
			end)
			for i = 1, N do
				S.fade(panels[i], 0.5)
			end
			for j = 1, #dots do
				S.fade(dots[j].p, 0.5)
			end
			S.fade(rail, 0.5)
		end, "tenda tadaa")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				cabin(ps, item)
			end, "tenda doccia")
		end,
	}
end
