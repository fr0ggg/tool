-- SPORE (stella J, aura): la nube che confonde e avvelena resta. In piu' tre spore volano sulla testa del
-- nemico e ci attecchiscono: "MI PRUDE LA TESTA..." e li' spuntano tre funghetti che crescono a vista
-- d'occhio (cerchio verde a terra). Pronti? "POP! POP! POP!": i cappelli scoppiano uno
-- dopo l'altro come popcorn e l'ultimo lo lascia confuso. Se scappa lontano da te, cadono: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIME = Color3.fromRGB(170, 220, 90)
	local OLIVE = Color3.fromRGB(120, 130, 50)
	local STEM = Color3.fromRGB(240, 235, 210)

	local function sprout(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or LIME)
		local c2 = item.colors[2] or OLIVE
		local shrooms = {}
		for i = 1, 3 do
			shrooms[i] = {
				stem = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.3, 0.3), color = STEM, life = 2.6 }),
				cap = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.2, 0.3), color = (i == 2) and c2 or c, life = 2.6 }),
				off = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.8,
			}
			local g = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = c, neon = true, life = 0.6 })
			S.fly(g, G.pos(u) + UP * 2, G.pos(e) + UP * 3, 0.35 + i * 0.05, 3)
		end
		S.say(u.model, "SEMINO SPORE!", c, 0.7)
		local st = { gone = false }
		-- i funghetti stanno sulla testa del nemico e crescono
		S.loop(function(dt, t)
			if st.gone or not shrooms[3].cap.Parent then
				return false
			end
			if not (e.alive and u.alive) or (G.pos(e) - G.pos(u)).Magnitude > 32 then
				st.gone = true
				S.say(G.pos(e) + UP * 4, "PLOP!", c, 0.5)
				for i = 1, 3 do
					S.fade(shrooms[i].stem, 0.3)
					S.fade(shrooms[i].cap, 0.3)
				end
				return false
			end
			local head = G.pos(e) + UP * ((e.height or 5) * 0.5 + 0.3)
			for i = 1, 3 do
				local m = shrooms[i]
				local g = math.min(1, math.max(0, (t - 0.4 - i * 0.12) / 1))
				local s = g
				local h = 0.3 + 1.2 * s
				if m.cap.Parent and m.stem.Parent then
					m.stem.Size = Vector3.new(h, 0.35 + 0.2 * s, 0.35 + 0.2 * s)
					m.stem.CFrame = CFrame.new(head + m.off + UP * h / 2) * CFrame.Angles(0, 0, math.pi / 2)
					local cs = 0.3 + 1.4 * s
					m.cap.Size = Vector3.new(cs, cs * 0.6, cs)
					m.cap.CFrame = CFrame.new(head + m.off + UP * (h + 0.1))
				end
			end
			return true
		end, 2.6)
		G.after(0.5, function()
			if not st.gone and e.alive then
				S.say(e.model or G.pos(e), "MI PRUDE LA TESTA...", c2, 0.8)
				S.warn(S.ground(G.pos(e)), 3, 1.1, c)
			end
		end, "spore")
		-- POP POP POP: un cappello alla volta
		for i = 1, 3 do
			G.after(1.6 + (i - 1) * 0.25, function()
				local m = shrooms[i]
				if st.gone or not (u.alive and e.alive and m.cap.Parent) then
					return
				end
				local p = m.cap.Position
				S.remove(m.cap)
				S.fade(m.stem, 0.3)
				S.show("label", p + UP * 1.5, { tx = "POP!", c = c, size = 0.8 })
				S.fx("poof", { c = (i == 2) and c2 or c, pos = p, r = 2 })
				S.hitOne(u, e, 3 * k, { knock = 4, fx = item.fx, bag = bag })
				if i == 3 then
					S.status(e, "confuse", 1.2, 1, u)
					S.show("glyphs", e, { tx = "?", c = c, n = 4, mode = "orbit" })
				end
			end, "spore pop")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				sprout(ps, item)
			end, "spore")
		end,
	}
end
