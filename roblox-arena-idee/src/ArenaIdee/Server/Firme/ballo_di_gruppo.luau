-- BALLO DI GRUPPO (stella P, aura): tutti a ballare e i nemici non capiscono piu' nulla, come sempre. In piu'
-- attorno al nemico spuntano sei ballerini a coppie, uno di fronte all'altro, che si prendono per mano e alzano
-- le braccia: "IL TUNNEL!". Lui e' proprio sotto gli archi, "AVANTI, AVANTI!", e una spintarella lo fa
-- camminare nel tunnel (il cerchio e' l'avviso). Poi "IL PONTE CADE!": tutte le braccia giu' insieme, "PRESO!",
-- e al "VIA!" i ballerini lo rilanciano in aria tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(240, 60, 170)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local SKIN = Color3.fromRGB(240, 200, 160)
	local GAP = 2.4 -- mezza larghezza del tunnel
	local STEP = 2.6 -- distanza tra le coppie

	local function dance(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or FUCHSIA
		local c2 = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		-- st.mid = centro del tunnel, st.apex = altezza degli archi (4.8 su, 1 giu')
		local st = { mid = P, apex = 2, grow = 0, bow = 0 }
		local dn = {}
		for i = 1, 6 do
			local col = (i % 2 == 0) and c2 or c1
			dn[i] = {
				body = S.part({ size = Vector3.new(1.3, 2, 0.8), color = col, life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = SKIN, life = L }),
				wave = S.part({ size = Vector3.new(0.35, 1.5, 0.35), color = col, life = L }),
				arm = S.part({ size = Vector3.new(0.35, 0.35, 1), color = col, life = L }),
				row = math.floor((i - 1) / 2) - 1, -- -1, 0, 1 lungo il tunnel
				sgn = (i % 2 == 0) and -1 or 1, -- lato sinistro o destro
			}
		end
		S.loop(function(dt, t)
			if not dn[1].body.Parent then
				return false
			end
			local g = math.max(0.05, st.grow)
			for i = 1, 6 do
				local x = dn[i]
				local base = st.mid + d * (x.row * STEP) + side * (x.sgn * GAP)
				local hop = math.abs(math.sin(t * 7 + i)) * 0.25
				local p = base + UP * (2 * g + hop)
				local cf = CFrame.lookAt(p, p - side * x.sgn) * CFrame.Angles(-st.bow, 0, 0)
				x.body.Size = Vector3.new(1.3, 2, 0.8) * g
				x.body.CFrame = cf
				x.head.CFrame = cf * CFrame.new(0, 1.6 * g, 0)
				-- il braccio esterno saluta a tempo
				local wv = 2.2 + math.sin(t * 9 + i) * 0.5
				x.wave.CFrame = cf * CFrame.new(0.85 * x.sgn, 0.8, 0) * CFrame.Angles(0, 0, wv * x.sgn) * CFrame.new(0, -0.7, 0)
				-- il braccio interno va a prendere la mano del compagno in cima all'arco
				local sh = (cf * CFrame.new(0, 0.8 * g, -0.4)).Position
				local top = st.mid + d * (x.row * STEP) + UP * st.apex
				local len = math.max(0.2, (top - sh).Magnitude)
				x.arm.Size = Vector3.new(0.35, 0.35, len)
				x.arm.CFrame = CFrame.lookAt((sh + top) / 2, top)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.fx("spawn", { c = c1, pos = P, r = 4 })
		S.seq({
			{ 0.35, function()
				S.say(P + UP * 7, "IL TUNNEL!", c2, 0.7)
				S.anim(0.25, function(a)
					st.apex = 2 + 2.8 * S.ease.out(a)
				end)
				S.warn(P, 4, 1.0, c)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				-- la spintarella arriva da dietro: lo fa avanzare nel tunnel
				S.show("label", P + UP * 6, { tx = "AVANTI, AVANTI!", c = c1, size = 1 })
				S.hit(u, P - d * 2.5, 4.5, 4 * k, { knock = 8, fx = item.fx, bag = bag })
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				-- il tunnel scivola per avere il nemico sotto l'arco centrale
				local e2 = S.enemy(u, 50)
				local Q = S.ground(e2 and G.pos(e2) or P)
				if (Q - P).Magnitude > 9 then
					Q = P + d * 3
				end
				local from = st.mid
				S.anim(0.25, function(a)
					st.mid = from:Lerp(Q, S.ease.out(a))
				end)
				S.warn(Q, 4.5, 0.65, c)
				S.say(Q + UP * 7, "IL PONTE CADE...", c2, 0.6)
			end },
			{ 2.0, function()
				S.anim(0.12, function(a)
					st.apex = 4.8 - 3.8 * a
				end)
				if not u.alive then
					return
				end
				S.show("label", st.mid + UP * 6, { tx = "PRESO!", c = c2, size = 1.4 })
				S.shake(st.mid, 0.4)
				local _, list = S.hit(u, st.mid, 4.5, 9 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
				end
				S.warn(st.mid, 4.5, 0.6, c)
			end },
			{ 2.6, function()
				S.anim(0.2, function(a)
					st.apex = 1 + 4.5 * S.ease.out(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", st.mid + UP * 6, { tx = "VIA!", c = c1, size = 1.3 })
				S.show("confetti", st.mid + UP * 3, { c = c1, c2 = c2, n = 18 })
				S.hit(u, st.mid, 4.5, 4 * k, { knock = 4, up = 22, fx = item.fx, bag = bag })
			end },
			{ 2.95, function()
				S.anim(0.25, function(a)
					st.bow = 0.6 * a
				end)
			end },
			{ 3.2, function()
				for i = 1, 6 do
					S.fade(dn[i].body, 0.35)
					S.fade(dn[i].head, 0.35)
					S.fade(dn[i].wave, 0.35)
					S.fade(dn[i].arm, 0.35)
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
			G.after(0.15, function()
				dance(ps, item)
			end, "ballo_di_gruppo")
		end,
	}
end
