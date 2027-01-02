-- ACCIARINO (stella I, aura): la pioggia di scintille attorno a te resta. In piu' in mano ti compaiono la
-- pietra focaia e la lama d'acciaio: "SCRITCH! SCRITCH! SCRITCH!". Ogni sfregata lancia una scintilla su uno
-- dei tre mucchietti di rametti posati attorno al nemico, che prende fuoco e fuma ("fff..."). Quando sono
-- accesi tutti e tre, le fiammelle si uniscono in mezzo in una colonna di fuoco: "FIAMMATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TWIG = Color3.fromRGB(120, 80, 45)
	local FLAME = Color3.fromRGB(255, 140, 40)

	local function strike(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local stone = item.colors[1] or Color3.fromRGB(60, 60, 70)
		local fire = item.colors[2] or FLAME
		local c = G.fxColor(item.fx, fire)
		local d0 = S.dir(u, ps.aim)
		-- pietra e acciarino davanti alle mani
		local flint = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.9, 1), color = stone, mat = "Slate", life = 2.4 })
		local steel = S.part({ size = Vector3.new(0.3, 0.3, 1.8), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = 2.4 })
		local st = { scrape = 0 }
		S.loop(function(dt, t)
			if not (flint.Parent and u.alive and u.root) then
				return false
			end
			local hand = u.root.CFrame * CFrame.new(0, 0.5, -2)
			flint.CFrame = hand
			local s = math.sin(t * 18) * st.scrape
			steel.CFrame = hand * CFrame.new(0.8 + s * 0.6, 0.4 - s * 0.3, 0) * CFrame.Angles(0, 0, 0.6)
			return t < 2.3
		end, 2.4)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d0 * 14))
			local R = 5.5 * sz
			S.warn(P, R, 1.7, c)
			local piles = {}
			for i = 1, 3 do
				local a = (i / 3) * math.pi * 2 + 0.5
				local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2 * sz
				piles[i] = { q = q }
				for j = 1, 2 do
					S.part({ size = Vector3.new(0.25, 0.25, 1.8), cf = CFrame.new(q + UP * 0.25) * CFrame.Angles(0, j * 1.6 + a, 0.25), color = TWIG, mat = "Wood", life = 2.6 })
				end
			end
			for i = 1, 3 do
				G.after(0.15 + (i - 1) * 0.35, function()
					if not (u.alive and u.root and flint.Parent) then
						return
					end
					st.scrape = 1
					S.show("label", flint.Position + UP * 3, { tx = "SCRITCH!", c = fire, size = 0.6 })
					local sp = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(255, 230, 120), neon = true, life = 1 })
					local q = piles[i].q
					S.fly(sp, flint.Position, q + UP * 0.6, 0.45, 4, function()
						S.remove(sp)
						if not u.alive then
							return
						end
						local fl = S.part({ shape = "Ball", size = Vector3.new(0.8, 1.4, 0.8), cf = CFrame.new(q + UP * 0.9), color = fire, neon = true, life = 2 })
						piles[i].f = fl
						S.show("smoke", q + UP, { c = Color3.fromRGB(120, 120, 120), n = 3 })
						S.say(q + UP * 2.5, "fff...", fire, 0.5)
						S.hit(u, q, 2.5, 2 * k, { knock = 0, burn = 1, fx = item.fx, bag = bag })
					end)
				end, "acciarino scintilla")
			end
			-- le tre fiammelle corrono al centro
			G.after(1.3, function()
				st.scrape = 0
				for i = 1, 3 do
					local fl = piles[i].f
					if fl and fl.Parent then
						S.fly(fl, fl.Position, P + UP * 1, 0.35, 1.5)
					end
				end
			end, "acciarino unione")
			G.after(1.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FIAMMATA!", c = c, size = 1.4 })
				local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 2 * R * 0.6, 2 * R * 0.6), color = c, neon = true, transp = 0.25, life = 1 })
				S.anim(0.6, function(a)
					if col.Parent then
						local h = 1 + 11 * S.ease.out(a)
						col.Size = Vector3.new(h, 2 * R * 0.6 * (1 - a * 0.4), 2 * R * 0.6 * (1 - a * 0.4))
						col.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						col.Transparency = 0.25 + 0.6 * a
					end
				end)
				S.fx("blast", { c = c, pos = P + UP, r = R })
				S.hit(u, P, R, 7 * k, { knock = 10, up = 8, burn = 2, fx = item.fx, bag = bag })
				for i = 1, 3 do
					if piles[i].f and piles[i].f.Parent then
						S.fade(piles[i].f, 0.3)
					end
				end
			end, "acciarino fiammata")
		end, "acciarino")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			strike(ps, item)
		end,
	}
end
