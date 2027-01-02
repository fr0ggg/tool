-- FOCACCIA (stella J, shield): la focaccia unta che fa scivolare indietro i colpi resta. In piu' davanti
-- a te si stende una focaccia gigante fino al nemico e arriva una MANONA infarinata a fare le fossette:
-- "TIC! TIC! TIC!", un passo alla volta verso di lui (ogni dito si annuncia col suo cerchietto). L'ultima
-- fossetta e' proprio sul nemico, con tutte e tre le dita: "TAC!". Poi un filo d'olio d'oro: "SCIVOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(235, 195, 120)
	local HAND = Color3.fromRGB(245, 235, 220)
	local OIL = Color3.fromRGB(240, 200, 60)
	local DIMPLE = Color3.fromRGB(190, 140, 70)

	local function fossette(ps, item)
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
		local cD = item.colors[1] or DOUGH
		local cO = G.fxColor(item.fx, item.colors[2] or OIL)
		local P = S.ground(G.pos(e))
		local start = S.ground(G.pos(u))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local dist = math.max(6, (P - start).Magnitude)
		local A = start + d * 2
		local len = dist + 2
		local L = 3.4
		local slab = S.part({ size = Vector3.new(7, 0.5, len), cf = S.face(A + d * (len / 2) + UP * 0.25, d), color = cD, mat = "Sand", life = L })
		local palm = S.part({ size = Vector3.new(3.2, 1, 3), color = HAND, mat = "Fabric", life = L })
		local fingers = {}
		for i = 1, 3 do
			fingers[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.8, 0.8), color = HAND, mat = "Fabric", life = L })
		end
		local st = { pos = A, h = 6, spread = 0 }
		local right = Vector3.new(-d.Z, 0, d.X)
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			local base = S.face(st.pos + UP * (st.h + 2.6), d)
			palm.CFrame = base * CFrame.new(0, 1.3, 0.8)
			for i = 1, 3 do
				local x = (i - 2) * (0.95 + st.spread)
				fingers[i].CFrame = base * CFrame.new(x, 0, -0.4) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.say(palm, "FOSSETTE!", cD, 0.7)
		-- una fossetta: cerchietto, la mano si sposta, preme e torna su
		local function poke(T, r, dmg, opts, word, big)
			local from = st.pos
			S.anim(0.25, function(a)
				st.pos = from:Lerp(T, S.ease.out(a))
			end)
			G.after(0.33, function()
				if not palm.Parent then
					return
				end
				st.spread = big and 0.8 or 0
				S.anim(0.1, function(a)
					st.h = 6 - 5.6 * a
				end, function()
					S.show("label", T + UP * 4, { tx = word, c = cD, size = big and 1.3 or 0.8 })
					for i = 1, (big and 3 or 1) do
						local off = big and right * ((i - 2) * 1.8) or Vector3.new()
						S.part({ shape = "Cylinder", size = Vector3.new(0.05, 1.2, 1.2), cf = CFrame.new(T + off + UP * 0.52) * CFrame.Angles(0, 0, math.pi / 2), color = DIMPLE, life = L - 0.6 })
					end
					if u.alive then
						S.hit(u, T, r, dmg * k, opts)
					end
					S.anim(0.2, function(a)
						st.h = 0.4 + 5.6 * S.ease.out(a)
					end)
				end)
			end, "focaccia dito")
		end
		local steps = { 0.25, 0.5, 0.75 }
		local seq = {}
		for i = 1, 3 do
			local T = A + d * (dist - 2) * steps[i]
			seq[#seq + 1] = { 0.2 + (i - 1) * 0.45, function()
				S.warn(T, 2.4, 0.6, cD)
				G.after(0.2, function()
					poke(T, 2.4, 3, { knock = 3, stun = 0.2, fx = item.fx, bag = bag }, "TIC!")
				end, "focaccia passo")
			end }
		end
		seq[#seq + 1] = { 1.55, function()
			if not (u.alive and e.alive) then
				return
			end
			local T = S.ground(G.pos(e))
			S.warn(T, 4, 0.75, cO)
			S.say(palm, "E L'ULTIMA...", cD, 0.6)
			G.after(0.32, function()
				poke(T, 4, 8, { knock = 6, stun = 0.4, fx = item.fx, bag = bag }, "TAC!", true)
			end, "focaccia finale")
			G.after(0.7, function()
				S.warn(T, 4, 0.6, cO)
			end, "focaccia avviso olio")
			G.after(1.3, function()
				if not u.alive then
					return
				end
				S.show("label", T + UP * 6, { tx = "SCIVOLA!", c = cO, size = 1.1 })
				S.show("sparkle", T + UP * 2, { c = cO, n = 10 })
				S.part({ shape = "Cylinder", size = Vector3.new(0.06, 7, 7), cf = CFrame.new(T + UP * 0.56) * CFrame.Angles(0, 0, math.pi / 2), color = cO, mat = "Glass", transp = 0.35, life = 1 })
				S.hit(u, T, 4, 3 * k, { knock = 26, slow = 2, fx = item.fx, bag = bag })
			end, "focaccia olio")
		end }
		seq[#seq + 1] = { 3.0, function()
			S.fade(slab, 0.4)
			S.fade(palm, 0.3)
			for i = 1, 3 do
				S.fade(fingers[i], 0.3)
			end
		end }
		S.seq(seq)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			fossette(ps, item)
		end,
	}
end
