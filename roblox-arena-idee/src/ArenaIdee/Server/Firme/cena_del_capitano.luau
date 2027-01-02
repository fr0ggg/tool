-- CENA DEL CAPITANO (stella T, buff): la gran cena di gala che ti fa diventare enorme resta. In piu' accanto
-- al nemico compare la lunga TAVOLA del capitano, apparecchiata con tre piatti col coperchio a cupola, e
-- suona la campanella: "DIN DIN! A TAVOLA!". Ma la nave beccheggia: "CHE ONDE!", la tavola dondola sulla sua
-- gamba e i piatti scivolano avanti e indietro tintinnando. All'ultima onda si inclina tutta verso il nemico
-- (il cerchio e' l'avviso) e i piatti gli scivolano addosso uno dopo l'altro, "SCIUUU!"; l'ultimo si
-- scoperchia con un "TA-DA!" e una fontana di coriandoli e stelle filanti da gala lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(250, 250, 245)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local WOOD = Color3.fromRGB(110, 70, 40)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local HALF = 4.5

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or CLOTH
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		-- la tavola sta fra te e il nemico: la sua punta arriva a 3 passi da lui
		local T = S.ground(P - d * (HALF + 3))
		local Q = T + UP * 2.4
		local L = 3
		local leg = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.8, 0.8), color = WOOD, mat = "Wood", life = L, cf = CFrame.new(T + UP * 1.2) * ROT })
		local top = S.part({ size = Vector3.new(3, 0.35, HALF * 2), color = cW, mat = "Fabric", life = L })
		local dishes = {}
		local base = { -3, 0, 3 }
		for i = 1, 3 do
			dishes[i] = {
				s = base[i],
				plate = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = Color3.new(1, 1, 1), life = L }),
				dome = S.part({ shape = "Ball", size = Vector3.new(1.3, 1, 1.3), color = cG, mat = "Metal", life = L }),
				free = false,
			}
		end
		-- tilt = beccheggio della tavola (negativo = punta verso il nemico), rock = dondolio delle onde
		local st = { tilt = 0, rock = 0, grow = 0 }
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local tl = st.tilt + math.sin(t * 6) * 0.2 * st.rock
			local cf = S.face(Q - UP * (1 - st.grow) * 2.4, d) * CFrame.Angles(tl, 0, 0)
			top.CFrame = cf
			for i = 1, 3 do
				local q = dishes[i]
				if not q.free then
					-- i piatti scivolano verso la parte piu' bassa, ognuno col suo ritardo
					local want = math.clamp(base[i] - tl * 9, -HALF + 0.8, HALF - 0.8)
					q.s = q.s + (want - q.s) * math.min(1, dt * (4 + i))
					local pcf = cf * CFrame.new(0, 0.25, -q.s)
					q.plate.CFrame = pcf * ROT
					q.dome.CFrame = pcf * CFrame.new(0, 0.4, 0)
				end
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(Q + UP * 3, "DIN DIN! A TAVOLA!", cG, 0.6)
		local function slide(i, dmg, last)
			local q = dishes[i]
			q.free = true
			local from = q.plate.Position
			local to = P + UP * 0.6
			S.fly(q.plate, from, to, 0.25, 0.6)
			S.fly(q.dome, from + UP * 0.4, to + UP * 0.4, 0.25, 0.6, function()
				if not u.alive then
					return
				end
				if last then
					S.fly(q.dome, to + UP * 0.4, to + UP * 6 - d * 2, 0.4, 1, function()
						S.fade(q.dome, 0.2)
					end, 2)
					S.show("label", P + UP * 6, { tx = "TA-DA!", c = cG, size = 1.4 })
					S.show("confetti", P + UP * 2, { c = cG, c2 = Color3.fromRGB(255, 90, 160), n = 30 })
					S.show("firework", P + UP, { c = cG, n = 3 })
					S.hit(u, P, 4, dmg * k, { knock = 20, up = 14, fx = item.fx, bag = bag })
				else
					S.show("label", P + UP * 5, { tx = "SCIUUU!", c = cW, size = 0.9 })
					S.fx("pop", { c = cG, pos = to, r = 2 })
					S.hit(u, P, 3.5, dmg * k, { knock = 6, fx = item.fx, bag = bag })
				end
			end)
		end
		S.seq({
			{ 0.4, function()
				st.rock = 1
				S.say(P + UP * 6, "CHE ONDE!", Color3.fromRGB(90, 160, 230), 0.7)
				S.show("glyphs", Q + UP * 2, { tx = "~", c = Color3.fromRGB(90, 160, 230), n = 5, mode = "rise" })
			end },
			{ 0.9, function()
				S.warn(P, 4, 1.4, c)
			end },
			{ 1.25, function()
				st.rock = 0
				S.anim(0.2, function(a)
					st.tilt = -0.35 * a
				end)
			end },
			{ 1.45, function()
				slide(3, 4, false)
			end },
			{ 1.7, function()
				slide(2, 4, false)
			end },
			{ 1.95, function()
				slide(1, 8, true)
			end },
			{ 2.5, function()
				S.fade(top, 0.3)
				S.fade(leg, 0.3)
				for i = 1, 3 do
					if dishes[i].plate.Parent then
						S.fade(dishes[i].plate, 0.3)
					end
				end
				S.fade(dishes[2].dome, 0.3)
				S.fade(dishes[3].dome, 0.3)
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
				go(ps, item)
			end, "cena_del_capitano")
		end,
	}
end
