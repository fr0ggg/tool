-- SUPERCONDUTTORE (stella O, move): galleggi e scivoli via senza attrito, come sempre. In piu' da dove
-- parti fino al nemico si posa una PISTA di calamite rosse e blu, "CLIC CLIC CLIC", e sopra ci scivola un
-- dischetto nero tutto fumante di freddo: "SENZA ATTRITO!". Arrivato da lui sale, si capovolge e resta
-- inchiodato in aria a testa in giu': "BLOCCATO!", e anche il nemico resta bloccato nel gelo. Ma il disco
-- si scalda, smette di fumare, diventa rosso... "PERDE LA PRESA!" e gli casca in testa: "TONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 60, 60)
	local BLUE = Color3.fromRGB(60, 120, 240)
	local FROST = Color3.fromRGB(235, 250, 255)
	local NT = 6

	local function track(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or Color3.fromRGB(25, 25, 30)
		local cI = item.colors[2] or Color3.fromRGB(140, 220, 255)
		local c = G.fxColor(item.fx, cI)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local dist = math.max(4, (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude)
		local L = 3.2
		-- pista: le piastrelle compaiono una alla volta
		for i = 1, NT do
			G.after(0.06 * i, function()
				local p = O + d * (dist * i / NT) + UP * 0.15
				local tile = S.part({ size = Vector3.new(2.4, 0.3, dist / NT - 0.2), color = (i % 2 == 0) and RED or BLUE, mat = "Metal", life = 2.4, cf = S.face(p, d) })
				S.fx("pop", { c = tile.Color, pos = p, r = 1 })
			end, "superconduttore pista")
		end
		S.show("label", O + d * (dist / 2) + UP * 4, { tx = "CLIC CLIC CLIC", c = c, size = 0.8 })
		local puck = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = cK, mat = "Metal", life = L })
		local mist = {}
		for i = 1, 2 do
			mist[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = FROST, transp = 0.5, life = L })
		end
		local st = { pos = O + d * 1.5 + UP * 1.4, flip = 0, mist = 1, wob = 0 }
		S.loop(function(dt, t)
			if not puck.Parent then
				return false
			end
			local wob = st.wob * math.sin(t * 40) * 0.25
			puck.CFrame = CFrame.new(st.pos) * CFrame.Angles(st.flip + wob, 0, math.pi / 2)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local a = t * 3 + i * math.pi
				mist[i].Transparency = 1 - 0.5 * st.mist
				mist[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a) * 1.6, 0.4 * s + math.sin(t * 5) * 0.3, math.sin(a) * 1.6))
			end
			return u.alive
		end, L)
		local seen = {}
		local dmg1 = 3 * k
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.5, function()
				S.say(puck, "SENZA ATTRITO!", c, 0.6)
				local from = st.pos
				local to = P + UP * 1.4
				local prev = from
				S.anim(0.55, function(a)
					st.pos = from:Lerp(to, a)
					if u.alive then
						S.sweep(u, prev, st.pos, 1.6, dmg1, { knock = 10, fx = item.fx, bag = bag }, seen)
					end
					prev = st.pos
				end)
			end },
			{ 1.1, function()
				local from = st.pos
				S.anim(0.3, function(a)
					st.pos = from:Lerp(P + UP * 7, S.ease.out(a))
					st.flip = math.pi * a
				end)
				S.say(P + UP * 10, "BLOCCATO!", c, 0.7)
				S.warn(P, 3.2, 0.6, FROST)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "BLOCCO QUANTISTICO!", c = FROST, size = 0.9 })
				S.show("sparkle", P + UP * 2, { c = FROST, n = 10 })
				S.hit(u, P, 3.2, 4 * k, { knock = 0, freeze = 0.9, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				S.say(P + UP * 10, "SI SCALDA...", RED, 0.6)
				S.warn(P, 3, 0.7, RED)
				local c0 = puck.Color
				S.anim(0.6, function(a)
					st.mist = 1 - a
					st.wob = a
					if puck.Parent then
						puck.Color = c0:Lerp(RED, a)
					end
				end)
			end },
			{ 2.5, function()
				S.show("label", P + UP * 9, { tx = "PERDE LA PRESA!", c = RED, size = 0.9 })
				st.wob = 0
				local from = st.pos
				S.anim(0.12, function(a)
					st.pos = from:Lerp(P + UP * 0.6, a * a)
				end)
			end },
			{ 2.62, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONK!", c = cI, size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 7 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
				S.fade(puck, 0.5)
				S.fade(mist[1], 0.3)
				S.fade(mist[2], 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			track(ps, item)
		end,
	}
end
