-- CULLA (stella J, aura): la ninna nanna che fa addormentare chi ti sta vicino resta. In piu' sopra il
-- nemico arriva una nuvoletta con appesa una culla a due corde che comincia a dondolare. Al passaggio piu'
-- basso la culla lo raccoglie al volo, "PRESO!", e lo culla avanti e indietro, "NINNA... NANNA...", mentre
-- lui si appisola. Poi l'ultima spinta e' troppo forte: "UPPA-LA'!", la culla lo scodella in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 190, 210)
	local SKY = Color3.fromRGB(170, 215, 255)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local ROPE = Color3.fromRGB(230, 220, 190)

	local function rope(p, a, b)
		if p.Parent then
			p.Size = Vector3.new(0.15, 0.15, (b - a).Magnitude)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	local function rock(ps, item)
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
		local cB = item.colors[2] or PINK
		local c = G.fxColor(item.fx, item.colors[3] or SKY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local LR, L = 8.5, 3.4
		local Q = P + UP * 11
		local box = S.part({ size = Vector3.new(2.2, 1.3, 3.6), color = cB, mat = "Wood", life = L })
		local hood = S.part({ size = Vector3.new(2.4, 1.6, 1.2), color = item.colors[1] or WHITE, mat = "Fabric", life = L })
		local pillow = S.part({ size = Vector3.new(1.6, 0.5, 1), color = WHITE, mat = "Fabric", life = L })
		local ropeA = S.part({ color = ROPE, mat = "Fabric", life = L })
		local ropeB = S.part({ color = ROPE, mat = "Fabric", life = L })
		local clouds = {}
		for i = 1, 3 do
			clouds[i] = S.part({ shape = "Ball", size = Vector3.new(3.4, 2.4, 3.4), color = WHITE, life = L })
		end
		-- th = angolo del dondolo (0 = in basso, proprio sul nemico), y = quota della nuvola
		local st = { th = 0, y = 10 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local q = Q + UP * st.y
			for i = 1, 3 do
				clouds[i].CFrame = CFrame.new(q + side * ((i - 2) * 2.2) + UP * (i == 2 and 0.8 or 0))
			end
			local C = q + (d * math.sin(st.th) - UP * math.cos(st.th)) * LR
			local cf = S.face(C, side) * CFrame.Angles(0, 0, -st.th)
			box.CFrame = cf
			hood.CFrame = cf * CFrame.new(0, 0.9, 1.3)
			pillow.CFrame = cf * CFrame.new(0, 0.6, -1)
			rope(ropeA, (cf * CFrame.new(0, 0.6, -1.6)).Position, q + side * 1.6)
			rope(ropeB, (cf * CFrame.new(0, 0.6, 1.6)).Position, q - side * 1.6)
			return true
		end, L)
		local strip = S.part({ size = Vector3.new(2.4, 0.1, 15), color = c, neon = true, transp = 0.6, life = 2.4, shadow = false,
			cf = S.face(P + UP * 0.08, d) })
		S.fade(strip, 2.3)
		S.warn(P, 3.2, 1.4, c)
		S.anim(0.4, function(a)
			st.y = 10 * (1 - S.ease.out(a))
		end)
		S.say(Q + UP * 3, "NINNA NANNA...", c, 1)
		-- dondolo: parte a 0,2 s, periodo 0,6 s; passa in basso a 1,4 s (la presa) e di nuovo a 2,0 s
		G.after(0.2, function()
			S.anim(1.8, function(a)
				local t = a * 1.8
				local amp = 0.3 + 0.35 * math.min(1, t / 1.2)
				st.th = amp * math.sin(2 * math.pi * t / 0.6)
			end, function()
				S.anim(0.45, function(a)
					st.th = 1.9 * S.ease.out(a)
				end)
			end)
		end, "culla dondolo")
		S.seq({
			{ 1.4, function()
				if not (u.alive and box.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PRESO!", c = cB, size = 1 })
				local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 0.9, 1, u)
				end
				S.show("glyphs", P + UP * 4, { tx = "Z", c = c, n = 4, mode = "rise", dur = 0.8 })
			end },
			{ 1.5, function()
				S.warn(P, 4, 0.65, c)
				S.say(P + UP * 7, "NINNA...", c, 0.3)
			end },
			{ 1.8, function()
				S.say(P + UP * 7, "NANNA...", c, 0.3)
			end },
			{ 2.15, function()
				if not (u.alive and box.Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "UPPA-LA'!", c = cB, size = 1.4 })
				S.fx("poof", { c = WHITE, pos = P + UP * 1, r = 3 })
				S.show("confetti", P + UP * 3, { c = cB, c2 = WHITE, n = 10 })
				S.hit(u, P, 4, 8 * k, { knock = 14, up = 24, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.anim(0.6, function(a)
					st.y = 12 * a
				end, function()
					for _, p in ipairs({ box, hood, pillow, ropeA, ropeB, clouds[1], clouds[2], clouds[3] }) do
						S.fade(p, 0.2)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rock(ps, item)
		end,
	}
end
