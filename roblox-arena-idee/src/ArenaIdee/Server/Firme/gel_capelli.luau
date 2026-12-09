-- GEL PER CAPELLI (stella S, buff): i capelli a punta aerodinamici che ti fanno correre come un razzo restano.
-- In piu' accanto a te si svita il barattolo, "POP!", una cucchiaiata di gel ti vola in testa e ti modella una
-- CRESTA a tre punte lucidissima: "EXTRA FORTE!". Parte il conto alla rovescia e la punta centrale si stacca
-- come una freccetta di gel, vola ad arco sul nemico (il cerchio avvisa) e "SPLOTCH!": lo lascia incollato in
-- una pozza appiccicosa. Il gel si indurisce, "FISSATO!"... e "CRACK!", si spacca e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GEL = Color3.fromRGB(90, 190, 255)
	local JAR = Color3.fromRGB(30, 80, 200)

	local function crest(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GEL
		local cJ = item.colors[2] or JAR
		local c = G.fxColor(item.fx, cG)
		local L = 3.6
		local O = G.pos(u)
		local d0 = S.dir(u)
		local side = Vector3.new(-d0.Z, 0, d0.X)
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.6, 1.6), color = cJ, transp = 0.2, mat = "Glass", life = 1.6, cf = CFrame.new(S.ground(O + side * 2.5) + UP * 0.7) * CFrame.Angles(0, 0, math.pi / 2) })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = cG, life = 1.6, cf = jar.CFrame * CFrame.new(0.85, 0, 0) })
		local spikes = {}
		for i = 1, 3 do
			spikes[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.1, 0.1), color = cG, mat = "Glass", transp = 0.15, life = L })
		end
		-- g = quanto e' cresciuta la cresta, gone = la punta centrale e' partita
		local st = { g = 0, gone = false }
		S.loop(function(dt, t)
			if not (spikes[1].Parent and u.alive and u.root) then
				return false
			end
			local top = u.root.CFrame * CFrame.new(0, 2.6, 0)
			for i = 1, 3 do
				if not (i == 2 and st.gone) then
					local big = (i == 2) and 1.4 or 1
					local h = math.max(0.1, 1.6 * st.g * big)
					spikes[i].Size = Vector3.new(0.45, h, math.max(0.1, 1.1 * st.g))
					spikes[i].CFrame = top * CFrame.new(0, h / 2, (i - 2) * 0.55) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(math.sin(t * 6 + i) * 0.04, 0, 0)
				end
			end
			return true
		end, L)
		S.anim(0.2, function(a)
			lid.CFrame = jar.CFrame * CFrame.new(0.85 + a * 2, 0, a * 0.8) * CFrame.Angles(a * 2, 0, 0)
		end)
		S.show("label", jar.Position + UP * 3, { tx = "POP!", c = cG, size = 0.7 })
		local blob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, mat = "Glass", transp = 0.2, life = 0.6 })
		S.fly(blob, jar.Position + UP, G.pos(u) + UP * 3, 0.4, 3)
		G.after(0.4, function()
			if not u.alive then
				return
			end
			S.anim(0.35, function(a)
				st.g = S.ease.back(a)
			end)
			S.say(u.model, "EXTRA FORTE!", cG, 0.7)
			S.show("sparkle", u, { c = cG, n = 6 })
		end, "gel cresta")
		local P
		G.after(0.85, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			if not e then
				return
			end
			P = S.ground(G.pos(e))
			S.show("count", u, { n = 3, tx = "VIA!", c = cG })
			S.warn(P, 4, 1.15, c)
		end, "gel mira")
		G.after(1.5, function()
			if not (u.alive and P and u.root) then
				return
			end
			st.gone = true
			local from = spikes[2].Position
			S.fly(spikes[2], from, P + UP * 0.6, 0.5, 6, nil, 1)
			S.show("label", from + UP * 2, { tx = "FIUUU!", c = cG, size = 0.8 })
		end, "gel lancio")
		local pool
		G.after(2.0, function()
			if not (u.alive and P) then
				return
			end
			if spikes[2].Parent then
				spikes[2]:Destroy()
			end
			pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = cG, mat = "Glass", transp = 0.25, life = 1.6, cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
			S.show("label", P + UP * 6, { tx = "SPLOTCH!", c = c, size = 1.2 })
			S.show("props", P + UP, { c = cG, n = 8, mode = "ball" })
			local n, list = S.hit(u, P, 4, 8 * k, { knock = 4, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.2, 1, u)
			end
			S.warn(P, 4, 0.75, c)
		end, "gel splotch")
		G.after(2.35, function()
			if pool and pool.Parent then
				pool.Color = Color3.fromRGB(200, 235, 255)
				pool.Material = Enum.Material.Ice
				S.say(P + UP * 4, "FISSATO!", cJ, 0.6)
			end
		end, "gel indurito")
		G.after(2.75, function()
			if not (u.alive and P) then
				return
			end
			S.show("label", P + UP * 6, { tx = "CRACK!", c = cJ, size = 1.3 })
			S.show("props", P + UP, { c = Color3.fromRGB(200, 235, 255), c2 = cG, n = 12, mode = "wedge" })
			S.hit(u, P, 4, 5 * k, { knock = 10, up = 20, fx = item.fx, bag = bag })
			if pool and pool.Parent then
				S.fade(pool, 0.3)
			end
		end, "gel crack")
		G.after(3.2, function()
			for i = 1, 3 do
				if spikes[i].Parent then
					S.fade(spikes[i], 0.3)
				end
			end
		end, "gel fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				crest(ps, item)
			end, "gel_capelli")
		end,
	}
end
