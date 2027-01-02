-- FACCHINO (stella K, throw): le valigie pesantissime lanciate in faccia restano. Al primo lancio e poi
-- ogni quarto suoni il campanello della reception, "DIN!", e arriva il carrello dorato dell'albergo che
-- cigola verso il nemico ("IIH... IIH..."), tutto piegato sotto il peso di... una valigetta minuscola!
-- Il carrello la catapulta in alto sopra il nemico (cerchio d'avviso) e lei ricade come un macigno:
-- "TONFO!". Poi si apre: dentro c'e' un manubrio da palestra. "ECCO PERCHE' PESAVA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(225, 180, 70)
	local CARPET = Color3.fromRGB(165, 30, 45)
	local LEATHER = Color3.fromRGB(130, 80, 45)
	local IRON = Color3.fromRGB(60, 60, 70)

	local function cart(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cL = item.colors[1] or LEATHER
		local cB = item.colors[2] or BRASS
		local c = G.fxColor(item.fx, cB)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - d * 4
		local L = 3.4
		local deck = S.part({ size = Vector3.new(3, 0.3, 4.4), color = CARPET, life = L })
		local poleL = S.part({ size = Vector3.new(0.25, 4, 0.25), color = cB, mat = "Metal", life = L })
		local poleR = S.part({ size = Vector3.new(0.25, 4, 0.25), color = cB, mat = "Metal", life = L })
		local bar = S.part({ size = Vector3.new(3.2, 0.25, 0.25), color = cB, mat = "Metal", life = L })
		local wheels = {}
		for i = 1, 4 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.8, 0.8), color = IRON, life = L })
		end
		local case = S.part({ size = Vector3.new(1.1, 0.55, 0.45), color = cL, life = L })
		local lid = S.part({ size = Vector3.new(1.1, 0.25, 0.45), color = cL, life = L })
		local bell = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.9, 1.2), color = cB, mat = "Metal", life = 1, cf = CFrame.new(A + side * 2.5 + UP * 2.5) })
		local st = { pos = A + d * 2, sag = 0.3, roll = 0, tip = 0, open = 0 }
		S.loop(function()
			if not deck.Parent then
				return false
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(st.tip, 0, 0)
			local y = 0.9 - st.sag
			deck.CFrame = cf * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.sin(st.roll * 3) * 0.03)
			poleL.CFrame = cf * CFrame.new(-1.4, y + 2, 2)
			poleR.CFrame = cf * CFrame.new(1.4, y + 2, 2)
			bar.CFrame = cf * CFrame.new(0, y + 4, 2)
			for i = 1, 4 do
				local sx = (i <= 2) and -1.3 or 1.3
				local sz = (i % 2 == 0) and -1.7 or 1.7
				wheels[i].CFrame = S.face(st.pos, d) * CFrame.new(sx, 0.4, sz) * CFrame.Angles(st.roll, 0, 0)
			end
			local ccf = st.cpos and (CFrame.new(st.cpos) * CFrame.Angles(0, st.roll, 0)) or (cf * CFrame.new(0, y + 0.45, 0))
			case.CFrame = ccf
			lid.CFrame = ccf * CFrame.new(0, 0.28, 0.22) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, 0.12, -0.22)
			return true
		end, L)
		S.show("label", A + side * 2.5 + UP * 4.5, { tx = "DIN!", c = cB, size = 0.8 })
		S.say(deck, "IIH... IIH...", cB, 0.9)
		local from = st.pos
		S.anim(0.9, function(a)
			st.pos = from:Lerp(B, S.ease.out(a))
			st.sag = 0.35 + math.sin(a * 30) * 0.08
			st.roll = st.roll + 0.25
		end)
		S.seq({
			{ 0.5, function()
				S.warn(P, 4, 1.3, c)
				S.fade(bell, 0.3)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.say(u.model, "ECCO I SUOI BAGAGLI!", cB, 0.9)
				S.anim(0.15, function(a)
					st.tip = -0.35 * a
					st.sag = 0.35 * (1 - a)
				end)
				local c0 = st.pos + UP * 1.4
				S.anim(0.5, function(a)
					st.cpos = c0:Lerp(P + UP * 14, S.ease.out(a))
				end)
			end },
			{ 1.55, function()
				st.tip = 0
				S.anim(0.25, function(a)
					st.cpos = (P + UP * 14):Lerp(P + UP * 0.3, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TONFO!", c = cL, size = 1.5 })
					S.fx("quake", { pos = P, r = 5 })
					S.shake(P, 1)
					S.hit(u, P, 4.5, 10 * k, { knock = 12, up = 6, stun = 0.8, fx = item.fx, bag = w })
				end)
			end },
			{ 2.3, function()
				S.anim(0.2, function(a)
					st.open = -1.9 * a
				end)
				local bar2 = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.25, 0.25), color = IRON, mat = "Metal", life = 1.1 })
				local w1 = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = IRON, mat = "Metal", life = 1.1 })
				local w2 = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = IRON, mat = "Metal", life = 1.1 })
				S.anim(0.4, function(a)
					local p = P + UP * (0.6 + 2.5 * math.sin(a * math.pi) + a * 0.2) - d * 1.4 * a
					local cf = S.face(p, side)
					bar2.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					w1.CFrame = cf * CFrame.new(0, 0, -0.7)
					w2.CFrame = cf * CFrame.new(0, 0, 0.7)
				end)
				S.say(P + UP * 3, "ECCO PERCHE' PESAVA!", cB, 1)
			end },
			{ 2.9, function()
				for _, p in ipairs({ deck, poleL, poleR, bar, case, lid, wheels[1], wheels[2], wheels[3], wheels[4] }) do S.fade(p, 0.4) end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.facT or -10) < 3.5 then
				return
			end
			w.facT = G.now()
			cart(ps, item, w)
		end,
	}
end
