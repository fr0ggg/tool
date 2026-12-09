-- OROLOGIO DA TASCHINO (stella Q, beam): il raggio dorato normale resta. Al primo colpo e poi ogni tre sopra
-- il nemico si apre un OROLOGIO DA TASCHINO gigante a pancia in giu' (il cerchio sotto e' l'avviso), "CLIC!".
-- "TIC!" scende di un gradino e segna 11:58, "TAC!" scende ancora, 11:59... Poi "SALTO IN AVANTI!": le
-- lancette girano come matte, "15:47?!", e l'orologio piomba giu' tutto in una volta: "DONG!". Rimbalza su
-- e dalla cassa saltano fuori le rotelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 190, 70)
	local DIAL = Color3.fromRGB(250, 248, 235)
	local INK = Color3.fromRGB(40, 35, 30)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function skip(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.taschinoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local case = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 7, 7), color = cG, mat = "Metal", life = L })
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6.2, 6.2), color = DIAL, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = cG, mat = "Metal", life = L })
		local crown = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cG, mat = "Metal", life = L })
		local hm = S.part({ size = Vector3.new(0.3, 0.1, 2.8), color = INK, life = L })
		local hh = S.part({ size = Vector3.new(0.4, 0.1, 1.8), color = INK, life = L })
		local st = { y = 18, lid = 0, m = 0, h = 0, spin = 0 }
		S.loop(function(dt)
			if not case.Parent then
				return false
			end
			st.m = st.m + st.spin * (dt or 0.03)
			st.h = st.h + st.spin * (dt or 0.03) / 12
			local F = CFrame.lookAt(P + UP * st.y, P + UP * st.y + d)
			case.CFrame = F * FLAT
			dial.CFrame = F * CFrame.new(0, -0.45, 0) * FLAT
			crown.CFrame = F * CFrame.new(0, 0, -3.9)
			lid.CFrame = F * CFrame.new(3.5, -0.5, 0) * CFrame.Angles(0, 0, st.lid) * CFrame.new(-3.5, 0, 0) * FLAT
			hm.CFrame = F * CFrame.new(0, -0.55, 0) * CFrame.Angles(0, -st.m, 0) * CFrame.new(0, 0, -1.4)
			hh.CFrame = F * CFrame.new(0, -0.58, 0) * CFrame.Angles(0, -st.h, 0) * CFrame.new(0, 0, -0.9)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = 18 - 6 * S.ease.out(a)
		end)
		local function step(t, y, word, hour)
			return { t, function()
				st.m = st.m + math.pi / 6
				S.anim(0.1, function(a)
					st.y = (y + 1.5) - 1.5 * a
				end)
				S.show("label", P + UP * (y + 3), { tx = word, c = cG, size = 0.8 })
				S.show("label", P + UP * (y + 5), { tx = hour, c = DIAL, size = 0.6 })
			end }
		end
		S.seq({
			{ 0.3, function()
				S.anim(0.25, function(a)
					st.lid = 1.9 * S.ease.back(a)
				end)
				S.show("label", P + UP * 14, { tx = "CLIC!", c = cG, size = 0.7 })
				S.warn(P, 4, 1.3, c)
			end },
			step(0.55, 10.5, "TIC!", "11:58"),
			step(0.9, 9, "TAC!", "11:59"),
			{ 1.15, function()
				st.spin = 40
				S.say(P + UP * 12, "SALTO IN AVANTI!", c, 0.6)
				S.show("sparkle", P + UP * 9, { c = cG, n = 6 })
			end },
			{ 1.4, function()
				S.show("label", P + UP * 13, { tx = "15:47?!", c = DIAL, size = 0.9 })
			end },
			{ 1.48, function()
				S.anim(0.12, function(a)
					st.y = 9 - 8.4 * a * a
				end, function()
					st.spin = 0
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "DONG!", c = cG, size = 1.3 })
					S.fx("thud", { pos = P, r = 4 })
					S.shake(P, 0.5)
					S.hit(u, P, 4, 10 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.85, function()
				S.anim(0.3, function(a)
					st.y = 0.6 + 2.5 * math.sin(a * math.pi * 0.5)
				end)
				for i = 1, 4 do
					local g = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cG, mat = "Metal", life = 1.2 })
					local ang = i * math.pi / 2 + 0.4
					local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6) + UP * 0.3
					S.fly(g, P + UP * 2, to, 0.6, 5, nil, 2)
					S.fade(g, 1)
				end
				S.say(P + UP * 6, "ORA ESATTA!", cG, 0.6)
			end },
			{ 2.55, function()
				S.fade(case, 0.3)
				S.fade(dial, 0.3)
				S.fade(lid, 0.3)
				S.fade(crown, 0.3)
				S.fade(hm, 0.3)
				S.fade(hh, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.taschinoT or 0) then
				return
			end
			G.after(0.1, function()
				skip(ps, item, w)
			end, "orologio_da_taschino")
		end,
	}
end
