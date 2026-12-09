-- FORZA CENTRIFUGA (stella O, force): il vortice che fa girare impazziti resta. In piu' parte l'esperimento
-- del secchio: accanto a te un secchio pieno d'acqua appeso a una corda fa il giro della morte, sempre piu'
-- veloce, e l'acqua non cade: "NON CADE NEMMENO UNA GOCCIA!". Poi "SNAP!": la corda si stacca in cima e il
-- secchio vola via dritto sul nemico (il cerchio e' l'avviso), gli si infila in testa al contrario: "CLONK!
-- SPLASH!". Lui resta un attimo col secchio in testa, tutto bagnato e confuso, a girare a vuoto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(170, 175, 185)
	local WATER = Color3.fromRGB(70, 160, 255)
	local ROPE = Color3.fromRGB(200, 170, 120)
	local R = 3.6

	local function bucket(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.secchioT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or TIN
		local cY = item.colors[2] or Color3.fromRGB(255, 210, 60)
		local c = G.fxColor(item.fx, WATER)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local rope = S.part({ size = Vector3.new(0.12, 0.12, R - 1), color = ROPE, life = 1.5 })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2, 2, 2), color = cT, mat = "Metal", life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.4, 2.4), color = cY, mat = "Metal", life = L })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.9, 1.9), color = WATER, neon = true, life = L })
		local st = { ang = math.pi, spd = 4, mode = "spin", pos = nil, axis = UP, head = nil }
		local function put(pos, toward)
			local cf = CFrame.fromMatrix(pos, toward, side)
			body.CFrame = cf
			rim.CFrame = cf * CFrame.new(1, 0, 0)
			water.CFrame = cf * CFrame.new(0.95, 0, 0)
		end
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			if st.mode == "spin" then
				if not (u.alive and u.root) then
					return false
				end
				st.spd = math.min(15, st.spd + dt * 9)
				st.ang = st.ang + st.spd * dt
				local C = G.pos(u) + side * 2.6 + UP * 4.5
				local out = d * math.sin(st.ang) + UP * math.cos(st.ang)
				st.pos = C + out * R
				put(st.pos, -out)
				local hand = C + out * (R - 1)
				rope.CFrame = CFrame.lookAt((C + hand) / 2, hand)
			elseif st.mode == "head" then
				if st.head and st.head.alive then
					st.pos = G.pos(st.head) + UP * (2.4 + math.abs(math.sin(t * 12)) * 0.2)
				end
				put(st.pos, (d * math.sin(t * 9) * 0.15 - UP).Unit)
			end
			return true
		end, L)
		S.say(u.model, "GIRA GIRA...", cY, 0.6)
		local P
		S.seq({
			{ 0.3, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 3.5, 1.35, c)
			end },
			{ 0.6, function()
				if body.Parent then
					S.say(body, "NON CADE NEMMENO UNA GOCCIA!", WATER, 0.7)
				end
			end },
			{ 1.3, function()
				if not (u.alive and P and body.Parent) then
					return
				end
				st.mode = "fly"
				S.fade(rope, 0.1)
				S.show("label", st.pos + UP * 2, { tx = "SNAP!", c = ROPE, size = 0.8 })
				local from = st.pos
				local to = P + UP * 5.9
				S.anim(0.45, function(a)
					local p = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
					local up = (UP * (1 - a) - UP * a * 1.0 + d * 0.3)
					put(p, up.Magnitude > 0.05 and up.Unit or -UP)
					st.pos = p
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = "CLONK! SPLASH!", c = WATER, size = 1.2 })
					S.show("props", P + UP * 3, { mode = "ball", c = WATER, c2 = Color3.new(1, 1, 1), n = 12, size = 0.4 })
					S.fx("geyser", { c = WATER, pos = P, r = 3 })
					local _, list = S.hit(u, P, 3.5, 10 * k, { knock = 5, stun = 0.5, slow = 1.5, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.4)
						st.head = st.head or list[i].u
					end
					water.Transparency = 1
					st.mode = "head"
					if not st.head then
						st.pos = P + UP * 1
					end
				end)
			end },
			{ 2.2, function()
				if st.head and st.head.alive then
					S.say(st.head.model, "CHI HA SPENTO LA LUCE?", cT, 0.6)
				end
			end },
			{ 2.6, function()
				S.fade(body, 0.3)
				S.fade(rim, 0.3)
				S.fade(water, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.secchioT or 0) then
				return
			end
			bucket(ps, item, w)
		end,
	}
end
