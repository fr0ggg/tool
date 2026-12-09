-- MACCHINA A VAPORE (stella S, force): apri la valvola e lo sbuffo di vapore spazza via tutto, come sempre.
-- Al primo uso e poi ogni tre accanto a te si monta la macchina: caldaia d'ottone, pistone che va su e giu',
-- volano che gira e in cima il REGOLATORE a due palle. "CIUF... CIUF... CIUF!": piu' il pistone corre, piu'
-- le palle girano e si allargano, tra nuvolette bianche e soffici. Il fischietto strilla "TROPPI GIRI!" (il
-- cerchio sul nemico e' l'avviso) e le due palle d'ottone si sganciano e volano a fargli "BONK! BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(210, 160, 60)
	local IRON = Color3.fromRGB(70, 70, 78)
	local COPPER = Color3.fromRGB(190, 105, 60)
	local PUFF = Color3.fromRGB(250, 250, 255)
	local AL = 2.2

	local function engine(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.vaporeT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		local cB = item.colors[2] or BRASS
		local cI = item.colors[1] or IRON
		local c = G.fxColor(fx, cB)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = S.ground(G.pos(u) + side * 4.5)
		local L = 3
		local boiler = S.part({ shape = "Cylinder", size = Vector3.new(4, 2.6, 2.6), color = cI, mat = "Metal", cf = CFrame.new(M + UP * 2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = COPPER, mat = "Metal", cf = CFrame.new(M + UP * 4), life = L })
		local spindle = S.part({ size = Vector3.new(0.3, 2.4, 0.3), color = cB, mat = "Metal", cf = CFrame.new(M + UP * 6), life = L })
		local whistle = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = cB, mat = "Metal", cf = CFrame.new(M + side * 0.9 + UP * 4.9) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3, 3), color = cB, mat = "Metal", life = L })
		local piston = S.part({ size = Vector3.new(0.6, 2.2, 0.6), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
		local arms, balls = {}, {}
		for i = 1, 2 do
			arms[i] = S.part({ size = Vector3.new(0.18, 0.18, AL), color = cB, mat = "Metal", life = L })
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cB, mat = "Metal", life = L })
		end
		local st = { rpm = 0, phi = 0, spread = 0.25, free = {} }
		local T = M + UP * 7.1
		S.loop(function(dt, t)
			if not (boiler.Parent and u.alive) then
				return false
			end
			st.phi = st.phi + st.rpm * dt
			wheel.CFrame = CFrame.new(M - side * 1.7 + UP * 1.8) * CFrame.lookAt(Vector3.new(), side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.phi, 0, 0)
			piston.CFrame = CFrame.new(M + d * 1.6 + UP * (2 + math.sin(st.phi) * 0.7))
			for i = 1, 2 do
				local a = st.phi + (i - 1) * math.pi
				local hor = Vector3.new(math.cos(a), 0, math.sin(a))
				local B = T + hor * (AL * math.sin(st.spread)) - UP * (AL * math.cos(st.spread))
				arms[i].CFrame = CFrame.lookAt((T + B) / 2, B)
				if not st.free[i] then
					balls[i].CFrame = CFrame.new(B)
				end
			end
			return true
		end, L)
		S.fx("spawn", { c = cB, pos = M + UP * 2, r = 3 })
		S.anim(1.3, function(a)
			st.rpm = 16 * a
			st.spread = 0.25 + 1.1 * a
		end)
		local chuffs = { "CIUF...", "CIUF...", "CIUF!" }
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.35, function()
				S.show("label", M + UP * 9, { tx = chuffs[i], c = PUFF, size = 0.8 + i * 0.15 })
				S.show("smoke", M + UP * 5, { c = PUFF, n = 2 + i })
			end, "macchina_a_vapore ciuf")
		end
		local P
		S.seq({
			{ 0.55, function()
				local t2 = S.enemy(u, 45)
				P = S.ground(t2 and G.pos(t2) or G.pos(e))
				S.warn(P, 3.5, 1.1, c)
			end },
			{ 1.1, function()
				S.say(whistle, "TROPPI GIRI!", cB, 0.8)
				S.show("smoke", whistle.Position + UP, { c = PUFF, n = 4 })
				S.shake(M, 0.3)
			end },
			{ 1.4, function()
				if P then
					S.warn(P, 3.5, 0.9, c)
				end
			end },
		})
		for i = 1, 2 do
			G.after(1.5 + (i - 1) * 0.3, function()
				if not (u.alive and P and balls[i].Parent) then
					return
				end
				st.free[i] = true
				local b = balls[i]
				S.fly(b, b.Position, P + UP * 1.5, 0.3, 3, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (5 + i), { tx = "BONK!", c = cB, size = 1.1 + i * 0.2 })
					S.fx("pop", { c = cB, pos = P + UP * 1.5, r = 3 })
					if i == 1 then
						S.hit(u, P, 3.5, 7 * k, { knock = 14, stun = 0.6, fx = fx, bag = bag })
					else
						S.hit(u, P, 3.5, 7 * k, { knock = 30, up = 10, fx = fx, bag = bag })
					end
					S.fly(b, b.Position, S.ground(P + d * 3 + side * (i * 2 - 3) * 2) + UP * 0.5, 0.4, 2, function()
						S.fade(b, 0.3)
					end)
				end)
			end, "macchina_a_vapore palla")
		end
		S.seq({
			{ 2.2, function()
				S.anim(0.5, function(a)
					st.rpm = 16 * (1 - a)
					st.spread = 1.35 - 1.1 * a
				end)
				S.say(dome, "PSSS...", PUFF, 0.6)
			end },
			{ 2.65, function()
				local list = { boiler, dome, spindle, whistle, wheel, piston, arms[1], arms[2] }
				for i = 1, #list do
					S.fade(list[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.vaporeT or 0) then
				return
			end
			engine(ps, item, w)
		end,
	}
end
