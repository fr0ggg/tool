-- PIATTO (stella S, shoot): i piatti lanciati come dischi restano. Al primo tiro e poi ogni quinto parte il
-- NUMERO DEI PIATTI ROTANTI: attorno al nemico spuntano tre aste sottili e su ognuna atterra un piatto che
-- gira, "OPLA'!". "GIRA... GIRA...": girano sempre piu' storti e traballano (il cerchio e' l'avviso), finche'
-- uno alla volta scivolano via dall'asta e attraversano il centro rasoterra, "VIUUU!", per poi tornare
-- dritti sulla loro asta. Nessun piatto rotto: "TA-DAN!", inchino e applausi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local BLUE = Color3.fromRGB(90, 150, 230)
	local POLE = Color3.fromRGB(200, 60, 70)
	local R = 5.5

	local function numero(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.piattiT = G.now() + 3.8
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local L = 3.7
		local base, poles, plates, rims = {}, {}, {}, {}
		-- per ogni piatto: pos = dove si trova adesso (nil = sulla sua asta), wob = quanto traballa
		local st = { rise = 0, wob = 0, spin = 14, pos = {} }
		for i = 1, 3 do
			local a = (i - 1) * math.pi * 2 / 3
			local v = CFrame.fromAxisAngle(UP, a):VectorToWorldSpace(-d)
			base[i] = P + v * R
			poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.25, 0.25), color = POLE, life = L })
			plates[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.22, 2.8, 2.8), color = cW, life = L })
			rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.26, 1.4, 1.4), color = cB, life = L })
			st.pos[i] = G.pos(u) + UP * 3
		end
		S.loop(function(dt, t)
			if not plates[1].Parent then
				return false
			end
			for i = 1, 3 do
				local low = UP * (-5 * (1 - st.rise))
				poles[i].CFrame = CFrame.new(base[i] + UP * 2.5 + low) * CFrame.Angles(0, 0, math.pi / 2)
				local tip = base[i] + UP * 5.15 + low
				local p = st.pos[i] or tip
				local wb = st.pos[i] and 0 or st.wob
				local ph = t * 9 + i * 2
				local cf = CFrame.new(p) * CFrame.Angles(wb * math.sin(ph), 0, wb * math.cos(ph)) * CFrame.Angles(0, t * st.spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
				plates[i].CFrame = cf
				rims[i].CFrame = cf
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.out(a)
		end)
		-- i piatti volano da te in cima alle aste
		for i = 1, 3 do
			G.after(0.15 + i * 0.12, function()
				local from = st.pos[i]
				local to = base[i] + UP * 5.15
				S.anim(0.35, function(a)
					st.pos[i] = from:Lerp(to, a) + UP * (4 * 4 * a * (1 - a))
				end, function()
					st.pos[i] = nil
					S.say(to + UP, "OPLA'!", cB, 0.4)
				end)
			end, "piatto su")
		end
		local function scivola(i)
			if not (u.alive and plates[i].Parent) then
				return
			end
			local tip = base[i] + UP * 5.15
			local mid = P + UP * 1.6
			local seen = {}
			local last = tip
			S.show("label", mid + UP * 4, { tx = "VIUUU!", c = cB, size = 0.9 })
			S.anim(0.6, function(a)
				local p
				if a < 0.5 then
					p = tip:Lerp(mid, a * 2)
					S.sweep(u, last, p, 2.2, 4 * k, { knock = 14, fx = item.fx, bag = bag }, seen)
				else
					p = mid:Lerp(tip, (a - 0.5) * 2) + UP * (2 * math.sin((a - 0.5) * 2 * math.pi))
				end
				st.pos[i] = p
				last = p
			end, function()
				st.pos[i] = nil
			end)
		end
		S.seq({
			{ 0.8, function()
				S.say(P + UP * 9, "GIRA... GIRA...", cW, 0.8)
				S.anim(1.0, function(a)
					st.wob = 0.45 * a
				end)
			end },
			{ 1.1, function()
				S.warn(P, 3.4, 1.4, c)
			end },
			{ 1.5, function()
				S.say(P + UP * 9, "TRABALLANO!", cB, 0.5)
			end },
			{ 1.75, function()
				scivola(1)
			end },
			{ 2.1, function()
				scivola(2)
			end },
			{ 2.45, function()
				scivola(3)
			end },
			{ 3.1, function()
				st.wob = 0
				S.show("confetti", P + UP * 6, { c = cW, c2 = cB, n = 14 })
				S.say(P + UP * 9, "TA-DAN!", cB, 0.6)
			end },
			{ 3.25, function()
				for i = 1, 3 do
					S.fade(poles[i], 0.35)
					S.fade(plates[i], 0.35)
					S.fade(rims[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.piattiT or 0) then
				return
			end
			numero(ps, item, w)
		end,
	}
end
