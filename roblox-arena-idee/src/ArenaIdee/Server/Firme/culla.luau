-- CULLA (stella J, aura): la ninna nanna che fa addormentare chi ti sta vicino resta. In piu' sopra il
-- nemico arriva una nuvoletta con appesa una culla vuota a due corde: comincia a dondolare "NINNA NANNA..."
-- sempre piu' forte lungo la striscia a terra, e a ogni passaggio gli da' una spintarella che lo fa
-- sbadigliare (rallentato, Z che salgono). Al dondolo piu' alto le corde fanno "CRAC!": la culla vola,
-- si ribalta e gli cade in testa come un cappellone, "NANNA!", e lui si appisola. Poi la culla salta via.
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
		local LR, L = 8.5, 4.2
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
		local st = { th = 0, y = 10, C = nil, flip = 0, free = false }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local q = Q + UP * st.y
			for i = 1, 3 do
				clouds[i].CFrame = CFrame.new(q + side * ((i - 2) * 2.2) + UP * (i == 2 and 0.8 or 0))
			end
			local C = st.C
			if not st.free then
				C = q + (d * math.sin(st.th) - UP * math.cos(st.th)) * LR
			end
			local cf = S.face(C, side) * CFrame.Angles(0, 0, -st.th + st.flip)
			box.CFrame = cf
			hood.CFrame = cf * CFrame.new(0, 0.9, 1.3)
			pillow.CFrame = cf * CFrame.new(0, 0.6, -1)
			if not st.free then
				rope(ropeA, (cf * CFrame.new(0, 0.6, -1.6)).Position, q + side * 1.6)
				rope(ropeB, (cf * CFrame.new(0, 0.6, 1.6)).Position, q - side * 1.6)
			end
			return true
		end, L)
		local strip = S.part({ size = Vector3.new(2.4, 0.1, 15), color = c, neon = true, transp = 0.6, life = 2.8, shadow = false,
			cf = S.face(P + UP * 0.08, d) })
		S.fade(strip, 2.7)
		S.anim(0.4, function(a)
			st.y = 10 * (1 - S.ease.out(a))
		end)
		S.say(Q + UP * 3, "NINNA NANNA...", c, 1)
		-- dondolo che cresce: parte a 0,2 s, periodo 0,8 s, in cima alla fine (t = 2,0)
		G.after(0.2, function()
			S.anim(1.8, function(a)
				local t = a * 1.8
				st.th = (0.2 + 0.9 * a) * math.sin(2 * math.pi * t / 0.8)
			end)
		end, "culla dondolo")
		local WORDS = { "DONDOLO...", "DONDOLA...", "OOOH...", "UAAAH..." }
		for i = 1, 4 do
			S.seq({ { 0.2 + 0.4 * i, function()
				if not (u.alive and box.Parent) then
					return
				end
				S.show("glyphs", P + UP * 4, { tx = "Z", c = c, n = 3, mode = "rise", dur = 0.7 })
				S.say(P + UP * 6, WORDS[i], c, 0.35)
				S.hit(u, P, 2.8, 2 * k, { knock = 6, slow = 1.2, fx = item.fx, bag = bag })
			end } })
		end
		S.seq({
			{ 2.0, function()
				if not (u.alive and box.Parent) then
					return
				end
				st.C = box.Position
				st.free = true
				S.remove(ropeA)
				S.remove(ropeB)
				S.show("label", Q + UP * 2, { tx = "CRAC!", c = ROPE, size = 1 })
				S.warn(P, 3.5, 0.7, c)
				local A = st.C
				S.anim(0.7, function(a)
					st.C = A:Lerp(P + UP * 2.2, a) + UP * (6 * 4 * a * (1 - a))
					st.flip = math.pi * S.ease.out(a)
				end)
			end },
			{ 2.7, function()
				if not (u.alive and box.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "NANNA!", c = cB, size = 1.3 })
				S.fx("poof", { c = WHITE, pos = P + UP * 1, r = 3 })
				local _, list = S.hit(u, P, 3.5, 7 * k, { knock = 4, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 1.2, 1, u)
				end
				S.show("glyphs", P + UP * 4, { tx = "Zzz", c = c, n = 5, mode = "rise", dur = 1.2 })
			end },
			{ 3.3, function()
				local A = st.C or P
				S.anim(0.6, function(a)
					st.C = A + UP * (10 * a) + d * (4 * a)
					st.flip = math.pi * (1 + 2 * a)
					st.y = 10 * a
				end, function()
					S.fade(box, 0.2)
					S.fade(hood, 0.2)
					S.fade(pillow, 0.2)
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
