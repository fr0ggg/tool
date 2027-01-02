-- CUGINO (stella T, summon): i cugini arrivano tutti insieme e ti danno una mano, come sempre. Ogni tanto il
-- piu' grande srotola una MAPPA DEL TESORO: "C'E' UNA X!". Sotto il nemico si disegna una grossa X rossa
-- (l'avviso) e tutti i cugini ci corrono attorno a scavare con le palette: la sabbia schizza, "SCAVA! SCAVA!".
-- "TROVATO!": dal buco salta su un forziere che si spalanca e spara in aria una fontana di BIGLIE colorate che
-- sbalzano il nemico e rotolano dappertutto. "LO DIVIDIAMO IN PARTI UGUALI!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 215, 160)
	local RED = Color3.fromRGB(220, 40, 40)
	local SAND = Color3.fromRGB(225, 195, 120)
	local WOOD = Color3.fromRGB(130, 80, 40)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local MARBLES = { Color3.fromRGB(80, 160, 255), Color3.fromRGB(255, 90, 160), Color3.fromRGB(120, 230, 90), Color3.fromRGB(255, 220, 60) }

	local function hunt(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.cugBusy or 0) then
			return false
		end
		rec.cugBusy = G.now() + 6
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[1] or Color3.fromRGB(255, 150, 40)
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(t))
		local crew = {}
		for i = 1, #rec.units do
			local cu = rec.units[i]
			if cu.alive and #crew < 3 then
				crew[#crew + 1] = cu
			end
		end
		-- la mappa sopra il cugino che l'ha trovata
		local map = S.part({ size = Vector3.new(0.3, 0.1, 2.2), color = PAPER, mat = "Fabric", life = 1.2 })
		S.anim(1.1, function(a)
			if map.Parent and me.alive then
				map.Size = Vector3.new(0.3 + 2.7 * math.min(1, a * 4), 0.1, 2.2)
				map.CFrame = CFrame.new(me.pos + UP * 6) * CFrame.Angles(0.6, 0, 0)
			end
		end)
		S.say(me.model, "C'E' UNA X!", cO, 0.9)
		-- la X rossa sotto il nemico: e' l'avviso
		local x1 = S.part({ size = Vector3.new(7, 0.15, 1), color = c, neon = true, life = 2.4, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, math.pi / 4, 0) })
		local x2 = S.part({ size = Vector3.new(7, 0.15, 1), color = c, neon = true, life = 2.4, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, -math.pi / 4, 0) })
		S.warn(P, 4, 1.25, c)
		-- tutti i cugini corrono attorno alla X
		local spots = {}
		for i = 1, #crew do
			local cu = crew[i]
			local a = (i - 1) * math.pi * 2 / #crew
			spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5)
			S.hold(cu, 2.8)
			local from = cu.pos
			S.anim(0.35, function(e)
				if cu.alive then
					cu.pos = from:Lerp(spots[i], e)
					cu.facing = G.flatDir(spots[i], P)
				end
			end)
		end
		local function dig()
			for i = 1, #spots do
				S.show("props", spots[i] + UP, { c = SAND, c2 = WOOD, n = 4, mode = "ball", size = 0.4 })
			end
		end
		S.seq({
			{ 0.6, function()
				dig()
				S.say((crew[2] or me).model, "SCAVA! SCAVA!", cO, 0.7)
			end },
			{ 0.95, function()
				dig()
				if me.alive and S.alive(rec) then
					S.hit(me, P, 4, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
				end
			end },
			{ 1.25, function()
				S.fade(x1, 0.3)
				S.fade(x2, 0.3)
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- il forziere salta fuori e si spalanca
				local base = S.part({ size = Vector3.new(2.6, 1.4, 1.7), color = WOOD, mat = "Wood", life = 2.2, cf = CFrame.new(P - UP) })
				local lid = S.part({ size = Vector3.new(2.6, 0.6, 1.7), color = GOLD, mat = "Metal", life = 2.2 })
				S.anim(0.4, function(a)
					if not base.Parent then
						return
					end
					base.CFrame = CFrame.new(P + UP * (-1 + 1.8 * S.ease.back(a)))
					lid.CFrame = base.CFrame * CFrame.new(0, 0.7, 0.85) * CFrame.Angles(-a * 1.9, 0, 0) * CFrame.new(0, 0.3, -0.85)
				end)
				S.show("label", P + UP * 7, { tx = "TROVATO!", c = GOLD, size = 1.3 })
				S.hit(me, P, 4.5, 7 * k, { knock = 14, up = 26, fx = item.fx, bag = rec })
				-- la fontana di biglie
				for i = 1, 8 do
					local a = i * math.pi / 4
					local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + (i % 3) * 1.5)) + UP * 0.4
					local m = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = MARBLES[(i % 4) + 1], mat = "Glass", life = 2, cf = CFrame.new(P + UP) })
					S.fly(m, P + UP, to, 0.6, 7)
				end
				-- le biglie per terra fanno scivolare
				G.after(0.6, function()
					if me.alive and S.alive(rec) then
						S.hit(me, P, 7, 0, { slow = 1.5, bag = rec })
					end
				end, "cugino biglie")
			end },
			{ 1.8, function()
				if me.alive then
					S.say(me.model, "LO DIVIDIAMO IN PARTI UGUALI!", cO, 0.9)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 35,
				pause = 2.5,
				fn = function(me, t)
					return hunt(me, t, rec)
				end,
			}
		end,
	}
end
