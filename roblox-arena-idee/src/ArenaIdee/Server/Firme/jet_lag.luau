-- JET LAG (stella P, aura): l'onda di sonno da fuso orario resta. In piu' sopra il nemico si accendono tre
-- OROLOGI DEL FUSO, ognuno con un'ora diversa ("QUI: 9:00", "LA': 3:00", "BOH: 25:00") e le lancette che
-- girano come matte: "CHE ORE SONO?!". Dall'alto cade un enorme CUSCINO DA VIAGGIO a ciambella e gli si
-- infila al collo come un anello del luna park (il cerchio avvisa): "NANNA!". Ma il cuscino si gonfia,
-- "PFFFF...", sempre di piu', finche' "POP!": scoppia, i tre orologi suonano insieme e lui vola sveglio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(30, 40, 110)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local ZONES = { "QUI: 9:00", "LA': 3:00", "BOH: 25:00" }

	local function lag(ps, item)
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
		local cN = item.colors[1] or NIGHT
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local clocks = {}
		for i = 1, 3 do
			clocks[i] = {
				face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = WHITE, life = L }),
				rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3, 3), color = cN, life = L }),
				hand = S.part({ size = Vector3.new(0.2, 1.2, 0.1), color = Color3.fromRGB(20, 20, 20), life = L }),
				spd = 4 + i * 3, dirn = (i == 2) and -1 or 1,
			}
		end
		-- la ciambella: 7 palline ad anello aperto (a U)
		local beads = {}
		for i = 1, 7 do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cN, mat = "Fabric", life = L })
		end
		local st = { y = 16, puff = 1, ring = 0 }
		S.loop(function(dt, t)
			if not beads[1].Parent then
				return false
			end
			for i = 1, 3 do
				local cl = clocks[i]
				local cc = S.face(P + side * ((i - 2) * 3.6) + UP * (9 + st.ring * ((i % 2 == 0) and 0.4 or -0.4)), -d)
				cl.face.CFrame = cc * CFrame.Angles(0, math.pi / 2, 0)
				cl.rim.CFrame = cc * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, math.pi / 2, 0)
				cl.hand.CFrame = cc * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, 0, t * cl.spd * cl.dirn) * CFrame.new(0, 0.55, 0)
			end
			local center = P + UP * st.y
			local R = 1.5 * st.puff
			for i = 1, 7 do
				local a = math.rad(-120 + (i - 1) * 40)
				local off = d * (-math.cos(a) * R) + side * (math.sin(a) * R)
				beads[i].Size = Vector3.new(1.4, 1.4, 1.4) * st.puff
				beads[i].CFrame = CFrame.new(center + off)
			end
			return true
		end, L)
		for i = 1, 3 do
			S.say(P + side * ((i - 2) * 3.6) + UP * 11, ZONES[i], cG, 1.2)
		end
		S.say(P + UP * 6, "CHE ORE SONO?!", cG, 0.8)
		S.warn(P, 3.2, 0.9, c)
		G.after(0.35, function()
			S.anim(0.55, function(a)
				st.y = 16 - 12.6 * a * a
			end)
		end, "jetlag cuscino")
		G.after(0.9, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "NANNA!", c = cG, size = 1 })
			S.show("glyphs", P + UP * 5, { tx = "ZZZ", c = cG, mode = "rise", n = 3 })
			local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "sleep", 1.6)
			end
			S.warn(P, 4.5, 1.25, Color3.fromRGB(255, 70, 50))
			S.say(beads[4], "PFFFF...", cN, 0.9)
			S.anim(1.2, function(a)
				st.puff = 1 + 1.3 * a + math.sin(a * 25) * 0.05 * a
			end)
		end, "jetlag nanna")
		G.after(2.2, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "POP!", c = c, size = 1.4 })
			S.fx("pop", { c = cN, pos = P + UP * 3, r = 4 })
			S.show("props", P + UP * 3, { mode = "ball", c = cN, n = 8, size = 0.6 })
			S.hit(u, P, 4.5, 9 * k, { knock = 10, up = 26, fx = item.fx, bag = bag })
			for i = 1, 7 do
				beads[i].Transparency = 1
			end
			S.anim(0.4, function(a)
				st.ring = math.sin(a * 40)
			end)
			for i = 1, 3 do
				S.show("label", clocks[i].face.Position + UP * 2, { tx = "DRIN!", c = cG, size = 0.7 })
			end
		end, "jetlag pop")
		G.after(2.8, function()
			for i = 1, 3 do
				S.fade(clocks[i].face, 0.4)
				S.fade(clocks[i].rim, 0.4)
				S.fade(clocks[i].hand, 0.4)
			end
		end, "jetlag via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				lag(ps, item)
			end, "jet_lag")
		end,
	}
end
