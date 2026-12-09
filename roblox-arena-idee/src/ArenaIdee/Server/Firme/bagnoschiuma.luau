-- BAGNOSCHIUMA (stella J, aura): la nuvola di schiuma che rallenta resta. In piu' sulla testa del nemico
-- cade una spruzzata di bagnoschiuma ("SHAMPOO!") e comincia a crescere una PETTINATURA DI SCHIUMA: una bolla
-- sopra l'altra, sempre piu' alta, che dondola ("TRABALLA..."). A terra si accende il punto dove cadra' e...
-- "SPLOF!": la torre di schiuma crolla di lato e travolge chi c'e', lasciandolo scivoloso e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(235, 248, 255)
	local BLUE = Color3.fromRGB(120, 200, 255)

	local function tower(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		print('DBG start', G.now())
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local cF = item.colors[2] or FOAM
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local N = 7
		local balls = {}
		-- st.n = bolle visibili, st.wob = dondolio, st.fall = 0 in piedi / 1 a terra
		local st = { n = 0, wob = 0, fall = 0 }
		local base = P + UP * 5
		S.loop(function(dt, t)
			if st.done then
				return false
			end
			local rot = CFrame.fromAxisAngle(side, -(st.fall * 1.2 + math.sin(t * 7) * st.wob))
			for i = 1, #balls do
				local b = balls[i]
				if b and b.Parent then
					local off = UP * ((i - 1) * 1.5 * sz) + side * math.sin(i * 1.7) * 0.3
					b.CFrame = CFrame.new(base + rot:VectorToWorldSpace(off))
				end
			end
			return t < 3.4
		end, 3.4)
		S.warn(P, 3.6, 0.6, c)
		local bottle = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.3, 1.3), color = c, life = 0.9,
			cf = CFrame.new(P + UP * 10) * CFrame.Angles(0, 0, -math.pi / 2) })
		S.say(bottle, "SHAMPOO!", c, 0.6)
		S.fade(bottle, 0.8)
		for i = 1, N do
			G.after(0.3 + i * 0.13, function()
				if not u.alive then
					return
				end
				local s = (1.8 - i * 0.12) * sz
				balls[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cF, transp = 0.15, mat = "Glass", life = 3.4 - i * 0.13 })
				st.n = i
			end, "bagnoschiuma bolla")
		end
		S.seq({
			{ 0.6, function()
				if u.alive then
					S.hit(u, P, 3.6, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
				end
			end },
			{ 1.3, function()
				print('DBG 1.3', G.now()); st.wob = 0.18
				S.say(base + UP * 10, "TRABALLA...", c, 0.8)
				S.warn(P + d * 1.5, 5.5 * sz, 1.2, c)
			end },
			{ 2.2, function()
				print('DBG 2.2', G.now()); st.wob = 0
				S.anim(0.3, function(a)
					st.fall = a * a
				end)
			end },
			{ 2.5, function()
				local L = P + d * 1.5
				print('DBG 2.5', u.alive, (G.pos(e) - L).Magnitude, e.alive)
				S.show("label", L + UP * 6, { tx = "SPLOF!", c = cF, size = 1.4 })
				S.show("props", L + UP * 2, { mode = "ball", c = cF, c2 = c, n = 12, size = 0.8 })
				S.show("smoke", L + UP * 1, { c = cF, n = 10 })
				if u.alive then
					S.hit(u, L, 5.5 * sz, 7 * k, { knock = 16, slow = 3, fx = item.fx, bag = bag })
				end
				for i = 1, #balls do
					if balls[i] and balls[i].Parent then
						S.fade(balls[i], 0.4)
					end
				end
			end },
			{ 3.0, function()
				st.done = true
			end },
		})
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
