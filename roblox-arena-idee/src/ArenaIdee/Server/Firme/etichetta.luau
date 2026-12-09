-- ETICHETTA (stella T, shoot): i cartellini lanciati come stelline restano. Al primo colpo e poi ogni quarto
-- vola sul nemico un'ETICHETTA DEI VESTITI gigante, quella bianca col bordino rosso e i simboli del lavaggio
-- (la vaschetta, il triangolino, il quadratino col cerchio), e gli si appiccica dietro al colletto (il
-- cerchio e' l'avviso). "PIZZICA! PIZZICA!": lui si dimena tutto e si gratta, e l'etichetta frulla come una
-- bandierina. Poi dall'alto scende un filo che l'aggancia: "VIA QUELL'ETICHETTA!"... "STRAPP!": l'etichetta
-- viene strappata via verso il cielo e lui fa una giravolta per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local RED = Color3.fromRGB(220, 50, 60)
	local INK = Color3.fromRGB(60, 60, 80)

	local function tag(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local label = S.part({ size = Vector3.new(2.4, 3.2, 0.12), color = cW, mat = "Fabric", life = L })
		local band = S.part({ size = Vector3.new(2.5, 0.4, 0.14), color = cR, mat = "Fabric", life = L })
		local sym = {
			S.part({ shape = "Ball", size = Vector3.new(0.8, 0.5, 0.15), color = INK, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.6, 0.7), color = INK, life = L }),
			S.part({ size = Vector3.new(0.65, 0.65, 0.15), color = INK, life = L }),
		}
		local thread = S.part({ size = Vector3.new(0.08, 0.08, 1), color = INK, transp = 1, life = L })
		-- pos = dove sta l'etichetta, stuck = attaccata al nemico, flut = frullare, yank = strappata (posizione)
		local st = { pos = G.pos(u) + UP * 2, stuck = false, flut = 0, yank = nil, spin = 0, th = 0 }
		S.loop(function(dt, t)
			if not label.Parent then
				return false
			end
			local p = st.pos
			if st.stuck and e.alive and not st.yank then
				p = G.pos(e) + UP * 2.6 - G.flatDir(G.pos(u), G.pos(e)) * 1
				st.pos = p
			end
			if st.yank then
				p = st.yank
			end
			local cf = CFrame.new(p) * CFrame.Angles(math.sin(t * 30) * 0.35 * st.flut, t * 2 + st.spin, math.sin(t * 23) * 0.25 * st.flut)
			label.CFrame = cf
			band.CFrame = cf * CFrame.new(0, 1.45, 0)
			sym[1].CFrame = cf * CFrame.new(-0.6, 0.4, -0.1)
			sym[2].CFrame = cf * CFrame.new(0.6, 0.4, -0.1) * CFrame.Angles(0, math.pi / 2, 0)
			sym[3].CFrame = cf * CFrame.new(0, -0.7, -0.1)
			if st.th > 0 then
				local top = p + UP * 14
				local a = p:Lerp(top, 1 - st.th)
				thread.Transparency = 0
				thread.Size = Vector3.new(0.08, 0.08, math.max(0.1, (top - a).Magnitude))
				thread.CFrame = CFrame.lookAt((a + top) / 2, top)
			end
			return true
		end, L)
		S.show("bubble", u, { tx = "ETICHETTA IN ARRIVO!", c = cR })
		S.warn(P, 3, 0.6, c)
		local from = st.pos
		S.anim(0.55, function(a)
			-- l'etichetta insegue il nemico come un cartellino lanciato (si vede arrivare per 0,55 s)
			local to = e.alive and (G.pos(e) + UP * 2.6) or (P + UP * 2.6)
			st.pos = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 3
			st.spin = a * 12
		end, function()
			st.spin = 0
			if e.alive then
				st.stuck = true
			else
				S.say(P + UP * 4, "MANCATO...", cW, 0.5)
				S.fly(label, st.pos, P + UP * 0.2, 0.3, 0)
			end
		end)
		S.seq({
			{ 0.6, function()
				if not (st.stuck and u.alive and e.alive) then
					return
				end
				st.flut = 1
				S.show("label", G.pos(e) + UP * 5, { tx = "PIZZICA! PIZZICA!", c = cR, size = 1 })
				S.hitOne(u, e, 3 * k, { knock = 0, fx = item.fx, bag = w })
				S.status(e, "confuse", 1.2)
				S.show("glyphs", G.pos(e) + UP * 3, { tx = "!?", c = cR, n = 4 })
			end },
			{ 1.05, function()
				if st.stuck and u.alive and e.alive then
					S.say(G.pos(e) + UP * 6, "GRAT GRAT!", cW, 0.5)
					S.hitOne(u, e, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = w })
				end
			end },
			{ 1.2, function()
				if not st.stuck then
					return
				end
				S.anim(0.5, function(a)
					st.th = a
				end)
				S.say(st.pos + UP * 8, "VIA QUELL'ETICHETTA!", INK, 0.6)
				if e.alive then
					S.warn(S.ground(G.pos(e)), 3, 0.7, c)
				end
			end },
			{ 1.9, function()
				if not st.stuck then
					return
				end
				local p0 = st.pos
				S.anim(0.5, function(a)
					st.yank = p0 + UP * 12 * S.ease.out(a)
					st.spin = a * 14
					st.th = 1 - a
				end)
				st.flut = 0
				if not (u.alive and e.alive) then
					return
				end
				local Q = S.ground(G.pos(e))
				S.show("label", Q + UP * 6, { tx = "STRAPP!", c = cR, size = 1.4 })
				S.show("props", Q + UP * 3, { c = cW, c2 = cR, n = 8, mode = "cube", size = 0.3 })
				S.hitOne(u, e, 7 * k, { knock = 6, up = 26, fx = item.fx, bag = w })
			end },
			{ 2.45, function()
				S.fade(label, 0.3)
				S.fade(band, 0.3)
				S.fade(thread, 0.3)
				for i = 1, 3 do
					S.fade(sym[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			tag(ps, item, w)
		end,
	}
end
