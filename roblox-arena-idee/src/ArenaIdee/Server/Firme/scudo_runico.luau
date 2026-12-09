-- SCUDO RUNICO (stella H, scudo): la cupola di rune ti protegge come sempre. In piu' quattro rune luminose
-- si staccano dalla cupola e partono verso il nemico RIMBALZANDO per terra come sassi piatti sull'acqua:
-- prima di ogni rimbalzo si accende il cerchietto dove toccheranno, e a ogni tocco "TIN!". All'ultimo salto
-- si ritrovano tutte sopra di lui e ci cadono insieme: "SIGILLO!", lo spingono via e lo bloccano un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUNE = Color3.fromRGB(60, 150, 255)
	local CYAN = Color3.fromRGB(80, 255, 240)
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function skip(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or RUNE)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local runes = {}
		for i = 1, 4 do
			runes[i] = S.part({ size = Vector3.new(1.6, 0.25, 1.6), color = (i % 2 == 0) and CYAN or c, neon = true, life = 3.4 })
		end
		local offs = { side * 1.5, -side * 1.5, d * 1.5, -d * 1.5 }
		local st = { pos = O + UP * 3.5, spread = 1, spin = 0 }
		local function put()
			st.spin = st.spin + 0.25
			for i = 1, 4 do
				if runes[i].Parent then
					runes[i].CFrame = CFrame.new(st.pos + offs[i] * st.spread) * CFrame.Angles(0, st.spin + i, 0)
				end
			end
		end
		put()
		S.say(u.model, "RUNE, ANDATE!", c, 0.7)
		-- tre rimbalzi: 40%, 75% e 100% della strada (ogni tocco annunciato prima)
		local stops = { 0.4, 0.75, 1 }
		local from = st.pos
		for h = 1, 3 do
			local t0 = 0.3 + (h - 1) * 0.55
			local land = S.ground(O:Lerp(P, stops[h]))
			G.after(t0 - 0.05, function()
				if u.alive then
					S.warn(land, 3, 0.55, c)
				end
			end, "scudo runico")
			G.after(t0, function()
				if not u.alive then
					return
				end
				local a0 = from
				S.anim(0.5, function(a)
					st.pos = a0:Lerp(land + UP * 0.3, a) + UP * (math.sin(a * math.pi) * (3 - h * 0.6))
					put()
				end, function()
					from = land + UP * 0.3
					if not u.alive then
						return
					end
					S.show("label", land + UP * 3, { tx = "TIN!", c = WHITE, size = 0.6 })
					S.fx("pulse", { c = c, pos = land, r = 2.5 })
					S.hit(u, land, 3, 2 * k, { knock = 6, fx = item.fx, bag = bag })
				end)
			end, "scudo runico")
		end
		-- l'ultimo salto: si allargano sopra di lui e cadono insieme
		G.after(2.0, function()
			if not u.alive then
				return
			end
			S.warn(P, 5, 0.7, CYAN)
			S.show("glyphs", P + UP * 6, { tx = "★+", c = c, n = 6, mode = "spin", dur = 0.7 })
			local a0 = st.pos
			S.anim(0.55, function(a)
				st.pos = a0:Lerp(P + UP * 7, S.ease.out(a))
				st.spread = 1 + 1.3 * a
				put()
			end, function()
				S.anim(0.15, function(a)
					st.pos = (P + UP * 7):Lerp(P + UP * 0.3, a * a)
					put()
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SIGILLO!", c = CYAN, size = 1.3 })
					S.show("ring", P, { c = c, r = 6 })
					S.fx("nova", { c = c, pos = P, r = 5 })
					S.hit(u, P, 5, 9 * k, { knock = 30, stun = 0.6, fx = item.fx, bag = bag })
					for i = 1, 4 do
						S.fade(runes[i], 0.5)
					end
				end)
			end)
		end, "scudo runico")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			skip(ps, item)
		end,
	}
end
