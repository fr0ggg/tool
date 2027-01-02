-- TASTIERA (stella R, shoot): la raffica elettronica di note resta. Al primo colpo (poi ogni 7 secondi)
-- sopra il nemico si accende il pannellino dei tasti OTTAVA della tastiera, con il "+" e il "-" e lo
-- schermino verde. "OTTAVA SU!": il "+" si schiaccia due volte, "PIIP!", e il nemico si rimpicciolisce con
-- una vocina. Poi "OTTAVA GIU'!": il "-" pesta tre volte e da terra salgono note sempre piu' gravi,
-- "BWOM!", "BWOOM!", fino al "BWOOOOM!" finale che lo sbalza via (i cerchi sono l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PANEL = Color3.fromRGB(30, 30, 36)
	local LCD = Color3.fromRGB(120, 255, 140)
	local CYAN = Color3.fromRGB(80, 220, 255)
	local ORANGE = Color3.fromRGB(255, 140, 40)

	local function octave(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 60)
		if not e then
			return
		end
		w.ottT = G.now() + 7
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, CYAN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local panel = S.part({ size = Vector3.new(6, 0.5, 2.6), color = item.colors[1] or PANEL, life = L })
		local lcd = S.part({ size = Vector3.new(2, 0.2, 1.2), color = LCD, neon = true, life = L })
		local bUp = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4), color = CYAN, neon = true, life = L })
		local bDn = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4), color = ORANGE, neon = true, life = L })
		-- pu / pd: quanto e' schiacciato il tasto "+" / "-"
		local st = { y = 18, pu = 0, pd = 0 }
		local H = P + UP * 9
		S.loop(function(dt, t)
			if not panel.Parent then
				return false
			end
			local C = CFrame.lookAt(H + UP * st.y, H + UP * st.y - d) * CFrame.Angles(0.5, 0, 0)
			panel.CFrame = C
			lcd.CFrame = C * CFrame.new(0, 0.3, 0)
			bUp.CFrame = C * CFrame.new(-2.1, 0.45 - 0.35 * st.pu, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bDn.CFrame = C * CFrame.new(2.1, 0.45 - 0.35 * st.pd, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = 18 * (1 - S.ease.out(a))
		end)
		local function press(key)
			S.anim(0.2, function(a)
				st[key] = math.sin(a * math.pi)
			end)
		end
		S.say(H + UP * 3, "OTTAVA SU!", CYAN, 0.9)
		S.warn(P, 4, 0.6, CYAN)
		local ups = { { 0.6, "OTT +1", "PIIP!" }, { 1.15, "OTT +2", "PIIIIP!" } }
		for i = 1, 2 do
			local s = ups[i]
			G.after(s[1], function()
				if not u.alive then
					return
				end
				press("pu")
				S.show("label", H + UP * 2, { tx = s[2], c = LCD, size = 0.7 })
				S.show("label", P + UP * 5, { tx = s[3], c = CYAN, size = 0.6 + i * 0.2 })
				S.show("ring", P + UP * 2, { c = CYAN, r = 2.5 })
				local n, list = S.hit(u, P, 4, 2 * k, { knock = 2, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "shrink", 2.2)
				end
				if i == 1 then
					S.say(P + UP * 6, "VOCINA!", CYAN, 0.5)
					S.warn(P, 4, 0.55, CYAN)
				end
			end, "tastiera su")
		end
		G.after(1.15, function()
			S.say(H + UP * 3, "OTTAVA GIU'!", ORANGE, 0.9)
			S.warn(P, 5, 1.5, G.fxColor(item.fx, ORANGE))
		end, "tastiera giu")
		local downs = { { 1.7, "BWOM!", 3, 0 }, { 2.1, "BWOOM!", 3, 0 }, { 2.6, "BWOOOOM!", 7, 22 } }
		for i = 1, 3 do
			local s = downs[i]
			G.after(s[1], function()
				if not u.alive then
					return
				end
				press("pd")
				S.show("label", H + UP * 2, { tx = "OTT -" .. i, c = LCD, size = 0.7 })
				S.show("label", P + UP * 4, { tx = s[2], c = ORANGE, size = 0.8 + i * 0.25 })
				S.fx("thud", { pos = P, r = 2 + i })
				S.show("ring", P + UP * 0.5, { c = ORANGE, r = 3 + i, dur = 0.4 })
				S.shake(P, 0.3 * i)
				S.hit(u, P, 5, s[3] * k, { knock = s[4], up = 4 + s[4] * 0.6, fx = item.fx, bag = bag })
			end, "tastiera bwom")
		end
		G.after(2.9, function()
			S.anim(0.3, function(a)
				st.y = 18 * a * a
			end)
		end, "tastiera via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.ottT or 0) then
				return
			end
			w.ottT = G.now() + 7
			G.after(0.1, function()
				octave(ps, item, w)
			end, "tastiera")
		end,
	}
end
