-- CHIAVE DI CARICA (stella N, buff): tre giri di chiave e parti a razzo come sempre. In piu' la chiave
-- d'ottone ti salta via dalla schiena e si infila in un TRENINO DI LATTA che spunta su un binario tondo
-- tutto attorno al nemico (il binario e' l'avviso): "CRIC... CRIC... CRIC!". Il trenino parte, "CIUF
-- CIUF!", e fa il giro sempre piu' veloce sprizzando scintille, finche' alla curva "DERAGLIA!": esce dal
-- binario e piomba dritto sul nemico. Poi resta li' su un fianco con le ruote che girano a vuoto: "...tic."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 185, 60)
	local TIN = Color3.fromRGB(210, 60, 50)
	local DARK = Color3.fromRGB(45, 45, 50)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function wind(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cT = item.colors[2] or TIN
		local c = G.fxColor(item.fx, cG)
		local L = 3.4
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local R = 5.5
		-- la chiave: gambo e due "ali" a farfalla
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.3, 0.3), color = cG, mat = "Metal", life = L })
		local wingA = S.part({ shape = "Ball", size = Vector3.new(0.3, 1, 0.7), color = cG, mat = "Metal", life = L })
		local wingB = S.part({ shape = "Ball", size = Vector3.new(0.3, 1, 0.7), color = cG, mat = "Metal", life = L })
		-- il binario: traversine in tondo
		local ties = {}
		for i = 1, 8 do
			local a = i * math.pi * 2 / 8
			local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.1
			ties[i] = S.part({ size = Vector3.new(0.4, 0.15, 1.8), color = cG, neon = true, transp = 0.2, life = L, cf = CFrame.lookAt(p, P + UP * 0.1) })
		end
		local body = S.part({ size = Vector3.new(1.4, 1.2, 2.4), color = cT, mat = "Metal", life = L })
		local cab = S.part({ size = Vector3.new(1.4, 0.9, 0.9), color = cT, mat = "Metal", life = L })
		local chim = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.5, 0.5), color = DARK, life = L })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(1.5, 0.9, 0.9), color = DARK, life = L })
		local st = { onBack = true, keyCf = nil, ang = 0, keyRot = 0, train = nil, tip = 0, wheel = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			st.wheel = st.wheel + dt * 12
			local tcf = st.train or (CFrame.lookAt(P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R + UP * 0.9, P + Vector3.new(math.cos(st.ang + 0.1), 0, math.sin(st.ang + 0.1)) * R + UP * 0.9))
			tcf = tcf * CFrame.Angles(0, 0, st.tip)
			body.CFrame = tcf
			cab.CFrame = tcf * CFrame.new(0, 1, 0.7)
			chim.CFrame = tcf * CFrame.new(0, 0.9, -0.8) * VERT
			wheel.CFrame = tcf * CFrame.new(0, -0.55, 0) * CFrame.Angles(st.wheel, 0, 0)
			local kc
			if st.onBack and u.alive and u.root then
				kc = u.root.CFrame * CFrame.new(0, 0.5, 1.3) * CFrame.Angles(0, math.pi / 2, 0)
			elseif st.keyCf then
				kc = st.keyCf
			else
				kc = tcf * CFrame.new(0.9, 0.2, 0)
			end
			kc = kc * CFrame.Angles(st.keyRot, 0, 0)
			shaft.CFrame = kc
			wingA.CFrame = kc * CFrame.new(0.9, 0, 0.45)
			wingB.CFrame = kc * CFrame.new(0.9, 0, -0.45)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.keyRot = a * math.pi * 2
		end)
		S.warn(P, R + 1, 1.3, c)
		S.seq({
			{ 0.35, function()
				st.onBack = false
				local A = shaft.Position
				S.anim(0.4, function(a)
					local B = (CFrame.lookAt(P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R + UP * 0.9, P) * CFrame.new(0.9, 0.2, 0)).Position
					st.keyCf = CFrame.new(A:Lerp(B, a) + UP * math.sin(a * math.pi) * 5)
				end, function()
					st.keyCf = nil
				end)
			end },
		})
		for i = 1, 3 do
			S.seq({ { 0.55 + i * 0.22, function()
				local from = st.keyRot
				S.anim(0.15, function(a)
					st.keyRot = from + a * math.pi / 2
				end)
				S.show("label", body.Position + UP * 3, { tx = (i < 3) and "CRIC..." or "CRIC!", c = cG, size = 0.8 })
			end } })
		end
		S.seq({
			{ 1.3, function()
				S.say(body, "CIUF CIUF!", cT, 0.6)
				local spd = 2
				S.loop(function(dt, t)
					if st.train or not body.Parent then
						return false
					end
					spd = math.min(14, spd + dt * 22)
					st.ang = st.ang + spd * dt
					st.keyRot = st.keyRot - dt * 4
					return true
				end, 0.8)
				S.show("sparkle", P + UP, { c = cG, n = 8 })
			end },
			{ 1.75, function()
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 2.0, function()
				if not body.Parent then
					return
				end
				S.show("label", body.Position + UP * 4, { tx = "DERAGLIA!", c = cT, size = 1.2 })
				local from = body.CFrame.Position
				local d = G.flatDir(from, P)
				S.anim(0.3, function(a)
					local p = from:Lerp(P + UP * 0.9, a) + UP * math.sin(a * math.pi) * 1.5
					st.train = CFrame.lookAt(p, p + d)
				end, function()
					st.tip = math.pi / 2
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBADABENG!", c = cG, size = 1.3 })
					S.show("props", P + UP, { mode = "cyl", c = cG, c2 = cT, n = 8, size = 0.35 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.5, 9 * k, { knock = 18, up = 6, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.7, function()
				S.say(body, "...tic.", cT, 0.5)
				for i = 1, #ties do
					S.fade(ties[i], 0.4)
				end
			end },
			{ 3.0, function()
				for _, p in ipairs({ body, cab, chim, wheel, shaft, wingA, wingB }) do
					S.fade(p, 0.35)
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
			wind(ps, item)
		end,
	}
end
