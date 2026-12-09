-- SACCHETTO DI LAVANDA (stella S, aura): il profumino che fa addormentare i nemici resta. In piu' sopra il
-- nemico vola il sacchettino lilla, ma il fiocco si scioglie: "OPS!", e i fiorellini secchi piovono tutto
-- attorno a lui. Toccano terra e spuntano subito come un CAMPO DI LAVANDA in miniatura, che ondeggia a onda
-- tutto in giro (il cerchio avvisa): "FRUSH!", e il profumo lo rallenta. Poi il sacchetto fa "SSSLURP!":
-- tutti i fiori volano su a spirale e ci rientrano, passandogli addosso, e il fiocco si richiude stretto con
-- uno sbuffo viola, "FIOCCO!", che lo sbalza via e lo lascia a sonnecchiare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(195, 165, 240)
	local PURPLE = Color3.fromRGB(130, 80, 200)
	local STEM = Color3.fromRGB(110, 160, 90)
	local N = 7
	local R = 3.8

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LILAC
		local cP = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local sack = S.part({ size = Vector3.new(2, 2.2, 2), color = cL, mat = "Fabric", life = L })
		local bowL = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cP, life = L })
		local bowR = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cP, life = L })
		local stems, buds = {}, {}
		for i = 1, N do
			stems[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.25, 0.25), color = STEM, transp = 1, life = L })
			buds[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = cP, mat = "Fabric", transp = 1, life = L })
		end
		-- sy = altezza del sacchetto, flip = sottosopra, fall = fiori che cadono (0..1), grow = steli, wave = onda,
		-- suck = risucchio a spirale (0..1), bow = fiocco
		local st = { sy = 13, flip = 0, fall = 0, grow = 0, wave = 0, suck = 0, bow = 1 }
		S.loop(function(dt, t)
			if not sack.Parent then
				return false
			end
			local top = P + UP * st.sy
			local cf = CFrame.new(top) * CFrame.Angles(0, t * 1.5, st.flip * math.pi + math.sin(t * 3) * 0.1)
			sack.CFrame = cf
			bowL.CFrame = cf * CFrame.new(-0.45 * st.bow, 1.3, 0)
			bowR.CFrame = cf * CFrame.new(0.45 * st.bow, 1.3, 0)
			local mouth = (cf * CFrame.new(0, 1.2, 0)).Position
			for i = 1, N do
				local a = i * math.pi * 2 / N + st.suck * 7
				local r = R * (1 - st.suck)
				local ground = P + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * (st.suck * st.sy * 0.9)
				local p = mouth:Lerp(ground, st.fall)
				local h = 2.6 * st.grow * (1 - st.suck * 0.7)
				local lean = 0.45 * st.wave * math.sin(t * 7 - i * 0.9)
				local base = CFrame.new(p) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, lean)
				stems[i].Transparency = (h > 0.2) and 0 or 1
				stems[i].Size = Vector3.new(math.max(0.1, h), 0.25, 0.25)
				stems[i].CFrame = base * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				buds[i].Transparency = (st.fall > 0) and 0 or 1
				buds[i].Size = Vector3.new(0.6, 0.6 + 0.9 * st.grow, 0.6)
				buds[i].CFrame = base * CFrame.new(0, h + 0.3, 0)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.sy = 13 - 6 * S.ease.out(a)
		end, function()
			S.say(sack, "OPS!", cL, 0.5)
			S.anim(0.25, function(a)
				st.flip = a
				st.bow = 1 + a * 0.8
			end)
		end)
		S.seq({
			{ 0.55, function()
				S.warn(P, R + 0.8, 0.85, c)
				S.anim(0.35, function(a)
					st.fall = a * a
				end, function()
					S.anim(0.3, function(a)
						st.grow = S.ease.back(a)
					end)
				end)
			end },
			{ 1.2, function()
				st.wave = 1
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "FRUSH!", c = cP, size = 1 })
				S.show("ring", P + UP, { c = cL, r = R + 1 })
				S.show("glyphs", P + UP * 2, { tx = "✿", c = cL, n = 8, r = 3, mode = "rise" })
				S.hit(u, P, R + 0.8, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.warn(P, 5, 0.85, cP)
				S.say(sack, "SSSLURP!", cP, 0.6)
				S.anim(0.25, function(a)
					st.flip = 1 - a
				end)
				S.anim(0.75, function(a)
					st.suck = a * a
				end)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				st.bow = 1
				S.show("label", P + UP * 8, { tx = "FIOCCO!", c = cL, size = 1.3 })
				S.show("smoke", P + UP * 3, { c = cL, c2 = cP, n = 14, r = 5 })
				local _, list = S.hit(u, P, 5, 6 * k, { knock = 12, up = 14, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 1.2, 1, u)
				end
				local y0 = st.sy
				S.anim(0.5, function(a)
					st.sy = y0 + 6 * a
				end)
			end },
			{ 3.0, function()
				S.fade(sack, 0.25)
				S.fade(bowL, 0.25)
				S.fade(bowR, 0.25)
				for i = 1, N do
					S.fade(stems[i], 0.2)
					S.fade(buds[i], 0.2)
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
				go(ps, item)
			end, "sacchetto lavanda")
		end,
	}
end
