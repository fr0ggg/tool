-- BIBITA TROPICALE (stella P, buff): un sorso di succo fresco e scatti come in vacanza, come sempre. In piu'
-- ti compare accanto un bicchierone di succo di frutta con la cannuccia, la fetta d'arancia e l'ombrellino
-- di carta. "SLURP!": la fetta d'arancia si stacca e rotola come una ruota lungo la striscia fino al nemico,
-- "ZAC!". Poi l'ombrellino vola sopra di lui e si apre girando, il bicchiere si inclina e piovono i cubetti
-- di ghiaccio (il cerchio e' l'avviso): "CLINK! CLINK!", e lui resta tutto infreddolito e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local PINK = Color3.fromRGB(255, 110, 170)
	local ICE = Color3.fromRGB(200, 235, 255)
	local GLASS = Color3.fromRGB(220, 245, 255)

	local function drink(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cJ = item.colors[1] or ORANGE
		local cU = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cJ)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(4, 2.6, 2.6), color = GLASS, transp = 0.55, mat = "Glass", life = L })
		local juice = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.3, 2.3), color = cJ, life = L })
		local straw = S.part({ size = Vector3.new(0.25, 4, 0.25), color = cU, life = L })
		local slice = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.2, 2.2), color = ORANGE, life = L })
		local pith = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.6, 1.6), color = Color3.fromRGB(255, 220, 120), life = L })
		local canopy = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = cU, life = L })
		local stick = S.part({ size = Vector3.new(0.12, 1.8, 0.12), color = Color3.fromRGB(240, 230, 200), life = L })
		local strip = S.part({ size = Vector3.new(1.6, 0.1, 1), color = c, neon = true, transp = 0.5, life = 1.6 })
		local st = { g = O + side * 3.5 + UP * 2.5, tilt = 0, fill = 1, sl = nil, roll = 0, um = nil, open = 0, spin = 0 }
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			local gcf = CFrame.lookAt(st.g, st.g + d) * CFrame.Angles(-st.tilt, 0, 0)
			glass.CFrame = gcf * CFrame.Angles(0, 0, math.pi / 2)
			juice.Size = Vector3.new(0.2 + 3 * st.fill, 2.3, 2.3)
			juice.CFrame = gcf * CFrame.new(0, -1.9 + juice.Size.X / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			straw.CFrame = gcf * CFrame.new(0.5, 2, 0.3) * CFrame.Angles(0, 0, -0.3)
			local scf
			if st.sl then
				scf = CFrame.lookAt(st.sl, st.sl + d) * CFrame.Angles(-st.roll, 0, 0)
			else
				scf = gcf * CFrame.new(-1.2, 1.9, 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
			slice.CFrame = scf
			pith.CFrame = scf
			local ucf
			if st.um then
				ucf = CFrame.new(st.um) * CFrame.Angles(0, st.spin, 0)
			else
				ucf = gcf * CFrame.new(0.9, 2.6, -0.6) * CFrame.Angles(0, 0, 0.35)
			end
			local w = 1.6 + 5.4 * st.open
			canopy.Size = Vector3.new(0.15 + 0.2 * st.open, w, w)
			canopy.CFrame = ucf * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			stick.CFrame = ucf
			return u.alive
		end, L)
		local A = O + side * 3.5 + d * 1.5
		local B = P + d * 3
		local mid = (A + B) / 2
		strip.Size = Vector3.new(1.6, 0.1, (B - A).Magnitude)
		strip.CFrame = CFrame.lookAt(mid + UP * 0.1, B + UP * 0.1)
		S.say(st.g + UP * 3, "SLURP!", cJ, 0.6)
		S.anim(0.5, function(a)
			st.fill = 1 - 0.4 * a
		end)
		S.warn(P, 2.6, 0.9, c)
		local seen = {}
		S.seq({
			{ 0.35, function()
				local from = st.g + UP * 1.9
				S.anim(0.3, function(a)
					st.sl = from:Lerp(A + UP * 1.1, a)
				end)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.say(A + UP * 3, "ROTOLA!", ORANGE, 0.6)
				local last = A + UP * 1.1
				S.anim(0.55, function(a)
					local p = A:Lerp(B, a) + UP * 1.1
					st.roll = (p - A).Magnitude / 1.1
					st.sl = p
					if u.alive then
						local hits = S.sweep(u, last, p, 1.6, 7 * k, { knock = 10, fx = item.fx, bag = bag }, seen)
						if #hits > 0 then
							S.show("label", p + UP * 4, { tx = "ZAC!", c = ORANGE, size = 1.2 })
						end
					end
					last = p
				end, function()
					S.fade(slice, 0.3)
					S.fade(pith, 0.3)
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				local e2 = S.enemy(u, 50)
				local Q = S.ground(e2 and G.pos(e2) or P)
				st.Q = Q
				local u0 = st.g + Vector3.new(0.9, 2.6, 0)
				local g0 = st.g
				S.anim(0.5, function(a)
					st.um = u0:Lerp(Q + UP * 9, S.ease.out(a)) + UP * math.sin(a * math.pi) * 2
					st.g = g0:Lerp(Q - d * 1.5 + UP * 6.5, S.ease.inOut(a))
					st.open = a
					st.spin = a * 8
				end)
				S.warn(Q, 4, 1, c)
			end },
			{ 2.15, function()
				S.say(st.g + UP * 3, "CUBETTI!", ICE, 0.6)
				S.anim(0.4, function(a)
					st.tilt = 2.1 * S.ease.out(a)
					st.spin = 8 + a * 10
				end)
			end },
			{ 2.35, function()
				local Q = st.Q
				if not Q then
					return
				end
				for i = 1, 4 do
					local cube = S.part({ size = Vector3.new(1.1, 1.1, 1.1), color = ICE, transp = 0.3, mat = "Ice", life = 1.4 })
					local off = Vector3.new(math.cos(i * 1.57), 0, math.sin(i * 1.57)) * 1.4
					S.fly(cube, st.g + d * 1.5, Q + off + UP * 0.5, 0.4 + i * 0.04, 1, nil, 1)
				end
			end },
			{ 2.75, function()
				local Q = st.Q
				if not (Q and u.alive) then
					return
				end
				S.show("label", Q + UP * 6, { tx = "CLINK! CLINK!", c = ICE, size = 1.2 })
				S.show("sparkle", Q + UP, { c = ICE, n = 10 })
				S.hit(u, Q, 4, 7 * k, { knock = 4, slow = 2, fx = item.fx, bag = bag })
				S.say(Q + UP * 4, "BRRR!", ICE, 0.7)
			end },
			{ 3.3, function()
				for _, p in ipairs({ glass, juice, straw, canopy, stick }) do
					S.fade(p, 0.4)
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
				drink(ps, item)
			end, "bibita_tropicale")
		end,
	}
end
