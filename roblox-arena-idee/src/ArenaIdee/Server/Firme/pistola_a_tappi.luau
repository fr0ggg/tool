-- PISTOLA A TAPPI (stella H, shoot): i botti che stordiscono restano. Al primo colpo e poi ogni quarto dalla
-- pistola si srotola per terra un lunghissimo NASTRO DI TAPPI rosso, pieno di puntini, fino al nemico e oltre.
-- "ACCENDO!": una scintilla corre lungo il nastro e ogni tappo scoppia al suo passaggio, "PAF! PAF! PAF!",
-- con uno sbuffo di fumo. In fondo c'e' il tappo gigante: "BANG!!", coriandoli e tutti storditi dal botto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(220, 40, 40)
	local CAP = Color3.fromRGB(250, 235, 200)
	local SPARK = Color3.fromRGB(255, 230, 90)

	local function caps(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local goal = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 22)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SPARK)
		local base = S.ground(G.pos(u))
		local d = G.flatDir(base, goal)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local LEN = math.clamp((goal - base).Magnitude + 4, 12, 26)
		local A = base + d * 1.5
		local E = base + d * LEN
		-- il nastro che si srotola, con il rotolo in punta
		local strip = S.part({ size = Vector3.new(1.6, 0.1, 0.2), color = PAPER, mat = "Fabric", life = 2.8 })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.2, 1.2), color = PAPER, mat = "Fabric", life = 0.6 })
		S.anim(0.4, function(a)
			local L = math.max(0.2, (LEN - 1.5) * a)
			strip.Size = Vector3.new(1.6, 0.1, L)
			strip.CFrame = S.face(A + d * (L / 2) + UP * 0.07, d)
			if roll.Parent then
				roll.CFrame = S.face(A + d * L + UP * 0.6, d) * CFrame.Angles(a * 12, 0, 0)
			end
		end)
		-- i tappi: uno ogni 2,2 passi, l'ultimo gigante
		local list = {}
		local n = math.floor((LEN - 1.5) / 2.2)
		for i = 1, n do
			local at = A + d * ((i - 0.5) * 2.2) + UP * 0.2
			list[i] = { at = at, s = (i - 0.5) * 2.2, p = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), cf = CFrame.new(at), color = CAP, life = 2.8 }) }
		end
		local big = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), cf = CFrame.new(E + UP * 0.6), color = PAPER, mat = "Fabric", life = 2.8 })
		S.warn(E, 5, 0.6 + (LEN - 1.5) / 16, c)
		S.say(u.model, "ACCENDO!", c, 0.6)
		local spark = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, transp = 1, life = 2.8 })
		local SPEED = 16
		local nx = 1
		S.loop(function(dt, t)
			if not (spark.Parent and u.alive) then
				return false
			end
			if t < 0.6 then
				return true
			end
			local s = (t - 0.6) * SPEED
			spark.Transparency = 0
			spark.CFrame = CFrame.new(A + d * math.min(s, LEN - 1.5) + UP * 0.4)
			-- scoppia ogni tappo raggiunto dalla scintilla
			while list[nx] and list[nx].s <= s do
				local cp = list[nx]
				if cp.p.Parent then
					cp.p:Destroy()
				end
				if nx % 2 == 1 then
					S.show("label", cp.at + UP * 3, { tx = "PAF!", c = CAP, size = 0.6 })
				end
				S.fx("pop", { c = CAP, pos = cp.at, r = 1.5 })
				S.hit(u, cp.at, 2.2, 2 * k, { knock = 3, fx = item.fx, bag = w })
				nx = nx + 1
			end
			if s >= LEN - 1.5 then
				-- il tappo gigante
				S.show("label", E + UP * 6, { tx = "BANG!!", c = PAPER, size = 1.4 })
				S.show("confetti", E + UP, { c = PAPER, c2 = c, n = 20 })
				S.show("ring", E, { c = c, r = 5 })
				S.flash(E + UP, Color3.new(1, 1, 1), 5)
				S.hit(u, E, 5, 6 * k, { knock = 28, up = 8, stun = 1.2, fx = item.fx, bag = w })
				S.remove(big)
				S.remove(spark)
				S.fade(strip, 0.5)
				for i = nx, #list do
					S.remove(list[i].p)
				end
				return false
			end
			return true
		end, 2.8)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.capBusy or 0) then
				return
			end
			w.capBusy = G.now() + 2.4
			caps(ps, item, w)
		end,
	}
end
