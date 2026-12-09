-- JET LAG (stella P, aura): l'onda di sonno da fuso orario resta. In piu' sopra il nemico si accendono tre
-- OROLOGI DEL FUSO, ognuno con un'ora diversa ("QUI: 9:00", "LA': 3:00", "BOH: 25:00"), che gli girano
-- attorno alla testa come una giostra con le lancette impazzite: "CHE ORE SONO?!". A forza di guardarli gli
-- gira la testa e crolla dal sonno: "TUTTE LE ORE INSIEME...". Poi spuntano i campanelli, gli orologi
-- tremano (il cerchio avvisa) e suonano tutti e tre nello stesso istante: "DRIN-DRIN-DRIN!", un'onda che lo
-- sveglia di botto e lo spara in aria.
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
		local L = 3
		local P = S.ground(G.pos(e))
		local clocks = {}
		for i = 1, 3 do
			clocks[i] = {
				face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = WHITE, life = L }),
				rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3, 3), color = cN, life = L }),
				hand = S.part({ size = Vector3.new(0.2, 1.2, 0.1), color = Color3.fromRGB(20, 20, 20), life = L }),
				bellL = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, mat = "Metal", transp = 1, life = L }),
				bellR = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, mat = "Metal", transp = 1, life = L }),
				spd = 4 + i * 3, dirn = (i == 2) and -1 or 1,
			}
		end
		-- y = altezza della giostra, r = raggio, w = velocita', buzz = tremolio prima dello squillo
		local st = { y = 12, r = 3.6, w = 1, ang = 0, buzz = 0 }
		S.loop(function(dt, t)
			if not clocks[1].face.Parent then
				return false
			end
			st.ang = st.ang + st.w * dt
			local center = P + UP * st.y
			for i = 1, 3 do
				local cl = clocks[i]
				local a = st.ang + (i - 1) * 2.094
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local jit = Vector3.new(math.sin(t * 70 + i) * st.buzz, 0, math.cos(t * 63 + i) * st.buzz)
				local cc = CFrame.lookAt(center + out * st.r + jit, center + out * (st.r + 1) + jit)
				cl.face.CFrame = cc * CFrame.Angles(0, math.pi / 2, 0)
				cl.rim.CFrame = cc * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, math.pi / 2, 0)
				cl.hand.CFrame = cc * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, 0, t * cl.spd * cl.dirn * (1 + st.w * 0.3)) * CFrame.new(0, 0.55, 0)
				cl.bellL.CFrame = cc * CFrame.new(-0.9, 1.6, 0)
				cl.bellR.CFrame = cc * CFrame.new(0.9, 1.6, 0)
			end
			return true
		end, L)
		for i = 1, 3 do
			S.say(clocks[i].face, ZONES[i], cG, 1)
		end
		S.say(P + UP * 7, "CHE ORE SONO?!", cG, 0.8)
		S.warn(P, 3.6, 0.75, c)
		-- la giostra scende all'altezza della testa e accelera
		S.anim(0.6, function(a)
			st.y = 12 - 7.5 * S.ease.out(a)
			st.w = 1 + 6 * a
		end)
		G.after(0.75, function()
			if not u.alive then
				return
			end
			S.show("glyphs", P + UP * 5, { tx = "?!?", c = cG, mode = "orbit", n = 4 })
			S.say(P + UP * 8, "TUTTE LE ORE INSIEME...", cN, 0.8)
			local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "sleep", 1.5)
			end
			S.show("glyphs", P + UP * 6, { tx = "ZZZ", c = cG, mode = "rise", n = 3 })
			-- i campanelli spuntano e gli orologi cominciano a tremare
			for i = 1, 3 do
				clocks[i].bellL.Transparency = 0
				clocks[i].bellR.Transparency = 0
			end
			S.warn(P, 5, 1.0, Color3.fromRGB(255, 70, 50))
			S.anim(1.0, function(a)
				st.w = 7 - 6 * a
				st.r = 3.6 - 1 * a
				st.buzz = 0.25 * a
			end)
		end, "jetlag giostra")
		G.after(1.8, function()
			if not u.alive then
				return
			end
			st.buzz = 0
			S.show("label", P + UP * 9, { tx = "DRIN-DRIN-DRIN!", c = c, size = 1.4 })
			S.show("ring", P + UP * 3, { c = cG, r = 9, n = 3 })
			S.fx("nova", { c = cG, pos = P + UP * 2, r = 5 })
			S.shake(P, 0.7)
			S.hit(u, P, 5, 9 * k, { knock = 14, up = 24, fx = item.fx, bag = bag })
			S.anim(0.4, function(a)
				st.r = 2.6 + 4 * a
				st.y = 4.5 + 3 * a
			end)
		end, "jetlag drin")
		G.after(2.4, function()
			for i = 1, 3 do
				for _, p in ipairs({ clocks[i].face, clocks[i].rim, clocks[i].hand, clocks[i].bellL, clocks[i].bellR }) do
					S.fade(p, 0.4)
				end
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
