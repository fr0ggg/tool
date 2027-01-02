-- PINZA A BECCHI LUNGHI (stella Q, melee): i pizzichi lunghissimi restano. Al primo colpo e poi ogni
-- quarto accanto a te arriva una pinza gigante col fil di ferro e in un attimo lo piega, "TWIST! TWIST!",
-- in un CAGNOLINO DI FIL DI FERRO: zampe, coda, orecchie. "BAU!": il cagnolino corre a balzi verso il
-- nemico (il cerchio avvisa) e lo pizzica, "PIZZICO!", poi scuote la testa e pizzica piu' forte. Finito il
-- lavoro si srotola di nuovo in un filo dritto: "SBOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIRE = Color3.fromRGB(170, 175, 185)
	local RED = Color3.fromRGB(215, 45, 40)
	-- pezzi del cane: misura, posizione nel suo sistema (z negativo = davanti), inclinazione
	local BITS = {
		{ Vector3.new(0.25, 0.25, 3), Vector3.new(0, 2, 0), 0 },
		{ Vector3.new(0.25, 1.3, 0.25), Vector3.new(0, 2.6, -1.5), 0.3 },
		{ Vector3.new(0.3, 0.3, 1.2), Vector3.new(0, 3.2, -1.9), 0 },
		{ Vector3.new(0.2, 0.8, 0.2), Vector3.new(0, 3.6, -1.6), -0.4 },
		{ Vector3.new(0.22, 2, 0.22), Vector3.new(0.5, 1, -1.3), 0 },
		{ Vector3.new(0.22, 2, 0.22), Vector3.new(-0.5, 1, -1.3), 0 },
		{ Vector3.new(0.22, 2, 0.22), Vector3.new(0.5, 1, 1.3), 0 },
		{ Vector3.new(0.22, 2, 0.22), Vector3.new(-0.5, 1, 1.3), 0 },
		{ Vector3.new(0.22, 1.3, 0.22), Vector3.new(0, 2.6, 1.7), -0.6 },
	}

	local function dog(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.caneT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WIRE
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local life = 2.9
		local A = S.ground(G.pos(u) + d * 3)
		local B = P - d * 2
		local parts = {}
		for i = 1, #BITS do
			parts[i] = S.part({ size = BITS[i][1], color = cW, mat = "Metal", transp = 1, life = life })
		end
		local jawA = S.part({ shape = "Wedge", size = Vector3.new(0.35, 0.5, 3), color = cW, mat = "Metal", life = 1 })
		local jawB = S.part({ shape = "Wedge", size = Vector3.new(0.35, 0.5, 3), color = cW, mat = "Metal", life = 1 })
		local hA = S.part({ size = Vector3.new(0.5, 0.5, 3), color = cR, life = 1 })
		local hB = S.part({ size = Vector3.new(0.5, 0.5, 3), color = cR, life = 1 })
		-- pos = dove sta il cane, hop = salto, walk = fase delle zampe, wag = coda, shake = testa
		local st = { pos = A, hop = 0, walk = 0, wag = 0, shake = 0, tip = A + UP * 4, open = 0.2, shown = 0 }
		S.loop(function(dt, t)
			if not parts[1].Parent then
				return false
			end
			local F = S.face(st.pos + UP * st.hop, d) * CFrame.Angles(0, st.shake * math.sin(t * 40), 0)
			for i = 1, #BITS do
				local b = BITS[i]
				local rot = b[3]
				if i >= 5 and i <= 8 then
					rot = math.sin(st.walk + i * 1.6) * 0.5
				elseif i == 9 then
					rot = -0.6 + math.sin(t * 18) * st.wag
				end
				parts[i].CFrame = F * CFrame.new(b[2]) * CFrame.Angles(rot, 0, 0)
			end
			if jawA.Parent then
				local cf = CFrame.lookAt(st.tip + UP * 3.2, st.tip) * CFrame.Angles(0, 0, t * 6)
				jawA.CFrame = cf * CFrame.Angles(0, st.open, 0) * CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.pi, 0)
				jawB.CFrame = cf * CFrame.Angles(0, -st.open, 0) * CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.pi, 0)
				hA.CFrame = cf * CFrame.Angles(0, -st.open * 1.4, 0) * CFrame.new(0, 0, 1.5)
				hB.CFrame = cf * CFrame.Angles(0, st.open * 1.4, 0) * CFrame.new(0, 0, 1.5)
			end
			return true
		end, life)
		-- la pinza piega il filo pezzo per pezzo
		S.say(u.model, "UN PO' DI FIL DI FERRO...", cR, 0.6)
		S.anim(0.6, function(a)
			local n = math.min(#BITS, math.floor(a * #BITS) + 1)
			while st.shown < n do
				st.shown = st.shown + 1
				parts[st.shown].Transparency = 0
				st.tip = S.face(A, d) * BITS[st.shown][2]
				if st.shown % 3 == 0 then
					S.show("label", st.tip + UP * 2, { tx = "TWIST!", c = cW, size = 0.6 })
				end
			end
			st.open = 0.1 + 0.2 * math.abs(math.sin(a * 25))
		end, function()
			S.fade(jawA, 0.2)
			S.fade(jawB, 0.2)
			S.fade(hA, 0.2)
			S.fade(hB, 0.2)
		end)
		S.seq({
			{ 0.65, function()
				if not (u.alive and parts[1].Parent) then
					return
				end
				S.say(parts[3], "BAU!", cW, 0.6)
				S.warn(P, 3.5, 0.9, c)
				st.wag = 0.7
				-- due balzi fino a lui
				S.anim(0.85, function(a)
					st.pos = A:Lerp(B, a)
					st.hop = math.abs(math.sin(a * math.pi * 2)) * 2.2
					st.walk = a * 30
				end)
			end },
			{ 1.55, function()
				if not (u.alive and parts[1].Parent) then
					return
				end
				st.hop = 0
				S.show("label", P + UP * 6, { tx = "PIZZICO!", c = cR, size = 1.1 })
				S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
				S.say(parts[3], "GRRR...", cW, 0.5)
				st.shake = 0.25
				S.warn(P, 4, 0.6, c)
			end },
			{ 2.15, function()
				if not (u.alive and parts[1].Parent) then
					return
				end
				st.shake = 0
				S.show("label", P + UP * 7, { tx = "PIZZICONE!", c = cR, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = cW, c2 = cR, n = 8 })
				S.hit(u, P, 4, 7 * k, { knock = 18, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.say(st.pos + UP * 4, "SBOING!", cW, 0.5)
				S.anim(0.35, function(a)
					st.hop = 3 * a
					st.walk = a * 8
				end)
				for i = 1, #parts do
					S.fade(parts[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.caneT or 0) then
				return
			end
			dog(ps, item, w)
		end,
	}
end
