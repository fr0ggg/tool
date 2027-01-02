-- SCROCCHIARE LE DITA (stella O, buff): il crac crac che ti rende piu' forte e corazzato resta. In piu' sopra
-- il nemico compaiono due MANONE con le dita intrecciate che si stirano in avanti: "CRAC!", "CRAC!",
-- "CRAAAC!" (il cerchio e' l'avviso). Poi si sciolgono e tamburellano tutte le dita per terra attorno a lui,
-- "TA-TA-TA-TA!", come un pianista che si scalda. Alla fine si chiudono a pugno: "PRONTO!", doppio colpo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 195, 160)
	local SPARK = Color3.fromRGB(255, 240, 150)

	local function crack(ps, item)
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
		local cS = item.colors[1] or SKIN
		local c = G.fxColor(item.fx, SPARK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local hands = {}
		for i = 1, 2 do
			local h = { s = (i == 1) and -1 or 1, palm = S.part({ size = Vector3.new(0.9, 3, 3), color = cS, mat = "SmoothPlastic", life = L }), fing = {} }
			for j = 1, 4 do
				h.fing[j] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.7, 0.7), color = cS, life = L })
			end
			hands[i] = h
		end
		-- h = altezza, knit = dita intrecciate (1) o sciolte (0), push = stiramento, tap = dito che batte, fist = pugno
		local st = { h = 14, knit = 1, push = 0, spread = 0, fist = 0, tap = 0 }
		S.loop(function(dt, t)
			if not hands[1].palm.Parent then
				return false
			end
			for i = 1, 2 do
				local h = hands[i]
				local x = h.s * (1.1 + st.spread * 2.6) + h.s * st.push * 0.3
				local pp = P + UP * st.h + side * x
				local cf = CFrame.lookAt(pp, pp + side * -h.s)
				h.palm.CFrame = cf
				for j = 1, 4 do
					local len = 2.6 * (1 - st.fist * 0.6)
					local y = 1.1 - (j - 1) * 0.75
					local f = h.fing[j]
					f.Size = Vector3.new(len, 0.7, 0.7)
					if st.spread > 0.5 then
						local down = (math.floor(t * 12) % 4 + 1 == j) and st.tap or 0
						f.CFrame = cf * CFrame.new(0, -1.6 - len / 2 - down * 1.2, (j - 2.5) * 0.75) * CFrame.Angles(0, 0, math.pi / 2)
					else
						local off = (i == 1) and 0 or 0.37
						f.CFrame = cf * CFrame.new(0, y - off * st.knit, -len / 2 - 0.3) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, -st.push * 0.4)
					end
				end
			end
			return u.alive
		end, L)
		S.say(u.model, "CRAC CRAC!", cS, 0.8)
		S.anim(0.35, function(a)
			st.h = 14 - 6 * S.ease.out(a)
		end)
		local words = { "CRAC!", "CRAC!", "CRAAAC!" }
		for i = 1, 3 do
			G.after(0.3 + i * 0.2, function()
				S.anim(0.12, function(a)
					st.push = math.sin(a * math.pi) * (0.6 + i * 0.3)
				end)
				S.show("label", P + UP * (11 + i * 0.5), { tx = words[i], c = c, size = 0.6 + i * 0.2 })
				S.show("sparkle", P + UP * 8, { c = c, n = 4 + i * 2 })
			end, "scrocchia crac")
		end
		S.warn(P, 4.5, 1, c)
		-- si sciolgono e tamburellano
		G.after(0.95, function()
			S.anim(0.25, function(a)
				st.knit = 1 - a
				st.spread = a
				st.h = 8 - 3.5 * a
			end)
		end, "scrocchia scioglie")
		G.after(1.15, function()
			if not u.alive then
				return
			end
			st.tap = 1
			S.show("label", P + UP * 7, { tx = "TA-TA-TA-TA!", c = cS, size = 0.9 })
			S.fx("thud", { pos = P, r = 3 })
			S.hit(u, P, 4.5, 4 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = bag })
			S.warn(P, 4, 0.8, c)
		end, "scrocchia tamburo")
		G.after(1.6, function()
			st.tap = 0
			S.anim(0.35, function(a)
				st.fist = a
				st.spread = 1 - 0.75 * a
				st.h = 4.5 + 4 * S.ease.out(a)
			end)
		end, "scrocchia pugni")
		G.after(1.95, function()
			S.anim(0.12, function(a)
				st.h = 8.5 - 6.5 * a * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PRONTO!", c = c, size = 1.3 })
				S.fx("crater", { pos = P, r = 3 })
				S.shake(P, 0.5)
				S.hit(u, P, 4, 9 * k, { knock = 30, up = 10, stun = 0.5, fx = item.fx, bag = bag })
			end)
		end, "scrocchia colpo")
		G.after(2.5, function()
			for i = 1, 2 do
				S.fade(hands[i].palm, 0.3)
				for j = 1, 4 do
					S.fade(hands[i].fing[j], 0.3)
				end
			end
		end, "scrocchia via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				crack(ps, item)
			end, "scrocchiare_dita")
		end,
	}
end
