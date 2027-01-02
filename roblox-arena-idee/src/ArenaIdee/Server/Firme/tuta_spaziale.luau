-- TUTA SPAZIALE (stella G, potere): la corazza e i salti lunari restano. In piu' "RIENTRO IN CORSO!": sopra
-- il nemico scende piano piano una CAPSULA bianca appesa a un grande paracadute a spicchi arancioni (il cerchio
-- e' l'avviso). Tocca terra di colpo, "AMMARAGGIO!", in un anello di polvere che lo sbalza. Poi il paracadute,
-- ormai sgonfio, gli si affloscia addosso come un lenzuolone e lui non trova piu' l'uscita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(60, 60, 70)
	local GLASS = Color3.fromRGB(150, 210, 255)

	local function capsule(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			S.say(u.model, "CONTROLLO MISSIONE: TUTTO OK!", Color3.new(1, 1, 1), 1)
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local white = item.colors[1] or Color3.fromRGB(240, 240, 240)
		local orange = item.colors[2] or Color3.fromRGB(255, 130, 30)
		local c = G.fxColor(item.fx, orange)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local V = CFrame.Angles(0, 0, math.pi / 2)
		local hull = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 3.6, 3.6), color = white, mat = "Metal", life = L })
		local shield = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.2, 4.2), color = DARK, life = L })
		local nose = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6), color = white, mat = "Metal", life = L })
		local port = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.5), color = GLASS, mat = "Glass", life = L })
		local canopy = S.part({ shape = "Ball", size = Vector3.new(11, 4, 11), color = orange, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 11.2, 11.2), color = white, life = L })
		local lines = {}
		for i = 1, 4 do
			lines[i] = S.part({ size = Vector3.new(0.1, 0.1, 1), color = white, life = L })
		end
		-- y = quota della capsula; cy/cs = quota e schiacciamento del paracadute; cp = dove si affloscia
		local st = { y = 26, cy = 7, cs = 1, cp = P, sway = 1 }
		S.loop(function(dt, t)
			if not hull.Parent then
				return false
			end
			local sw = math.sin(t * 2.5) * 0.08 * st.sway
			local B = CFrame.new(P + UP * st.y) * CFrame.Angles(sw, 0, sw * 0.6)
			hull.CFrame = B * CFrame.new(0, 1.6, 0) * V
			shield.CFrame = B * CFrame.new(0, 0.2, 0) * V
			nose.CFrame = B * CFrame.new(0, 3.2, 0)
			port.CFrame = B * CFrame.new(0, 1.9, -1.75)
			local top = st.cp + UP * (st.y + st.cy)
			canopy.Size = Vector3.new(11, 4 * st.cs, 11)
			canopy.CFrame = CFrame.new(top)
			band.Size = Vector3.new(0.6 * st.cs + 0.1, 11.2, 11.2)
			band.CFrame = CFrame.new(top - UP * 0.4 * st.cs) * V
			for i = 1, 4 do
				local a = i * math.pi / 2 + 0.78
				local p1 = (B * CFrame.new(0, 3.6, 0)).Position
				local p2 = top + Vector3.new(math.cos(a), 0, math.sin(a)) * 5
				lines[i].Size = Vector3.new(0.1, 0.1, math.max(0.2, (p2 - p1).Magnitude))
				lines[i].CFrame = CFrame.lookAt((p1 + p2) / 2, p2)
			end
			return true
		end, L)
		S.say(u.model, "RIENTRO IN CORSO!", white, 0.8)
		S.warn(P, 3.8, 1.3, c)
		S.anim(1.3, function(a)
			st.y = 26 - 26 * (a < 0.75 and a * 0.6 or 0.45 + (a - 0.75) * 2.2)
		end)
		S.seq({
			{ 1.3, function()
				st.y = 0
				st.sway = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "AMMARAGGIO!", c = orange, size = 1.3 })
				S.show("ring", P + UP * 0.5, { c = white, r = 7 })
				S.show("smoke", P + UP, { c = Color3.fromRGB(210, 200, 180), n = 8 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 3.8, 7 * k, { knock = 16, up = 8, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				local t = e.alive and e or S.enemy(u, 45)
				local Q = S.ground(t and G.pos(t) or P)
				st.cp = Q
				S.warn(Q, 5, 0.65, c)
				S.say(canopy, "PFFFFF...", white, 0.5)
				S.anim(0.6, function(a)
					st.cy = 7 - 6.4 * a * a
					st.cs = 1 - 0.8 * a
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				local Q = st.cp
				S.show("label", Q + UP * 5, { tx = "DOV'E' L'USCITA?", c = white, size = 1 })
				local _, list = S.hit(u, Q, 5, 5 * k, { knock = 2, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
			end },
			{ 2.6, function()
				S.say(nose, "BENTORNATI A TERRA!", white, 0.6)
				for _, p in ipairs({ hull, shield, nose, port, canopy, band, lines[1], lines[2], lines[3], lines[4] }) do
					S.fade(p, 0.5)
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
			capsule(ps, item)
		end,
	}
end
