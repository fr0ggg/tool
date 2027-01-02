-- GONFIARSI (stella K, buff): ti gonfi e galleggi come sempre. In piu' accanto a te spunta una pompa da
-- bicicletta che pompa ("PUMP! PUMP! PUMP!") e sopra la tua testa cresce un palloncino rosa. Pieno, si
-- stacca e vola sopra il nemico (a terra si accende il cerchio)... poi qualcuno molla il nodo: "PFFFRRRT!",
-- il palloncino schizza a fiori impazziti dentro il cerchio travolgendo chi c'e', e cade floscio: "fiuu...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(60, 60, 70)
	local METAL = Color3.fromRGB(190, 190, 200)

	local function balloon(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local pink = item.colors[2] or Color3.fromRGB(255, 150, 190)
		local c = G.fxColor(item.fx, pink)
		local pump = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = DARK, life = 1.2 })
		local rod = S.part({ size = Vector3.new(0.2, 1.4, 0.2), color = METAL, mat = "Metal", life = 1.2 })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.35, 0.35), color = DARK, life = 1.2 })
		local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = pink, mat = "Glass", transp = 0.1, life = 3.4 })
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4) * sz, color = pink, life = 3.4 })
		local st = { r = 1, push = 0, mode = "head", spin = 0, pos = G.pos(u) + UP * 5 }
		S.loop(function(dt, t)
			if st.done or not ball.Parent then
				return false
			end
			if st.mode == "head" and u.alive then
				st.pos = G.pos(u) + UP * (4.5 + st.r / 2)
				local side = u.root.CFrame.RightVector
				local base = S.ground(G.pos(u) + side * 3)
				if pump.Parent then
					pump.CFrame = CFrame.new(base + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2)
					rod.CFrame = CFrame.new(base + UP * (3.4 - st.push))
					grip.CFrame = CFrame.new(base + UP * (4.1 - st.push))
				end
			end
			st.spin = st.spin + dt * (st.mode == "zoom" and 25 or 1)
			ball.Size = Vector3.new(st.r, st.r * 1.15, st.r)
			ball.CFrame = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, math.sin(st.spin) * 0.3)
			knot.CFrame = ball.CFrame * CFrame.new(0, -st.r * 0.6, 0)
			return t < 3.4
		end, 3.5)
		for i = 1, 3 do
			G.after((i - 1) * 0.25, function()
				if not (u.alive and ball.Parent) then
					return
				end
				S.anim(0.22, function(a)
					st.push = math.sin(a * math.pi) * 0.9
					st.r = (1 + (i - 1) * 1.4 + 1.4 * a) * sz
				end)
				S.say(pump, "PUMP!", pink, 0.3)
			end, "gonfiarsi pompa")
		end
		S.show("meter", u, { tx = "ARIA", c = pink, dur = 0.75 })
		S.seq({
			{ 0.8, function()
				if not (u.alive and ball.Parent) then
					return
				end
				S.fade(pump, 0.2)
				S.fade(rod, 0.2)
				S.fade(grip, 0.2)
				st.mode = "fly"
				local e = S.enemy(u, 45)
				local P = S.ground(e and e.alive and G.pos(e) or S.front(u, 14))
				st.P = P
				S.warn(P, 6 * sz, 1.0, c)
				S.say(ball, "PALLONCINO IN PARTENZA!", pink, 0.6)
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P + UP * 6, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
				end)
			end },
			{ 1.8, function()
				local P = st.P
				if not (P and u.alive and ball.Parent) then
					return
				end
				st.mode = "zoom"
				S.show("label", P + UP * 8, { tx = "PFFFRRRT!", c = pink, size = 1.4 })
				S.show("smoke", P + UP * 5, { c = pink, n = 6 })
				local seen = {}
				local R = 5.5 * sz
				local prev = st.pos
				local r0 = st.r
				S.anim(1.0, function(a)
					local th = a * 7
					local rr = R * math.cos(3 * th)
					st.pos = P + Vector3.new(math.cos(th) * rr, 3 + math.sin(a * 30), math.sin(th) * rr)
					st.r = r0 * (1 - 0.6 * a)
					if u.alive then
						S.sweep(u, prev, st.pos, 2.5 * sz, 10 * k, { knock = 30, up = 8, fx = item.fx, bag = bag }, seen)
					end
					prev = st.pos
				end, function()
					st.mode = "flop"
					local from = st.pos
					S.anim(0.3, function(a)
						st.pos = from:Lerp(P + UP * 0.4, a * a)
						st.r = r0 * (0.4 - 0.15 * a)
					end)
					S.say(P + UP * 3, "fiuu...", pink, 0.8)
				end)
			end },
			{ 3.3, function()
				st.done = true
				S.fade(ball, 0.2)
				S.fade(knot, 0.2)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			balloon(ps, item)
		end,
	}
end
