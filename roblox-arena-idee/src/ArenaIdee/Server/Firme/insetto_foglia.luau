-- INSETTO FOGLIA (stella N, buff): ti travesti da foglia e nessuno ti trova piu', come sempre. In piu'
-- accanto al nemico si pianta un insetto foglia gigante, fermo fermo: "SONO SOLO UNA FOGLIA...". Come i
-- veri insetti foglia dondola avanti e indietro per sembrare mossa dal vento, "DONDOLO... DONDOLO...",
-- sempre piu' forte. Poi arriva una FOLATA (il cerchio e' l'avviso), si piega tutta e gli molla una
-- foglia-sberla, "FLAP!", in una pioggia di foglioline. Alla fine torna dritta e immobile: "...FOGLIA."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(110, 190, 80)
	local RIB = Color3.fromRGB(70, 130, 50)

	local function sway(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEAF
		local cL2 = item.colors[2] or RIB
		local c = G.fxColor(item.fx, cL)
		local L = 3.6
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P + side * 4.6
		local B = CFrame.lookAt(A, A + G.flatDir(A, P))
		local leaf = S.part({ size = Vector3.new(3.4, 3.4, 0.2), color = cL, mat = "Grass", life = L })
		local rib = S.part({ size = Vector3.new(0.18, 4.6, 0.25), color = cL2, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cL, life = L })
		local eyes, legs = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.25, 0.25, 0.25), color = Color3.fromRGB(40, 40, 40), life = L })
		end
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(1.3, 0.12, 0.12), color = cL2, life = L })
		end
		-- amp = quanto dondola, tilt = sberla verso il nemico (radianti), y = spunta da terra
		local st = { amp = 0, tilt = 0, y = -5 }
		S.loop(function(dt, t)
			if not leaf.Parent then
				return false
			end
			local rock = math.sin(t * 4) * 0.22 * st.amp
			local base = B * CFrame.new(0, st.y, 0) * CFrame.Angles(-(st.tilt + rock), 0, math.cos(t * 4) * 0.1 * st.amp)
			local lc = base * CFrame.new(0, 2.5, 0)
			leaf.CFrame = lc * CFrame.Angles(0, 0, math.pi / 4)
			rib.CFrame = lc * CFrame.new(0, 0.2, -0.12)
			local hc = base * CFrame.new(0, 5.1, -0.1)
			head.CFrame = hc
			eyes[1].CFrame = hc * CFrame.new(-0.2, 0.15, -0.3)
			eyes[2].CFrame = hc * CFrame.new(0.2, 0.15, -0.3)
			for i = 1, 4 do
				local s = (i <= 2) and -1 or 1
				local h = (i % 2 == 0) and 1.6 or 3
				legs[i].CFrame = base * CFrame.new(s * 1.4, h, -0.2) * CFrame.Angles(0, 0, s * (0.5 + math.sin(t * 8 + i) * 0.1 * st.amp))
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = -5 * (1 - S.ease.back(a))
		end)
		S.fx("uproot", { pos = A, r = 2 })
		S.say(head, "SONO SOLO UNA FOGLIA...", cL, 0.8)
		G.after(0.5, function()
			S.anim(0.8, function(a)
				st.amp = a * 1.6
			end)
			S.show("label", A + UP * 7, { tx = "DONDOLO... DONDOLO...", c = cL, size = 0.7 })
		end, "foglia dondola")
		-- la folata
		G.after(1.15, function()
			if not u.alive then
				return
			end
			S.warn(P, 3.9, 0.95, c)
			S.show("smoke", A - G.flatDir(A, P) * 4 + UP * 2, { c = Color3.fromRGB(230, 240, 230), n = 6, r = 2 })
			S.say(A + UP * 8, "UNA FOLATA!", cL2, 0.7)
		end, "foglia folata")
		G.after(1.75, function()
			st.amp = 0
			S.anim(0.25, function(a)
				st.tilt = -0.4 * a
			end)
		end, "foglia carica")
		G.after(2.0, function()
			if not u.alive then
				return
			end
			S.anim(0.15, function(a)
				st.tilt = -0.4 + 1.9 * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "FLAP!", c = cL, size = 1.3 })
				S.show("confetti", P + UP * 4, { c = cL, c2 = cL2, n = 20, r = 3 })
				S.hit(u, P, 3.9, 13 * k, { knock = 45, up = 8, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					st.tilt = 1.5 * (1 - S.ease.out(a))
				end, function()
					S.say(head, "...FOGLIA.", cL, 0.7)
				end)
			end)
		end, "foglia sberla")
		G.after(3.1, function()
			for _, p in ipairs({ leaf, rib, head, eyes[1], eyes[2], legs[1], legs[2], legs[3], legs[4] }) do
				S.fade(p, 0.4)
			end
		end, "foglia via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				sway(ps, item)
			end, "insetto_foglia")
		end,
	}
end
