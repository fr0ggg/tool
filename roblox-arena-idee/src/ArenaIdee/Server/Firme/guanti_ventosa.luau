-- GUANTI VENTOSA (stella M, move): la mano a ventosa che ti tira lontano resta. In piu' dal tuo guanto
-- salta giu' una MANONA verde che cammina sulle punte delle dita come un ragno, "CIUC CIUC CIUC!", fino al
-- nemico. Si alza sopra di lui (il cerchio e' l'avviso) e gli molla una manata piatta: "SCIAFF!", lui resta
-- incollato. Ma anche la mano resta attaccata: "...BLOCCATA!". Tira, tira e "SCHLOCK!": si stacca e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 200, 90)
	local ORANGE = Color3.fromRGB(255, 150, 50)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function hand(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local L = 3.3
		local palm = S.part({ size = Vector3.new(4, 1, 4.4), color = cG, mat = "SmoothPlastic", life = L })
		local fingers, cups = {}, {}
		local offs = { -1.5, -0.5, 0.5, 1.5, 2.6 }
		for i = 1, 5 do
			fingers[i] = S.part({ size = Vector3.new(0.85, 0.85, (i == 5) and 2.2 or 3), color = cG, life = L })
			cups[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.2, 1.2), color = cO, life = L })
		end
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- walk = dita che camminano; curl = dita piegate in giu' (0 = mano piatta)
		local st = { pos = O + d * 3 + UP * 3, walk = 1, curl = 1, jit = 0 }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			local face = S.face(st.pos, d) * CFrame.Angles(0, 0, math.sin(t * 50) * 0.08 * st.jit)
			palm.CFrame = face
			for i = 1, 5 do
				local thumb = i == 5
				local root = thumb and face * CFrame.new(2.2, 0, 0.6) * CFrame.Angles(0, -0.9, 0) or face * CFrame.new(offs[i], 0, -2.1)
				local bend = st.curl * (1.1 + st.walk * 0.5 * math.sin(t * 16 + i * 1.7))
				local len = thumb and 2.2 or 3
				local f = root * CFrame.Angles(-bend, 0, 0) * CFrame.new(0, 0, -len / 2)
				fingers[i].CFrame = f
				cups[i].CFrame = f * CFrame.new(0, -0.5, -len / 2 + 0.5) * VERT
			end
			return true
		end, L)
		S.say(palm, "CIUC CIUC CIUC!", cO, 0.8)
		local function fadeAll(t)
			S.fade(palm, t)
			for i = 1, 5 do
				S.fade(fingers[i], t)
				S.fade(cups[i], t)
			end
		end
		S.seq({
			{ 0.05, function()
				local from = st.pos
				S.anim(0.8, function(a)
					if e.alive then
						P = S.ground(G.pos(e))
					end
					st.pos = from:Lerp(P - d * 4 + UP * 3, a) + UP * math.abs(math.sin(a * math.pi * 4)) * 0.6
				end)
			end },
			{ 0.9, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 4.5, 0.8, c)
				st.walk = 0
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(P + UP * 9, S.ease.out(a))
					st.curl = 1 - a
				end)
				S.say(P + UP * 12, "BATTI...", cG, 0.6)
			end },
			{ 1.6, function()
				S.anim(0.12, function(a)
					st.pos = (P + UP * 9):Lerp(P + UP * 0.6, a * a)
				end)
			end },
			{ 1.72, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIAFF!", c = cG, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				local _, list = S.hit(u, P, 4.5, 7 * k, { knock = 3, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1)
				end
			end },
			{ 2.0, function()
				S.say(P + UP * 5, "...BLOCCATA!", cO, 0.7)
				S.warn(P, 4.5, 0.65, cO)
				st.jit = 1
				S.anim(0.6, function(a)
					st.pos = P + UP * (0.6 + 0.5 * math.sin(a * math.pi * 3))
				end)
			end },
			{ 2.65, function()
				st.jit = 0
				S.anim(0.2, function(a)
					st.pos = P + UP * (0.6 + 9 * S.ease.out(a))
					st.curl = a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SCHLOCK!", c = cO, size = 1.3 })
				S.show("ring", P + UP * 0.5, { c = c, r = 5 })
				S.hit(u, P, 4.5, 6 * k, { knock = 6, up = 16, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				fadeAll(0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.4, function()
				hand(ps, item)
			end, "guanti ventosa")
		end,
	}
end
