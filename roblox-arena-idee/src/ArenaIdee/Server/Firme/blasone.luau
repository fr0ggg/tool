-- BLASONE (stella S, shield): lo stemma della tua casata inventata ti avvolge nella bolla d'onore, come sempre.
-- In piu' dietro al nemico si pianta uno STEMMA GIGANTE (un riccio d'oro su campo blu) e legge ad alta voce
-- le regole dell'araldica... che succedono davvero! "PALO!": la striscia verticale si stacca e cade in
-- avanti su di lui come un'asse (la striscia accesa e il cerchio sono l'avviso). "FASCIA!": la striscia
-- orizzontale scivola fuori e gli passa addosso di lato. Per finire sotto lo stemma si srotola il cartiglio
-- col motto della casata: "MAI SENZA MERENDA!", e il riccio d'oro brilla.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 70, 190)
	local GOLD = Color3.fromRGB(250, 200, 50)
	local RED = Color3.fromRGB(210, 40, 50)
	local PAPER = Color3.fromRGB(250, 240, 215)
	local W, HS = 7, 8

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or BLUE
		local cP = item.colors[2] or GOLD
		local cR = item.colors[3] or RED
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local Q = P + d * 4.5
		local L = 3.5
		local field = S.part({ size = Vector3.new(W, HS, 0.5), color = cF, mat = "Metal", life = L })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.5, 2, W / 2), color = cF, mat = "Metal", life = L })
		local tip2 = S.part({ shape = "Wedge", size = Vector3.new(0.5, 2, W / 2), color = cF, mat = "Metal", life = L })
		local palo = S.part({ size = Vector3.new(1.4, HS, 0.6), color = cP, mat = "Metal", life = L })
		local fascia = S.part({ size = Vector3.new(W, 1.4, 0.6), color = cR, mat = "Metal", life = L })
		local hog = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.4, 0.4), color = cP, neon = true, life = L })
		local scroll = S.part({ size = Vector3.new(0.2, 1, 0.15), color = PAPER, life = L })
		-- rise = sale da terra, fall = il palo cade (0..1), fpos = dove vola la fascia staccata, scroll = cartiglio
		local st = { rise = -HS - 2, fall = 0, fasciaOn = true, fpos = nil, scroll = 0 }
		S.loop(function()
			if not field.Parent then
				return false
			end
			local base = Q + UP * (st.rise + 2)
			local f = CFrame.lookAt(base + UP * HS / 2, base + UP * HS / 2 - d)
			field.CFrame = f
			tip.CFrame = f * CFrame.new(-W / 4, -HS / 2 - 1, 0) * CFrame.Angles(0, -math.pi / 2, math.pi)
			tip2.CFrame = f * CFrame.new(W / 4, -HS / 2 - 1, 0) * CFrame.Angles(0, math.pi / 2, math.pi)
			hog.CFrame = f * CFrame.new(-2, 2.2, -0.4)
			-- il palo ruota attorno al piede, in avanti verso di te
			local foot = CFrame.lookAt(base, base - d) * CFrame.Angles(-st.fall * math.pi / 2, 0, 0)
			palo.CFrame = foot * CFrame.new(0, HS / 2, -0.5)
			if st.fpos then
				fascia.CFrame = CFrame.lookAt(st.fpos, st.fpos - d)
			else
				fascia.CFrame = f * CFrame.new(0, -0.5, -0.5)
			end
			scroll.Size = Vector3.new(0.2 + 8 * st.scroll, 1, 0.15)
			scroll.CFrame = f * CFrame.new(0, -HS / 2 - 1.5, -0.6)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = (-HS - 2) * (1 - S.ease.out(a))
		end)
		S.say(field, "PALO!", cP, 0.8)
		palo.Material = Enum.Material.Neon
		S.warn(P, 3, 0.85, c)
		S.warn(P - d * 3, 2.5, 0.85, c)
		S.seq({
			{ 0.6, function()
				S.anim(0.25, function(a)
					st.fall = a * a
				end)
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				local base = Q + UP * 2
				S.show("label", P + UP * 4, { tx = "TONK!", c = cP, size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				S.line(u, base, base - d * HS, 3, 8 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag })
			end },
			{ 1.1, function()
				S.fade(palo, 0.3)
				S.say(field, "FASCIA!", cR, 0.7)
				fascia.Material = Enum.Material.Neon
				st.P2 = S.ground(e.alive and G.pos(e) or P)
				local start = st.P2 + sd * 8 + UP * 1.8
				local from = Q + UP * (2 + HS / 2 - 0.5) - d * 0.5
				S.anim(0.4, function(a)
					st.fpos = from:Lerp(start, S.ease.inOut(a))
				end)
				S.warn(st.P2, 3.5, 0.75, c)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				local a0 = st.P2 + sd * 8 + UP * 1.8
				local b0 = st.P2 - sd * 8 + UP * 1.8
				local seen = {}
				local prev = a0
				S.show("label", st.P2 + UP * 5, { tx = "SWOOSH!", c = cR, size = 1.1 })
				S.anim(0.3, function(a)
					local p = a0:Lerp(b0, a)
					st.fpos = p
					S.sweep(u, prev, p, 2.8, 7 * k, { knock = 24, up = 6, fx = item.fx, bag = bag }, seen)
					prev = p
				end, function()
					S.fade(fascia, 0.3)
				end)
			end },
			{ 2.3, function()
				S.anim(0.4, function(a)
					st.scroll = S.ease.back(a)
				end)
				S.say(scroll, "MAI SENZA MERENDA!", cP, 0.9)
				S.show("sparkle", G.pos(u) + UP * 2, { c = cP, n = 6 })
				S.show("sparkle", Q + UP * 6, { c = cP, n = 10 })
			end },
			{ 3.1, function()
				S.fade(field, 0.3)
				S.fade(tip, 0.3)
				S.fade(tip2, 0.3)
				S.fade(hog, 0.3)
				S.fade(scroll, 0.3)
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
				go(ps, item)
			end, "blasone")
		end,
	}
end
