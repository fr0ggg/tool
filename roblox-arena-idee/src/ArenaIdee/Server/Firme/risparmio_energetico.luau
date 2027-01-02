-- RISPARMIO ENERGETICO (stella O, buff): prendi meta' danno e ti ricarichi come sempre. In piu' attorno al
-- nemico si accendono tre LAMPIONCINI spreconi che lo illuminano (il cerchio e' l'avviso). Accanto a te una
-- pila gialla sbuffa "TROPPO CONSUMO!" e le lampadine si svitano una alla volta: girano, fanno "PLINK!" con
-- una scintilla e volano dentro di te come energia (ti curano). Alla fine sopra il nemico arriva un
-- INTERRUTTORE gigante: "SPEGNI TUTTO!", la levetta scatta e la placca gli cade addosso, "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local PLATE = Color3.fromRGB(245, 245, 235)

	local function save(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cD = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local all = {}
		-- la pila gialla accanto a te
		local bp = G.pos(u) - side * 3 + UP * 4
		all[#all + 1] = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.8, 1.8), cf = CFrame.new(bp) * CFrame.Angles(0, 0, math.pi / 2), color = cY, life = L })
		all[#all + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.85, 1.85), cf = CFrame.new(bp - UP * 1.1) * CFrame.Angles(0, 0, math.pi / 2), color = cD, life = L })
		all[#all + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.7, 0.7), cf = CFrame.new(bp + UP * 1.7) * CFrame.Angles(0, 0, math.pi / 2), color = cD, life = L })
		S.say(bp + UP * 2.5, "TROPPO CONSUMO!", cY, 0.9)
		-- i tre lampioncini
		local bulbs, tops = {}, {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3
			local base = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5
			all[#all + 1] = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.4, 0.4), cf = CFrame.new(base + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2), color = cD, mat = "Metal", life = L })
			tops[i] = base + UP * 5.6
			bulbs[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), pos = tops[i], color = cY, neon = true, life = L })
			all[#all + 1] = bulbs[i]
		end
		S.warn(P, 4.5, 1.45, c)
		for i = 1, 3 do
			local t0 = 0.4 + (i - 1) * 0.35
			G.after(t0, function()
				local b = bulbs[i]
				if not (b.Parent and u.alive) then
					return
				end
				-- si svita: gira e sale
				S.anim(0.3, function(a)
					b.CFrame = CFrame.new(tops[i] + UP * a * 1.2) * CFrame.Angles(0, a * 12, 0)
				end, function()
					if not (b.Parent and u.alive) then
						return
					end
					S.show("label", tops[i] + UP * 2, { tx = "PLINK!", c = cY, size = 0.6 })
					S.show("sparkle", tops[i], { c = cY, n = 5 })
					S.hit(u, P, 4.5, 3 * k, { knock = 2, fx = item.fx, bag = bag })
					S.fly(b, b.Position, G.pos(u) + UP * 2, 0.35, 3, function()
						S.remove(b)
						if u.alive then
							G.heal(u, 4 * k, u)
							S.fx("heal", { amt = math.floor(4 * k), pos = G.pos(u) })
						end
					end)
				end)
			end, "risparmio svita")
		end
		-- l'interruttore: la placca sta in piedi dietro al nemico e cade verso di te
		local H = P + d * 3.5
		local hinge = CFrame.lookAt(H, H - d)
		local plate = S.part({ size = Vector3.new(5, 7, 0.6), color = PLATE, transp = 1, life = L })
		local lever = S.part({ size = Vector3.new(1.2, 2.4, 0.8), color = cD, transp = 1, life = L })
		all[#all + 1] = plate
		all[#all + 1] = lever
		local st = { fall = 0, lev = 0.5 }
		S.loop(function()
			if not plate.Parent then
				return false
			end
			local cf = hinge * CFrame.Angles(-st.fall * math.pi / 2, 0, 0) * CFrame.new(0, 3.5, 0)
			plate.CFrame = cf
			lever.CFrame = cf * CFrame.new(0, 0, -0.6) * CFrame.Angles(st.lev, 0, 0)
			return u.alive
		end, L)
		S.seq({
			{ 1.3, function()
				plate.Transparency = 0
				lever.Transparency = 0
				S.show("label", P + UP * 10, { tx = "SPEGNI TUTTO!", c = cY, size = 1.1 })
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 1.65, function()
				S.say(lever, "CLIC", cD, 0.5)
				S.anim(0.15, function(a)
					st.lev = 0.5 - a
				end)
			end },
			{ 1.85, function()
				S.anim(0.3, function(a)
					st.fall = a * a
				end)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "CLAC!", c = PLATE, size = 1.3 })
				S.shake(P, 0.5)
				local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("tint", list[i].u, { c = cD, dur = 1 })
				end
			end },
			{ 2.7, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.4)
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
			G.after(0.15, function()
				save(ps, item)
			end, "risparmio_energetico")
		end,
	}
end
