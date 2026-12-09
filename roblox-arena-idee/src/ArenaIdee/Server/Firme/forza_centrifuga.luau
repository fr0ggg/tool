-- FORZA CENTRIFUGA (stella O, force): il vortice che fa girare impazziti resta. In piu' parte l'esperimento
-- del secchio: accanto a te un secchio pieno d'acqua appeso a una corda fa il giro della morte, sempre piu'
-- veloce, e l'acqua non cade: "NON CADE NEMMENO UNA GOCCIA!". Poi "SNAP!": la corda si stacca e il secchio
-- vola a girare in tondo attorno al nemico, sempre piu' veloce, "GIRO GIRO TONDO!", trascinandolo a girare
-- (il cerchio e' l'avviso). Di colpo "STOP!": il secchio si ferma ma l'acqua no, e schizza fuori in un grande
-- anello a spirale che spazza tutto attorno: "SPLASH CIRCOLARE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(170, 175, 185)
	local WATER = Color3.fromRGB(70, 160, 255)
	local ROPE = Color3.fromRGB(200, 170, 120)
	local R = 3.6
	local OR = 4.5 -- raggio dell'orbita attorno al nemico
	local NDROP = 8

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
		local st = { ang = math.pi, spd = 4, mode = "spin", pos = nil, oa = 0, ospd = 0 }
		local P
		local function put(pos, toward, ax)
			local cf = CFrame.fromMatrix(pos, toward, ax or side)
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
			elseif st.mode == "orbit" then
				-- in orbita attorno al nemico, sempre piu' veloce, con la bocca verso il centro
				st.ospd = math.min(18, st.ospd + dt * 16)
				st.oa = st.oa + st.ospd * dt
				local out = Vector3.new(math.cos(st.oa), 0, math.sin(st.oa))
				st.pos = P + out * OR + UP * 2.5
				put(st.pos, -out, UP)
			end
			return true
		end, L)
		S.say(u.model, "GIRA GIRA...", cY, 0.6)
		S.seq({
			{ 0.3, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, OR, 1.5, c)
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
				local to = P + side * OR + UP * 2.5
				S.anim(0.35, function(a)
					local p = from:Lerp(to, a) + UP * (2 * 4 * a * (1 - a))
					local tw = P + UP * 2.5 - p
				tw = Vector3.new(tw.X, 0, tw.Z)
				put(p, tw.Magnitude > 0.05 and tw.Unit or -side, UP)
					st.pos = p
				end, function()
					st.oa = math.atan2(side.Z, side.X)
					st.ospd = 6
					st.mode = "orbit"
					S.say(P + UP * 7, "GIRO GIRO TONDO!", cY, 0.6)
				end)
			end },
			{ 1.85, function()
				if not (u.alive and P) then
					return
				end
				-- il nemico viene trascinato a girare con il secchio
				local _, list = S.hit(u, P, OR, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6)
				end
				S.warn(P, 5.5, 0.6, c)
			end },
			{ 2.45, function()
				if not (u.alive and P and body.Parent) then
					return
				end
				-- il secchio si ferma di colpo, l'acqua no: anello a spirale che spazza tutto attorno
				st.mode = "stop"
				water.Transparency = 1
				S.show("label", st.pos + UP * 2.5, { tx = "STOP!", c = cY, size = 0.8 })
				S.show("label", P + UP * 8, { tx = "SPLASH CIRCOLARE!", c = WATER, size = 1.3 })
				S.show("ring", P + UP * 1, { c = WATER, r = 7, n = 2 })
				for i = 1, NDROP do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = WATER, neon = true, transp = 0.2, life = 0.6 })
					local a0 = st.oa + i * 2 * math.pi / NDROP
					S.anim(0.45, function(a)
						if drop.Parent then
							local ang = a0 + a * 2.5
							local rr = 1 + 7 * a
							drop.CFrame = CFrame.new(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rr + UP * (2.5 - a))
						end
					end)
				end
				S.hit(u, P, 5.5, 8 * k, { knock = 16, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.65, function()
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
