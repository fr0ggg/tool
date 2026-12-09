-- TUTA SPAZIALE (stella G, potere): la corazza e i salti lunari restano. In piu' il casco di vetro si
-- stacca dalla tua testa e vola sopra il nemico (cerchio d'avviso): "CASCO!", gli si infila in testa e lui
-- resta li' confuso a fare "BLUB?" mentre sopra parte il conto alla rovescia. Poi "DECOMPRESSIONE!": il
-- casco scoppia con un risucchio e lo spara in aria tra schegge di vetro e stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 225, 255)

	local function helmet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local white = item.colors[1] or Color3.fromRGB(240, 240, 240)
		local orange = item.colors[2] or Color3.fromRGB(255, 130, 30)
		local fxc = G.fxColor(item.fx, orange)
		local e = S.enemy(u, 45)
		if not e then
			S.say(u.model, "CONTROLLO MISSIONE: TUTTO OK!", white, 1)
			return
		end
		local P = S.ground(G.pos(e))
		local dome = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = GLASS, mat = "Glass", transp = 0.55, life = 3.2 })
		local collar = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.6, 3.6), color = orange, mat = "Metal", life = 3.2 })
		local st = { pos = G.pos(u) + UP * 4, victim = nil }
		S.loop(function(dt, t)
			if not dome.Parent then
				return false
			end
			if st.victim then
				if not st.victim.alive then
					st.victim = nil
				else
					st.pos = G.pos(st.victim) + UP * 1.8
				end
			end
			dome.CFrame = CFrame.new(st.pos) * CFrame.Angles(0, t * 2, 0)
			collar.CFrame = CFrame.new(st.pos - UP * 1.7) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, 3.3)
		S.say(u.model, "SGANCIO IL CASCO!", white, 0.8)
		S.warn(P, 3, 0.8, fxc)
		local from = st.pos
		S.anim(0.8, function(a)
			if not st.victim then
				st.pos = from:Lerp(P + UP * 2, a) + UP * (9 * 4 * a * (1 - a))
			end
		end)
		S.seq({
			{ 0.8, function()
				if not (u.alive and dome.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CASCO!", c = white, size = 1.2 })
				local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				local v = list and list[1] and list[1].u
				if v then
					st.victim = v
					S.status(v, "confuse", 1.4, 1, u)
					S.say(dome, "BLUB?", GLASS, 0.7)
					S.show("count", v, { n = 3, tx = "PSSST!", c = fxc })
				else
					S.say(dome, "MANCATO...", white, 0.6)
					S.fade(dome, 0.5)
					S.fade(collar, 0.5)
				end
			end },
			{ 2.2, function()
				local v = st.victim
				if not (u.alive and v and v.alive and dome.Parent) then
					return
				end
				local at = G.pos(v)
				S.show("label", at + UP * 6, { tx = "DECOMPRESSIONE!", c = fxc, size = 1.3 })
				S.show("props", at + UP * 2, { mode = "wedge", c = GLASS, c2 = white, n = 10, size = 0.4 })
				S.show("sparkle", at + UP * 2, { c = white, n = 12 })
				S.fx("nova", { c = GLASS, pos = at, r = 4 })
				S.hitOne(u, v, 9 * k, { knock = 20, up = 35, fx = item.fx, bag = bag })
				st.victim = nil
				S.remove(dome)
				S.remove(collar)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			helmet(ps, item)
		end,
	}
end
