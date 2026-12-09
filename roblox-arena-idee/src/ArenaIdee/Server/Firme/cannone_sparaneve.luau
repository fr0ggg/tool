-- CANNONE SPARANEVE (stella P, shoot): la raffica di neve finta che rallenta resta. Al primo colpo e poi
-- ogni quinto il cannone fa il GIOCOLIERE: spara tre palle di neve ad arco, una alla volta, che atterrano
-- una sopra l'altra in testa al nemico (ognuna col suo cerchio): "PLOF!", "PLOF!", "PLOF!". La torre di
-- neve traballa, "OPLA'... OPLA'...", lui cerca di tenerla in equilibrio... e "PATAPUNF!": crolla tutta
-- e lo lascia mezzo sepolto e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)

	local function tower(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.towT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[2] or Color3.fromRGB(255, 210, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local sizes = { 3, 2.4, 1.8 }
		local balls = {}
		local st = { wob = 0, tip = 0, fall = 0 }
		local function stackPos(i, t)
			local h = 5.6
			for j = 1, i - 1 do
				h = h + sizes[j] * 0.85
			end
			local lean = (math.sin(t * 7) * st.wob + st.tip) * (h - 4)
			return P + UP * (h + sizes[i] / 2 - st.fall * (h - 1)) + side * lean * 0.25
		end
		S.say(G.pos(u) + UP * 5, "PALLE IN ARRIVO!", cY, 0.6)
		for i = 1, 3 do
			local t0 = 0.05 + (i - 1) * 0.45
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.warn(P, 3, 0.6, c)
				local b = { p = S.part({ shape = "Ball", size = Vector3.new(sizes[i], sizes[i], sizes[i]), color = SNOW, mat = "Snow", life = L }), placed = false }
				balls[i] = b
				local from = G.pos(u) + UP * 2.5 + d * 1.5
				local to = stackPos(i, 0)
				S.anim(0.6, function(a)
					if not b.placed then
						b.p.CFrame = CFrame.new(from:Lerp(to, a) + UP * math.sin(a * math.pi) * 8)
					end
				end, function()
					b.placed = true
					if not u.alive then
						return
					end
					S.show("label", P + UP * (9 + i * 1.2), { tx = "PLOF!", c = SNOW, size = 0.7 + i * 0.1 })
					S.show("props", to, { mode = "ball", c = SNOW, n = 3 })
					S.hit(u, P, 3, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
				end)
			end, "sparaneve palla")
		end
		S.loop(function(dt, t)
			if not (balls[1] and balls[1].p.Parent) then
				return balls[1] == nil and u.alive
			end
			for i = 1, 3 do
				local b = balls[i]
				if b and b.placed and b.p.Parent then
					b.p.CFrame = CFrame.new(stackPos(i, t))
				end
			end
			return true
		end, L)
		S.seq({
			{ 1.6, function()
				S.say(P + UP * 13, "OPLA'... OPLA'...", cY, 0.8)
				S.anim(0.7, function(a)
					st.wob = 0.6 * a
				end)
				S.warn(P, 5, 0.95, c)
			end },
			{ 2.3, function()
				S.anim(0.25, function(a)
					st.tip = 1.2 * a
				end)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				st.wob = 0
				S.anim(0.25, function(a)
					st.fall = a
				end)
				S.show("label", P + UP * 7, { tx = "PATAPUNF!", c = c, size = 1.4 })
				S.show("smoke", P + UP, { c = SNOW, n = 8 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 5, 8 * k, { knock = 12, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				for i = 1, 3 do
					if balls[i] then
						S.fade(balls[i].p, 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.towT or 0) then
				return
			end
			G.after(0.1, function()
				tower(ps, item, w)
			end, "cannone_sparaneve")
		end,
	}
end
