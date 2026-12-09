-- BICCHIERI MUSICALI (stella P, aura): la nota acuta che stordisce chi ti sta vicino resta. In piu' davanti
-- al nemico si posa un BICCHIERE gigante mezzo pieno d'acqua e arriva un ditone: lo intinge, "PLIC!", e
-- comincia a girare sul bordo, prima piano e poi sempre piu' veloce, "uuuUUUIIII..." (il cerchio e'
-- l'avviso). L'acqua dentro si mette a ballare e le goccioline saltano sempre piu' in alto, finche' alla nota
-- piu' alta, "IIIIIN!", l'acqua spicca un balzo fuori dal bicchiere e gli fa la doccia: "SPLAAASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 245)
	local WATER = Color3.fromRGB(80, 170, 240)
	local SKIN = Color3.fromRGB(240, 195, 160)
	local ND = 5

	local function sing(ps, item)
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
		local cG = item.colors[1] or GLASS
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Q = P - d * 5.5
		local L = 3.3
		local vert = CFrame.Angles(0, 0, math.pi / 2)
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(6, 5, 5), color = cG, mat = "Glass", transp = 0.65, life = L, cf = CFrame.new(Q + UP * 3) * vert })
		local foot = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.4, 5.4), color = cG, mat = "Glass", transp = 0.4, life = L, cf = CFrame.new(Q + UP * 0.15) * vert })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(3, 4.6, 4.6), color = cW, transp = 0.3, life = L, cf = CFrame.new(Q + UP * 1.8) * vert })
		local finger = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1, 1), color = SKIN, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SKIN, life = L })
		local drops = {}
		for i = 1, ND do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cW, transp = 0.2, life = L })
		end
		local st = { th = 0, w = 0, jump = 0, fy = 9, level = 1 }
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			st.th = st.th + st.w * dt
			local rim = Q + UP * 6.1 + Vector3.new(math.cos(st.th), 0, math.sin(st.th)) * 2.4
			local tp = rim + UP * (st.fy - 6.1 > 0 and (st.fy - 6.1) or 0)
			tip.CFrame = CFrame.new(tp)
			local out = Vector3.new(math.cos(st.th), 0, math.sin(st.th))
			local top = tp + UP * 2.6 + out * 1.4
			finger.CFrame = CFrame.lookAt((tp + top) / 2, top) * CFrame.Angles(0, math.pi / 2, 0)
			local surf = Q + UP * (0.3 + 3 * st.level)
			for i = 1, ND do
				local a = i / ND * math.pi * 2 + t
				local hop = math.abs(math.sin(t * (9 + i * 2) + i)) * st.jump
				drops[i].CFrame = CFrame.new(surf + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.3 + UP * hop)
				drops[i].Transparency = st.level > 0.1 and 0.2 or 1
			end
			return u.alive
		end, L)
		S.fx("spawn", { c = cG, pos = Q, r = 3 })
		S.say(Q + UP * 10, "UN DITO BAGNATO...", cW, 0.8)
		-- il dito scende e si bagna, poi gira sul bordo sempre piu' veloce
		local fy0 = 9
		S.anim(0.3, function(a)
			st.fy = fy0 - 6 * a
		end, function()
			S.show("label", Q + UP * 8, { tx = "PLIC!", c = cW, size = 0.8 })
			st.fy = 6.1
		end)
		G.after(0.35, function()
			if not u.alive then
				return
			end
			S.show("meter", Q + UP * 10, { tx = "NOTA", c = c, dur = 1.4 })
			S.say(glass, "uuuUUUIIII...", c, 1.3)
			S.anim(1.4, function(a)
				st.w = 4 + 20 * a
				st.jump = 2.5 * a * a
			end)
		end, "bicchieri giro")
		G.after(1.1, function()
			S.warn(P, 5, 0.85, c)
		end, "bicchieri avviso")
		-- l'acqua salta fuori e fa la doccia al nemico
		G.after(1.8, function()
			if not u.alive then
				return
			end
			S.show("label", Q + UP * 9, { tx = "IIIIIN!", c = cG, size = 1.1 })
			st.w = 2
			st.jump = 0
			S.anim(0.25, function(a)
				st.level = 1 - a
				water.Size = Vector3.new(3 * (1 - a) + 0.05, 4.6, 4.6)
				water.CFrame = CFrame.new(Q + UP * (0.3 + 1.5 * (1 - a))) * vert
			end)
			for i = 1, 3 do
				local blob = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cW, transp = 0.25, life = 1.2 })
				S.fly(blob, Q + UP * 6, P + UP * (1.5 + i * 0.6) + Vector3.new((i - 2) * 0.8, 0, 0), 0.3, 5)
			end
		end, "bicchieri salto")
		G.after(2.1, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = cW, size = 1.4 })
			S.show("props", P + UP * 2, { c = cW, mode = "ball", n = 8 })
			S.show("ring", P + UP * 1, { c = cW, n = 2 })
			S.hit(u, P, 5, 8 * k, { knock = 22, stun = 0.9, fx = item.fx, bag = bag })
		end, "bicchieri splash")
		G.after(3, function()
			S.fade(glass, 0.3)
			S.fade(foot, 0.3)
			S.fade(water, 0.3)
			S.fade(finger, 0.3)
			S.fade(tip, 0.3)
			for i = 1, ND do
				S.fade(drops[i], 0.3)
			end
		end, "bicchieri via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				sing(ps, item)
			end, "bicchieri")
		end,
	}
end
