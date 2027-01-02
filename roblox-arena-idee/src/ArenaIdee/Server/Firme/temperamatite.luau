-- TEMPERAMATITE (stella I, buff): i tuoi colpi diventano piu' appuntiti come sempre. In piu' accanto a te
-- galleggia il temperamatite con una matita gigante infilata: la manovella gira, "GRRR-GRRR", i trucioli
-- volano dappertutto e la barra PUNTA si riempie. Poi la matita salta fuori affilatissima, si gira verso
-- il nemico (corsia d'avviso) e parte come un giavellotto: "PUNTA FINA!". Si pianta per terra: "TOINK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 50)
	local WOOD = Color3.fromRGB(235, 195, 140)
	local GRAPHITE = Color3.fromRGB(50, 50, 55)
	local PINK = Color3.fromRGB(255, 150, 170)
	local SHAVING = Color3.fromRGB(215, 150, 90)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local boxC = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local c = G.fxColor(item.fx, YELLOW)
		local dir = S.dir(u, ps.aim)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		-- la matita (corpo, legno, mina, gomma) e il temperamatite con la manovella
		local pc = {
			body = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.9, 0.9), color = YELLOW, life = 3.3 }),
			wood = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 0.6, 0.6), color = WOOD, mat = "Wood", life = 3.3 }),
			lead = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = GRAPHITE, life = 3.3 }),
			gum = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 0.95, 0.95), color = PINK, life = 3.3 }),
		}
		local box = S.part({ size = Vector3.new(1.8, 1.8, 1.8), color = boxC, mat = "Metal", life = 1.8 })
		local crank = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = Color3.fromRGB(180, 180, 190), mat = "Metal", life = 1.8 })
		local st = { pos = nil, d = right, roll = 0, follow = true, push = 0 }
		local function placePencil()
			if not pc.body.Parent then
				return
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.roll, 0, 0)
			pc.body.CFrame = cf
			pc.wood.CFrame = cf * CFrame.new(3.5, 0, 0)
			pc.lead.CFrame = cf * CFrame.new(4.1, 0, 0)
			pc.gum.CFrame = cf * CFrame.new(-3.3, 0, 0)
		end
		S.loop(function(dt, t)
			if not (pc.body.Parent and u.alive) or t > 3.2 then
				return false
			end
			if st.follow then
				local B = G.pos(u) + right * 3 + UP * 3
				st.pos = B - right * (4.6 - st.push)
				st.roll = st.roll + dt * 12
				if box.Parent then
					box.CFrame = CFrame.lookAt(B, B + right)
					crank.CFrame = CFrame.lookAt(B, B + right) * CFrame.new(0, 0, -1.1) * CFrame.Angles(0, 0, t * 12) * CFrame.new(0, 0.6, 0)
				end
			end
			placePencil()
			return true
		end, 3.3)
		S.say(u.model, "GRRR-GRRR", boxC, 0.9)
		S.show("meter", u, { tx = "PUNTA", c = c, dur = 0.9 })
		for i = 0, 3 do
			G.after(0.1 + i * 0.25, function()
				if box.Parent then
					S.show("props", box.Position, { mode = "wedge", c = SHAVING, n = 3, size = 0.4 })
				end
			end, "temperamatite trucioli")
		end
		local P, A, D
		S.seq({
			-- la matita esce e mira: avviso
			{ 0.9, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
				st.follow = false
				A = G.pos(u) + UP * 4.5
				D = (P + UP * 1.5 - A).Unit
				st.pos = A
				st.d = D
				S.fade(box, 0.3)
				S.fade(crank, 0.3)
				S.say(A + UP * 2.5, "AFFILATA!", c, 0.7)
				local flat = G.flatDir(G.pos(u), P)
				local len = (P - G.pos(u)).Magnitude + 4
				S.part({ size = Vector3.new(1.6, 0.12, len), color = c, neon = true, transp = 0.55, life = 0.75,
					cf = S.face(S.ground(G.pos(u)) + flat * (len / 2) + UP * 0.08, flat) })
				S.warn(P, 2.8, 0.75, c)
			end },
			-- PUNTA FINA: il giavellotto
			{ 1.7, function()
				if not (P and u.alive and pc.body.Parent) then
					return
				end
				local E = P + D * 3
				local seen, last = {}, A
				S.show("label", A + UP * 2, { tx = "PUNTA FINA!", c = c, size = 1.1 })
				S.anim(0.25, function(a)
					st.pos = A:Lerp(E, a)
					st.roll = 0
					S.sweep(u, last, st.pos, 2.2, 9 * k, { knock = 35, slow = 1.5, fx = item.fx, bag = bag }, seen)
					last = st.pos
				end, function()
					S.show("label", E + UP * 4, { tx = "TOINK!", c = YELLOW, size = 0.9 })
					S.show("props", E, { mode = "wedge", c = SHAVING, n = 8, size = 0.5 })
					local base = st.d
					S.anim(0.6, function(a)
						local wob = math.sin(a * 30) * 0.12 * (1 - a)
						st.d = (base + Vector3.new(wob, 0, -wob)).Unit
					end)
				end)
			end },
			{ 2.7, function()
				for _, p in pairs(pc) do
					if p.Parent then
						S.fade(p, 0.4)
					end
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
			run(ps, item)
		end,
	}
end
