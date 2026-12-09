-- BIBIMBAP (stella T, buff): mescoli la ciotola di pietra e diventi duro come lei, come sempre. In piu' attorno
-- al nemico sale dal terreno una CIOTOLA DI PIETRA gigante con riso, verdure a spicchi colorati e l'uovo in
-- mezzo: "CIOTOLA SERVITA!". Un cucchiaione gira e rigira, "MESCOLA, MESCOLA!", e le verdure gli turbinano
-- attorno (il cerchio e' l'avviso) finche' gli gira la testa. Poi il cucchiaio batte sul bordo, "TOC!", e la
-- pietra suona come una campana: "DOOONG!", l'onda lo fa saltare fuori dalla ciotola. "TUTTO MISTO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(70, 68, 72)
	local RICE = Color3.fromRGB(250, 248, 238)
	local TOPS = {
		Color3.fromRGB(245, 140, 40),
		Color3.fromRGB(60, 150, 60),
		Color3.fromRGB(140, 95, 60),
		Color3.fromRGB(245, 225, 110),
		Color3.fromRGB(215, 50, 45),
	}
	local NR, NT, R = 10, 5, 4.2

	local function go(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[1] or TOPS[1])
		local P = S.ground(G.pos(e))
		local L = 2.9
		local lk = { Q = P }
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 2, R * 2), color = STONE, mat = "Slate", life = L })
		local rice = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2 - 0.8, R * 2 - 0.8), color = RICE, life = L })
		local yolk = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.8, 1.4), color = Color3.fromRGB(255, 190, 30), life = L })
		local rim, tops = {}, {}
		for i = 1, NR do
			rim[i] = S.part({ size = Vector3.new(2.9, 2.2, 0.7), color = STONE, mat = "Slate", life = L })
		end
		for i = 1, NT do
			tops[i] = S.part({ size = Vector3.new(1.4, 0.5, 1.1), color = TOPS[i], life = L })
		end
		local spoonH = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.4, 0.4), color = Color3.fromRGB(205, 205, 210), mat = "Metal", life = L })
		local spoonB = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.5, 1.4), color = Color3.fromRGB(205, 205, 210), mat = "Metal", life = L })
		-- y = salita dalla terra, spin = giro delle verdure, tr = raggio delle verdure, ring = vibrazione del bordo
		local st = { y = -3, spin = 0, tr = 2.6, ring = 0, sp = 0, spH = 9, gone = false }
		S.loop(function(dt, tt)
			if st.gone or not base.Parent then
				return false
			end
			local C = P + UP * st.y
			base.CFrame = CFrame.new(C + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
			rice.CFrame = CFrame.new(C + UP * 0.7) * CFrame.Angles(0, 0, math.pi / 2)
			yolk.CFrame = CFrame.new(C + UP * 0.9 + Vector3.new(1.2, 0, 0))
			for i = 1, NR do
				local an = i * math.pi * 2 / NR
				local o = Vector3.new(math.cos(an), 0, math.sin(an))
				local j = math.sin(tt * 60 + i) * 0.15 * st.ring
				rim[i].CFrame = CFrame.lookAt(C + o * (R + j) + UP * 1.3, C + o * 10 + UP * 1.3) * CFrame.Angles(0.25, 0, 0)
			end
			for i = 1, NT do
				local an = i * math.pi * 2 / NT + st.spin
				local o = Vector3.new(math.cos(an), 0, math.sin(an))
				tops[i].CFrame = CFrame.lookAt(C + o * st.tr + UP * (0.95 + math.abs(math.sin(st.spin * 2 + i)) * 0.4 * math.min(1, st.spin)), C + UP * 0.95)
			end
			local sa = st.sp
			local sp = C + Vector3.new(math.cos(sa), 0, math.sin(sa)) * 2.4 + UP * st.spH
			spoonB.CFrame = CFrame.new(sp)
			spoonH.CFrame = CFrame.new(sp + UP * 3) * CFrame.Angles(0, 0, math.pi / 2 - 0.2)
			return true
		end, L)
		S.warn(P, 4, 0.75, c)
		S.anim(0.4, function(a)
			st.y = -3 * (1 - S.ease.back(a))
		end)
		S.show("label", P + UP * 8, { tx = "CIOTOLA SERVITA!", c = TOPS[1], size = 0.9 })
		S.seq({
			{ 0.1, function()
				S.say(spoonH, "MESCOLA, MESCOLA!", TOPS[2], 0.8)
				S.anim(0.2, function(a)
					st.spH = 9 - 8 * a
				end)
			end },
			{ 0.3, function()
				S.anim(0.75, function(a)
					st.sp = a * math.pi * 4
					st.spin = a * math.pi * 4
					st.tr = 2.6 - 1.0 * a
				end)
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "GIRA GIRA!", c = TOPS[4], size = 1 })
				local n, list = S.hit(u, P, 4, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "confuse", 1.2)
				end
			end },
			{ 1.05, function()
				lk.Q = P
				if e.alive and (S.ground(G.pos(e)) - P).Magnitude < 8 then
					lk.Q = S.ground(G.pos(e))
				end
				S.anim(0.2, function(a)
					st.spH = 1 + 2.5 * a
					st.sp = math.pi * 4 * (1 - a) + math.pi * 4
				end)
				S.warn(lk.Q, 4, 0.6, c)
				S.show("label", P + UP * 5, { tx = "TOC!", c = STONE, size = 0.9 })
			end },
			{ 1.25, function()
				st.ring = 1
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("ring", P + UP * 1.5, { c = c, n = 3, r = 8 })
				S.show("label", P + UP * 9, { tx = "DOOONG!", c = c, size = 1.4 })
				S.shake(P, 0.5)
				S.hit(u, lk.Q, 4, 7 * k, { knock = 10, up = 30, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				st.ring = 0
				S.show("label", P + UP * 6, { tx = "TUTTO MISTO!", c = TOPS[2], size = 0.9 })
				S.anim(0.5, function(a)
					st.y = -3.5 * a * a
					st.spH = 3.5 + 8 * a
				end)
			end },
			{ 2.45, function()
				st.gone = true
				S.remove(base)
				S.remove(rice)
				S.remove(yolk)
				S.remove(spoonH)
				S.remove(spoonB)
				for i = 1, NR do
					S.remove(rim[i])
				end
				for i = 1, NT do
					S.remove(tops[i])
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
			G.after(0.2, function()
				go(ps, item)
			end, "bibimbap")
		end,
	}
end
