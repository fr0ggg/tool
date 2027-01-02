-- ORTO (stella S, summon): pomodori, zucche e cipolle saltano fuori e ti difendono, come sempre. In piu'
-- sotto i piedi del nemico l'orto si divide in QUATTRO AIUOLE (carote, insalata, pomodori, zucca) e il
-- contadino annuncia: "ROTAZIONE DELLE COLTURE!". Le aiuole girano a scatti come una giostra, "UN QUARTO!",
-- "MEZZO!", "TRE QUARTI!", e a ogni scatto lui barcolla (il cerchio e' l'avviso). Al giro completo e'
-- tempo di raccolto: "RACCOLTO!", tutte le verdure schizzano fuori insieme e lo lanciano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOIL = Color3.fromRGB(110, 70, 40)
	local SOIL2 = Color3.fromRGB(140, 95, 55)
	local LEAF = Color3.fromRGB(80, 170, 60)
	local CROPS = {
		{ c = Color3.fromRGB(255, 140, 40), s = 0.9 },  -- carota
		{ c = Color3.fromRGB(140, 220, 90), s = 1.4 },  -- insalata
		{ c = Color3.fromRGB(225, 40, 35), s = 1.1 },   -- pomodoro
		{ c = Color3.fromRGB(240, 150, 30), s = 1.7 },  -- zucca
	}
	local CALLS = { "UN QUARTO!", "MEZZO!", "TRE QUARTI!" }

	local function rotate(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CROPS[3].c)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local L = 3.6
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8.6, 8.6), color = SOIL, mat = "Ground", life = L, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		local plots, crops, tops = {}, {}, {}
		for i = 1, 4 do
			plots[i] = S.part({ size = Vector3.new(3.6, 0.35, 3.6), color = (i % 2 == 0) and SOIL2 or SOIL, mat = "Ground", life = L })
			local s = CROPS[i].s
			crops[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = CROPS[i].c, life = L })
			tops[i] = S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = LEAF, life = L })
		end
		local st = { rot = 0, y = -0.6, pop = 0, wob = 0 }
		S.loop(function(dt, t)
			if not ring.Parent then
				return false
			end
			for i = 1, 4 do
				local w = math.sin(t * 30 + i) * 0.08 * st.wob
				local cf = CFrame.new(P + UP * (0.2 + st.y)) * CFrame.Angles(w, st.rot + (i - 1) * math.pi / 2, 0) * CFrame.new(1.95, 0, 1.95)
				plots[i].CFrame = cf
				local h = CROPS[i].s * 0.5 + 0.2 + st.pop * (5 + i)
				crops[i].CFrame = cf * CFrame.new(0, h, 0) * CFrame.Angles(st.pop * 6, 0, 0)
				tops[i].CFrame = cf * CFrame.new(0, h + CROPS[i].s * 0.5 + 0.3, 0)
			end
			-- la scena dura L secondi anche se le verdure cadono prima
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -0.6 * (1 - a)
		end)
		S.say(P + UP * 6, "ROTAZIONE DELLE COLTURE!", LEAF, 0.9)
		S.warn(P, 4.2, 1.6, c)
		for j = 1, 3 do
			G.after(0.35 + j * 0.4, function()
				if not (u.alive and ring.Parent) then
					return
				end
				local r0 = st.rot
				st.wob = 1
				S.anim(0.22, function(a)
					st.rot = r0 + (math.pi / 2) * S.ease.back(a)
				end, function()
					st.wob = 0
				end)
				S.show("label", P + UP * 5, { tx = CALLS[j], c = CROPS[j].c, size = 0.8 + j * 0.1 })
				S.shake(P, 0.2)
				S.hit(u, P, 4.2, 3 * k, { knock = 6, fx = item.fx, bag = rec })
			end, "orto scatto")
		end
		G.after(1.5, function()
			S.warn(P, 4.4, 0.6, c)
		end, "orto avviso")
		G.after(2.1, function()
			if not (u.alive and ring.Parent) then
				return
			end
			S.show("label", P + UP * 6, { tx = "RACCOLTO!", c = LEAF, size = 1.3 })
			S.show("confetti", P + UP * 2, { c = CROPS[3].c, c2 = LEAF, n = 14 })
			S.fx("uproot", { pos = P, r = 4 })
			local first = rec.units and rec.units[1]
			if first and first.alive and first.model then
				S.say(first.model, "VERDURA FRESCA!", LEAF, 0.8)
			end
			S.hit(u, P, 4.4, 9 * k, { knock = 10, up = 22, fx = item.fx, bag = rec })
			S.anim(0.5, function(a)
				st.pop = S.ease.out(a)
			end, function()
				for i = 1, 4 do
					S.fade(crops[i], 0.2)
					S.fade(tops[i], 0.2)
				end
			end)
		end, "orto raccolto")
		G.after(2.6, function()
			S.fade(ring, 0.3)
			for i = 1, 4 do
				S.fade(plots[i], 0.3)
			end
		end, "orto fine")
	end

	return {
		onSpawn = function(rec)
			G.after(0.25, function()
				rotate(rec)
			end, "orto")
		end,
	}
end
