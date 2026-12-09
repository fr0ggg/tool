-- PIUMINO (stella J, aura): la nuvola di polvere che acceca resta. In piu' sopra il nemico arriva un piumino
-- gigante che lo spolvera avanti e indietro: "SPOLVERO!". Tutta la polvere tolta cade a terra accanto a lui
-- e si appallottola in un BATUFFOLO grigio con due occhietti, che cresce ("BATUFFOLO!"). A terra si accende
-- la sua corsia, poi rotola addosso al nemico e scoppia in una nuvolona scura: "PUF!", non si vede piu' niente.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(140, 135, 130)
	local DARK = Color3.fromRGB(50, 45, 55)
	local PINK = Color3.fromRGB(255, 150, 200)
	local WOOD = Color3.fromRGB(170, 120, 70)

	local function dust(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c = G.fxColor(item.fx, DARK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il piumino: manico e ciuffo di piume a ventaglio
		local stick = S.part({ size = Vector3.new(0.4, 5, 0.4), color = item.colors[2] or WOOD, mat = "Wood", life = 1.8 })
		local fl = {}
		for i = 1, 6 do
			fl[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 2.8, 1), color = item.colors[1] or PINK, mat = "Fabric", life = 1.8 })
		end
		local st = { sw = 0 }
		S.loop(function(dt, t)
			if not stick.Parent then
				return false
			end
			local cf = CFrame.new(P + UP * 6.5 + side * math.sin(t * 9) * 2.2) * CFrame.fromAxisAngle(d, math.sin(t * 9) * 0.6)
			stick.CFrame = cf * CFrame.new(0, 3.5, 0)
			for i = 1, 6 do
				fl[i].CFrame = cf * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, -0.3, 0.7) * CFrame.Angles(0.5, 0, 0)
			end
			return t < 1.8
		end, 1.8)
		S.say(stick, "SPOLVERO!", item.colors[1] or PINK, 0.9)
		S.warn(P, 3.8, 0.8, DUST)
		-- il batuffolo nasce accanto e poi rotola attraverso il nemico
		local A = P - side * 6
		local B = P + side * 6
		local ball = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = DUST, mat = "Fabric", life = 3.4 })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.new(1, 1, 1), life = 3.4 })
		end
		local bs = { pos = A, s = 0.5 }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local cf = S.face(bs.pos + UP * bs.s / 2, side)
			ball.Size = Vector3.new(bs.s, bs.s, bs.s)
			ball.CFrame = cf
			for i = 1, 2 do
				eyes[i].CFrame = cf * CFrame.new((i - 1.5) * bs.s * 0.35, bs.s * 0.15, -bs.s * 0.45)
			end
			return t < 3.4
		end, 3.4)
		S.seq({
			{ 0.8, function()
				if u.alive then
					S.hit(u, P, 3.8, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				end
				S.show("smoke", P + UP * 4, { c = DUST, n = 8 })
			end },
			{ 0.9, function()
				S.anim(0.6, function(a)
					bs.s = 0.5 + S.ease.back(a) * 3.5 * sz
				end)
				S.say(A + UP * 5, "BATUFFOLO!", DUST, 0.7)
			end },
			{ 1.6, function()
				local lane = S.part({ size = Vector3.new(3.5 * sz, 0.1, 12), cf = S.face(P + UP * 0.08, side), color = DUST, neon = true, transp = 0.55, life = 0.9, shadow = false })
				S.fade(lane, 0.85)
				S.warn(P, 5 * sz, 1.1, c)
			end },
			{ 2.3, function()
				local seen, last = {}, A
				S.anim(0.35, function(a)
					bs.pos = A:Lerp(B, a)
					if u.alive then
						S.sweep(u, last + UP, bs.pos + UP, 2 * sz, 7 * k, { knock = 25, fx = item.fx, bag = bag }, seen)
					end
					last = bs.pos
				end)
			end },
			{ 2.7, function()
				S.show("label", B + UP * 5, { tx = "PUF!", c = DUST, size = 1.4 })
				S.show("smoke", P + UP * 2, { c = c, n = 14 })
				S.show("flash", P, { c = DARK, r = 9 })
				if u.alive then
					S.hit(u, P, 5 * sz, 3 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
				end
				S.remove(ball)
				for i = 1, 2 do
					S.remove(eyes[i])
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
			dust(ps, item)
		end,
	}
end
