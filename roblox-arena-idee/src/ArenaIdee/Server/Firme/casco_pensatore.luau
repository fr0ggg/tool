-- CASCO PENSATORE (stella M, beam): il raggio di pensieri che confonde resta. Al primo colpo e poi ogni due
-- sopra la tua testa si gonfia un casco gigante con le antenne che fa "MMMH... CALCOLO!". Le antenne sparano
-- due cubi col numero 2 sopra il nemico: "2 + 2 = ?" (il cerchio e' l'avviso). I cubi si scontrano e
-- diventano un cubone col risultato sbagliato, "5!", che gli piomba in testa: "TONK!". "...O ERA 4?"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local RED = Color3.fromRGB(230, 50, 50)
	local IDEA = Color3.fromRGB(255, 220, 80)

	local function think(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cH = item.colors[1] or SILVER
		local cA = item.colors[2] or RED
		local c = G.fxColor(item.fx, IDEA)
		local L = 3
		local dome = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cH, mat = "Metal", life = L })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.6, 4.6), color = cA, life = L })
		local ant, tip = {}, {}
		for i = 1, 2 do
			ant[i] = S.part({ size = Vector3.new(0.2, 2.4, 0.2), color = cH, mat = "Metal", life = L })
			tip[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cA, neon = true, life = L })
		end
		local st = { wig = 1, steam = 0 }
		S.loop(function(dt, t)
			if not (dome.Parent and u.alive and u.root) then
				return false
			end
			local base = CFrame.new(u.root.Position + UP * 6.5) * (u.root.CFrame - u.root.Position)
			dome.CFrame = base
			brim.CFrame = base * CFrame.new(0, -0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				local a = sx * 0.35 + math.sin(t * 14 + i * 2) * 0.25 * st.wig
				local cf = base * CFrame.new(sx * 0.9, 1.6, 0) * CFrame.Angles(0, 0, a) * CFrame.new(0, 1.2, 0)
				ant[i].CFrame = cf
				tip[i].CFrame = cf * CFrame.new(0, 1.3, 0)
			end
			return true
		end, L)
		S.say(dome, "MMMH... CALCOLO!", c, 0.8)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local cubes = {}
		S.seq({
			{ 0.3, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				for i = 1, 2 do
					local sx = (i == 1) and -1 or 1
					local cube = S.part({ size = Vector3.new(2, 2, 2), color = c, neon = true, life = 2 })
					cubes[i] = cube
					local from = tip[i].Position
					S.fx("bolt", { c = c, from = from, to = from + UP * 2 })
					S.fly(cube, from, P + UP * 8 + side * (sx * 3.5), 0.5, 4, function()
						S.say(cube, "2", Color3.new(1, 1, 1), 1)
					end)
				end
			end },
			{ 0.9, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.show("label", P + UP * 11, { tx = "2 + 2 = ?", c = c, size = 1 })
				S.warn(P, 4, 1.05, c)
				for i = 1, 2 do
					local cube = cubes[i]
					if cube and cube.Parent then
						local a0 = cube.Position
						S.anim(0.45, function(a)
							cube.CFrame = CFrame.new(a0:Lerp(P + UP * 8, a * a)) * CFrame.Angles(a * 3, a * 4, 0)
						end)
					end
				end
			end },
			{ 1.4, function()
				for i = 1, 2 do
					S.remove(cubes[i])
				end
				S.show("flash", P + UP * 8, { c = c })
				local big = S.part({ size = Vector3.new(3.6, 3.6, 3.6), color = cA, neon = true, life = 1.2, cf = CFrame.new(P + UP * 8) })
				S.say(big, "5!", Color3.new(1, 1, 1), 0.9)
				st.wig = 3
				S.anim(0.4, function(a)
					big.CFrame = CFrame.new(P + UP * (8 + math.sin(a * math.pi * 3) * 0.4)) * CFrame.Angles(0, a * 2, math.sin(a * 20) * 0.15)
				end, function()
					S.anim(0.15, function(a)
						big.CFrame = CFrame.new(P + UP * (8 - 6.2 * a * a))
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "TONK!", c = cA, size = 1.3 })
						S.fx("thud", { pos = P, r = 3 })
						local _, list = S.hit(u, P, 4, 9 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = w })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5)
							S.show("glyphs", list[i].u.model, { tx = "?", c = c, n = 5 })
						end
						S.fade(big, 0.4)
					end)
				end)
			end },
			{ 2.3, function()
				st.wig = 0.3
				S.say(dome, "...O ERA 4?", cH, 0.7)
				S.show("smoke", dome.Position + UP * 2, { c = Color3.new(1, 1, 1), n = 4 })
				S.fade(dome, 0.4)
				S.fade(brim, 0.4)
				for i = 1, 2 do
					S.fade(ant[i], 0.4)
					S.fade(tip[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() - (w.thinkT or -10) < 4 then
				return
			end
			w.thinkT = G.now()
			think(ps, item, w)
		end,
	}
end
