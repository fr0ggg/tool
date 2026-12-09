-- ABBEVERATOIO (stella S, build): l'acqua fresca che rimette in sesto tutta la squadra resta. In piu' accanto
-- all'abbeveratoio spunta una vecchia POMPA A MANO e da li' parte un CANALE di legno su cavalletti che si allunga
-- da solo, asse dopo asse, fino al nemico: "TOC! TOC! TOC!". La leva della pompa fa tre bei colpi, "CIAC! CIAC!
-- CIAC!", e lungo il canale scende un'onda d'acqua con sopra una paperella di legno che fa il surf (la striscia
-- accesa e il cerchio sono l'avviso). In fondo l'onda salta fuori dal canale, "SPLASH!", e il nemico vola via
-- fradicio e lento, mentre la paperella atterra dritta in piedi: "SALUTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local WATER = Color3.fromRGB(80, 160, 230)
	local IRON = Color3.fromRGB(70, 90, 80)
	local DUCK = Color3.fromRGB(240, 200, 60)
	local N = 5

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cA = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cA)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u)) + side * 3 + d * 2
		local Z = P - d * 3
		local len = math.max(4, (Z - A).Magnitude)
		local seg = len / N
		local L = 3.6
		local function top(s)
			return A + d * s + UP * (3.6 - 2 * s / len)
		end
		local pump = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = IRON, mat = "Metal", life = L })
		pump.CFrame = CFrame.new(A - d * 0.8 + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2)
		local lever = S.part({ size = Vector3.new(0.2, 0.2, 2.2), color = IRON, mat = "Metal", life = L })
		local st = { lever = 0 }
		S.loop(function()
			if not lever.Parent then
				return false
			end
			lever.CFrame = S.face(A - d * 0.8 + UP * 3, d) * CFrame.Angles(st.lever, 0, 0) * CFrame.new(0, 0, 1)
			return true
		end, L)
		for i = 1, N do
			G.after(0.1 + i * 0.13, function()
				if not S.alive(rec) then
					return
				end
				local s = (i - 0.5) * seg
				local p = top(s)
				local board = S.part({ size = Vector3.new(1.6, 0.6, seg + 0.05), color = cW, mat = "WoodPlanks", life = L - 0.1 - i * 0.13 })
				board.CFrame = CFrame.lookAt(p, top(s + 0.5))
				local h = p.Y - S.ground(p).Y
				S.part({ size = Vector3.new(1.8, math.max(0.5, h), 0.25), cf = CFrame.new(S.ground(p) + UP * h / 2) * CFrame.fromMatrix(Vector3.new(), side, UP), color = cW, mat = "Wood", life = L - 0.1 - i * 0.13 })
				if i % 2 == 1 then
					S.show("label", p + UP * 2, { tx = "TOC!", c = cW, size = 0.7 })
				end
			end, "abbeveratoio asse")
		end
		S.seq({
			{ 0.85, function()
				local mid = (A + P) / 2
				S.part({ size = Vector3.new(3, 0.12, (P - A).Magnitude), cf = CFrame.lookAt(mid + UP * 0.08, P + UP * 0.08), color = c, neon = true, transp = 0.55, life = 1.2 })
				S.warn(P, 4, 1.15, c)
				S.anim(0.75, function(a)
					st.lever = math.sin(a * math.pi * 3) * 0.6
				end)
			end },
			{ 0.9, function()
				S.show("label", A + UP * 5, { tx = "CIAC! CIAC! CIAC!", c = IRON, size = 0.9 })
			end },
			{ 1.55, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local wave = S.part({ size = Vector3.new(1.3, 0.8, 1.6), color = cA, mat = "Glass", transp = 0.25, life = 1.4 })
				local duck = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 1.1), color = DUCK, life = 1.6 })
				local head = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = DUCK, life = 1.6 })
				S.anim(0.45, function(a)
					local p = top(len * a)
					wave.CFrame = CFrame.lookAt(p + UP * 0.6, top(len * a + 0.5) + UP * 0.6)
					duck.CFrame = wave.CFrame * CFrame.new(0, 0.7, 0)
					head.CFrame = duck.CFrame * CFrame.new(0, 0.4, -0.45)
				end, function()
					local from = top(len) + UP * 0.6
					S.fly(wave, from, P + UP * 1, 0.15, 1.5, function()
						S.fade(wave, 0.2)
					end)
					local land = S.ground(P + d * 4) + UP * 0.35
					S.anim(0.6, function(a)
						local p = from:Lerp(land, a) + UP * (5 * 4 * a * (1 - a))
						if duck.Parent then
							duck.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(a * math.pi * 2, 0, 0)
							head.CFrame = duck.CFrame * CFrame.new(0, 0.4, -0.45)
						end
					end)
				end)
			end },
			{ 2.1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = cA, size = 1.4 })
				S.fx("geyser", { c = cA, pos = P, r = 3.5 })
				S.show("sparkle", P + UP * 2, { c = cA, c2 = Color3.fromRGB(255, 255, 255), n = 10, r = 4 })
				S.hit(u, P, 4, 10 * k, { knock = 30, up = 18, slow = 2, fx = item.fx, bag = rec })
			end },
			{ 2.75, function()
				S.say(S.ground(P + d * 4) + UP * 2, "SALUTE!", DUCK, 0.7)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "abbeveratoio")
		end,
	}
end
