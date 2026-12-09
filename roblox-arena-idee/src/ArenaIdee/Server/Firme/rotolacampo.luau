-- ROTOLACAMPO (stella K, lancio): il cespuglio secco che rotola e confonde chi travolge resta. Al primo
-- lancio e poi ogni quarto, accanto al nemico arriva rotolando un cespuglio secco che si ferma e sospira
-- "CHE SECCHEZZA...". Una nuvoletta gli fa "PLIC!" in testa e in un attimo RINVERDISCE e si riempie di
-- fiori (il cerchio verde e' l'avviso): due rami si allungano e si attorcigliano al nemico, "PRESO!".
-- Ma sono BOCCHE DI LEONE: i cinque fiori allungano il gambo fino a lui, aprono e chiudono le boccucce
-- "CIC CIC CIC!" e poi tutti insieme gli danno un pizzicotto gigante, "GNAAAM!", che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DRY = Color3.fromRGB(205, 180, 130)
	local GREEN = Color3.fromRGB(80, 175, 75)
	local CLOUD = Color3.fromRGB(150, 160, 175)
	local PETAL = { Color3.fromRGB(255, 120, 170), Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 255, 255) }

	local function bloom(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cD = item.colors[1] or DRY
		local c = G.fxColor(item.fx, GREEN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 3.5) + UP * 1.4
		local L = 3
		local bush = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cD, mat = "Grass", transp = 0.15, life = L })
		local flowers, jaws, vines, puffs = {}, {}, {}, {}
		-- st.reach = fiori allungati verso il nemico, st.chomp = boccucce che si aprono e chiudono
		local st = { vine = 0, grow = 0, reach = 0, chomp = 0 }
		S.fly(bush, B + side * 10, B, 0.45, 1.5, nil, 2)
		S.loop(function(dt, t)
			if not bush.Parent then
				return false
			end
			local s = 2.6 + 0.8 * st.grow
			if st.grow > 0 then
				bush.Size = Vector3.new(s, s, s)
				bush.Color = cD:Lerp(GREEN, st.grow)
			end
			for i = 1, #flowers do
				local a = i * 1.26 + t * 0.5
				local fs = 0.7 * st.grow
				local home = bush.Position + Vector3.new(math.cos(a), 0.4 + (i % 2) * 0.4, math.sin(a)) * (s * 0.5)
				local b = i * 1.26 + t * 2
				local near = P + UP * (2.6 + (i % 2) * 0.6) + Vector3.new(math.cos(b), 0, math.sin(b)) * 1.3
				local fp = home:Lerp(near, st.reach)
				local look = (P + UP * 2.6) - fp
				if look.Magnitude < 0.1 then
					look = -side
				end
				local cf = CFrame.lookAt(fp, fp + look)
				local open = 0.15 + 0.35 * math.abs(math.sin(t * 14 + i)) * st.chomp
				flowers[i].Size = Vector3.new(fs, fs, fs)
				flowers[i].CFrame = cf * CFrame.new(0, open * 0.5, 0)
				if jaws[i] then
					jaws[i].Size = Vector3.new(fs * 0.9, fs * 0.35, fs * 0.9)
					jaws[i].CFrame = cf * CFrame.new(0, -fs * 0.45 - open * 0.5, 0)
				end
			end
			for i = 1, #vines do
				local A = bush.Position + UP * ((i == 1) and 0.5 or -0.4)
				local Z = A:Lerp(P + UP * ((i == 1) and 2.5 or 1), st.vine)
				local seg = Z - A
				local len = math.max(0.3, seg.Magnitude)
				vines[i].Size = Vector3.new(len, 0.3, 0.3)
				vines[i].CFrame = CFrame.lookAt((A + Z) / 2, Z) * CFrame.Angles(0, math.pi / 2, math.sin(t * 8 + i) * 0.2)
			end
			return t < L
		end, L)
		S.seq({
			{ 0.45, function()
				S.say(B + UP * 3, "CHE SECCHEZZA...", cD, 0.6)
				for i = 1, 2 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.2, 1.6), color = CLOUD, life = 1,
						cf = CFrame.new(B + UP * 5 + side * ((i == 1) and 0.6 or -0.6)) })
				end
				S.warn(P, 3, 0.75, c)
			end },
			{ 0.7, function()
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = Color3.fromRGB(80, 170, 255), neon = true, life = 0.5 })
				S.fly(drop, B + UP * 4.4, B + UP * 1.2, 0.2, 0, function()
					S.remove(drop)
					S.show("label", B + UP * 4, { tx = "PLIC!", c = Color3.fromRGB(80, 170, 255), size = 0.8 })
					for i = 1, 5 do
						flowers[i] = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = PETAL[(i % 3) + 1], neon = true, life = L - 0.9 })
						jaws[i] = S.part({ size = Vector3.new(0.1, 0.1, 0.1), color = Color3.fromRGB(200, 60, 110), life = L - 0.9 })
					end
					S.anim(0.3, function(a)
						st.grow = S.ease.back(a)
					end)
					S.show("sparkle", B, { c = GREEN, n = 8 })
				end)
			end },
			{ 1.05, function()
				for i = 1, 2 do
					vines[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.3, 0.3), color = GREEN, mat = "Grass", life = L - 1.1 })
				end
				S.anim(0.2, function(a)
					st.vine = a
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PRESO!", c = GREEN, size = 1 })
				S.hit(u, P, 3, 3 * k, { stun = 0.8, fx = item.fx, bag = w })
				S.say(bush, "BOCCHE DI LEONE!", PETAL[1], 0.6)
				S.warn(P, 3.8, 0.7, PETAL[1])
				S.anim(0.4, function(a)
					st.reach = S.ease.out(a)
					st.chomp = a
				end)
				G.after(0.3, function()
					S.show("label", P + UP * 5.5, { tx = "CIC CIC CIC!", c = PETAL[1], size = 0.8 })
				end, "rotolacampo cic")
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				st.vine = 0
				st.chomp = 0
				S.show("label", P + UP * 6, { tx = "GNAAAM!", c = PETAL[1], size = 1.4 })
				S.fx("pop", { c = PETAL[1], pos = P + UP * 2.5, r = 3 })
				S.anim(0.4, function(a)
					st.reach = 1 - a
				end)
				S.hit(u, P, 3.8, 6 * k, { knock = 18, up = 6, fx = item.fx, bag = w })
				S.anim(0.6, function(a)
					st.grow = 1 - a
				end)
			end },
			{ 2.55, function()
				S.fade(bush, 0.3)
				for i = 1, #flowers do
					S.fade(flowers[i], 0.3)
					S.fade(jaws[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.fioreT or -10) < 3 then
				return
			end
			w.fioreT = G.now()
			G.after(0.15, function()
				bloom(ps, item, w)
			end, "rotolacampo")
		end,
	}
end
