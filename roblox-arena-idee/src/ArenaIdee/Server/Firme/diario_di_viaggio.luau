-- DIARIO DI VIAGGIO (stella R, buff): rileggi i bei ricordi e via ogni brutto stato, come sempre. In piu'
-- il diario si apre davanti a te, "BEI RICORDI...", e una PAGINA a righe vola a stendersi per terra sotto il
-- nemico (il cerchio e' l'avviso). Due strisce di nastro adesivo colorato gli passano sopra a X, "SCOTCH!":
-- resta incollato nel diario come un ricordo. Poi la pagina viene STRAPPATA via di colpo, "STRAAAP!", e lui
-- vola in aria. E tu, soddisfatto: "QUESTA LA TENGO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COVER = Color3.fromRGB(140, 90, 55)
	local PAPER = Color3.fromRGB(245, 235, 205)
	local INK = Color3.fromRGB(110, 160, 220)
	local TAPE = { Color3.fromRGB(255, 150, 190), Color3.fromRGB(120, 220, 190) }

	local function memories(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or COVER
		local cP = item.colors[2] or PAPER
		local c = G.fxColor(item.fx, TAPE[1])
		local L = 3.2
		local covers = {}
		for i = 1, 2 do
			covers[i] = S.part({ size = Vector3.new(1.7, 2.2, 0.16), color = cC, life = L })
		end
		local inner = S.part({ size = Vector3.new(3.1, 2, 0.08), color = cP, life = L })
		-- o: quanto e' aperto il diario (0 chiuso, 1 spalancato)
		local st = { o = 0 }
		S.loop(function()
			if not (inner.Parent and u.root) then
				return false
			end
			local base = u.root.CFrame * CFrame.new(0, 1.2, -2.6) * CFrame.Angles(0, math.pi, 0)
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				covers[i].CFrame = base * CFrame.Angles(0, sg * (1 - st.o) * 1.45, 0) * CFrame.new(sg * 0.85, 0, 0)
			end
			inner.CFrame = base * CFrame.new(0, 0, -0.1)
			inner.Transparency = 1 - st.o
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.o = S.ease.back(a)
		end)
		S.say(u.model, "BEI RICORDI...", cC, 0.8)
		S.show("sparkle", G.pos(u) + UP * 3, { c = cP, n = 6 })
		local e = S.enemy(u, 50)
		if not e then
			G.after(1, function()
				S.fade(covers[1], 0.3)
				S.fade(covers[2], 0.3)
				S.fade(inner, 0.3)
			end, "diario via")
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local face = CFrame.lookAt(P, P + d)
		local page = S.part({ size = Vector3.new(6, 0.16, 7.4), color = cP, mat = "Fabric", life = L })
		local lines = {}
		for i = 1, 3 do
			lines[i] = S.part({ size = Vector3.new(5.2, 0.05, 0.14), color = INK, life = L })
		end
		local tapes = {}
		for i = 1, 2 do
			tapes[i] = S.part({ size = Vector3.new(0.2, 1.3, 9), color = TAPE[i], transp = 0.25, life = L })
		end
		-- pcf: dove sta la pagina; rip: strappo (alza un lato); tp: scorrimento del nastro (1 fuori, 0 a posto)
		local ps0 = inner.Position
		local pst = { pcf = CFrame.new(ps0), rip = 0, tp = { 1, 1 } }
		S.loop(function()
			if not page.Parent then
				return false
			end
			local cf = pst.pcf
			if pst.rip > 0 then
				cf = cf * CFrame.new(0, 0, 3.7) * CFrame.Angles(-pst.rip * 1.3, 0, 0) * CFrame.new(0, pst.rip * 4, -3.7)
			end
			page.CFrame = cf
			for i = 1, 3 do
				lines[i].CFrame = cf * CFrame.new(0, 0.1, -2.2 + i * 1.2)
			end
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				tapes[i].CFrame = face * CFrame.new(0, 2.2, 0) * CFrame.Angles(0, sg * 0.75, 0) * CFrame.new(0, 0, pst.tp[i] * 14 * sg) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		-- la pagina vola dal diario fin sotto il nemico
		S.anim(0.4, function(a)
			local p = ps0:Lerp(P + UP * 0.1, a) + UP * 3 * math.sin(a * math.pi)
			pst.pcf = CFrame.new(p) * (face - face.Position) * CFrame.Angles(0, (1 - a) * 6, 0)
		end)
		S.warn(P, 3.6, 0.75, c)
		S.seq({
			{ 0.55, function()
				S.anim(0.2, function(a)
					pst.tp[1] = 1 - a
				end)
			end },
			{ 0.75, function()
				S.anim(0.2, function(a)
					pst.tp[2] = 1 - a
				end)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SCOTCH!", c = TAPE[2], size = 1.1 })
				S.hit(u, P, 3.6, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				local _, list = S.hit(u, P, 3.6, 0, { knock = 0, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.1)
				end
			end },
			{ 1.1, function()
				S.warn(P, 3.6, 0.6, c)
				S.show("meter", P + UP * 6, { tx = "STRAPPO", c = TAPE[1], dur = 0.55 })
			end },
			{ 1.72, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "STRAAAP!", c = c, size = 1.4 })
				S.anim(0.3, function(a)
					pst.rip = S.ease.out(a)
				end)
				S.show("props", P + UP, { mode = "cube", c = cP, n = 6, size = 0.4 })
				S.hit(u, P, 3.6, 9 * k, { knock = 10, up = 28, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.say(u.model, "QUESTA LA TENGO!", cC, 0.8)
				S.anim(0.3, function(a)
					st.o = 1 - a
				end)
			end },
			{ 2.6, function()
				for _, p in ipairs({ page, lines[1], lines[2], lines[3], tapes[1], tapes[2], covers[1], covers[2], inner }) do
					S.fade(p, 0.3)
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
				memories(ps, item)
			end, "diario_di_viaggio")
		end,
	}
end
