-- CAPPELLINO DA FESTA (stella L, buff): salti di gioia altissimi come sempre. In piu' sul nemico cala un
-- CAPPELLINO A CONO gigante a strisce, "FESTA A SORPRESA!", che gli si infila in testa: "PLOP!". Poi il
-- pompon tira verso il cielo e il cappello sale, sale... e l'elastico sotto il mento si allunga tutto
-- ("SI TIRAAA..."). Finche' "TWANG!": l'elastico lo fa saltare di gioia in aria e il pompon scoppia: "AUGURI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCSIA = Color3.fromRGB(240, 60, 170)
	local YEL = Color3.fromRGB(255, 220, 60)
	local SKY = Color3.fromRGB(90, 190, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function party(ps, item)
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
		local c1 = item.colors[1] or FUCSIA
		local c2 = item.colors[2] or YEL
		local c3 = item.colors[3] or SKY
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local discs = {}
		for i = 1, 4 do
			local r = 4.6 - i * 1
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.3, r, r), color = (i % 2 == 1) and c1 or c3, life = L })
		end
		local pom = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c2, life = L })
		local bands = {}
		for i = 1, 2 do
			bands[i] = S.part({ size = Vector3.new(0.18, 1, 0.18), color = Color3.fromRGB(250, 250, 250), life = L, transp = 1 })
		end
		local st = { y = 18, band = 0, chin = P + UP * 2.5 }
		S.loop(function(dt, t)
			if not pom.Parent then
				return false
			end
			local b = P + UP * st.y
			for i = 1, 4 do
				discs[i].CFrame = CFrame.new(b + UP * (0.65 + (i - 1) * 1.25)) * VERT * CFrame.Angles(t * 2, 0, 0)
			end
			pom.CFrame = CFrame.new(b + UP * 5.4)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local rim = b + side * s * 1.7
				local mid = (rim + st.chin) / 2
				local l = math.max(0.2, (rim - st.chin).Magnitude)
				bands[i].Transparency = (st.band > 0) and 0 or 1
				bands[i].Size = Vector3.new(0.18, l, 0.18)
				bands[i].CFrame = CFrame.lookAt(mid, st.chin) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			return t < L
		end, L)
		S.say(P + UP * 20, "FESTA A SORPRESA!", c1, 0.9)
		S.warn(P, 3.5, 0.7, c)
		S.anim(0.7, function(a)
			st.y = 18 - 13.5 * a * a
		end)
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				st.band = 1
				S.show("label", P + UP * 11, { tx = "PLOP!", c = c2, size = 1 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = bag })
				S.warn(P, 3.5, 1.05, c)
			end },
			{ 0.85, function()
				S.say(pom, "SI TIRAAA...", c2, 0.8)
				S.anim(0.85, function(a)
					st.y = 4.5 + 7 * S.ease.inOut(a) + math.sin(a * 40) * 0.15
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				st.band = 0
				S.show("label", P + UP * 8, { tx = "TWANG!", c = c, size = 1.4 })
				S.show("ring", P + UP * 0.5, { c = c1, r = 4 })
				S.hit(u, P, 3.5, 7 * k, { knock = 4, up = 32, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.y = 11.5 + 8 * S.ease.out(a)
				end)
			end },
			{ 2.1, function()
				S.show("label", P + UP * 22, { tx = "AUGURI!", c = c2, size = 1.3 })
				S.show("confetti", P + UP * 20, { c = c1, c2 = c3, n = 20 })
				S.fx("pop", { c = c2, pos = P + UP * 24, r = 3 })
				S.remove(pom)
				for i = 1, 4 do
					S.fade(discs[i], 0.5)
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
			party(ps, item)
		end,
	}
end
