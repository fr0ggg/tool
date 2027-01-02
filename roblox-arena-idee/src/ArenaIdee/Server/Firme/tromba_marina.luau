-- TROMBA MARINA (stella M, force): il mulinello d'acqua che risucchia e inzuppa resta. Al primo colpo e poi
-- ogni quattro accanto al nemico sale una colonna d'acqua che gira... e in cima si piega e diventa una
-- TROMBA vera, col padiglione puntato sulla sua testa e tre pistoni che ballano. Suona "PA! PA!" (il
-- cerchio e' l'avviso) e ogni nota schizza acqua; poi prende fiato e "PAAAAA!": un getto di mare lo spazza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(60, 150, 220)
	local FOAM = Color3.fromRGB(225, 245, 255)

	local function trumpet(ps, item)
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
		local cW = item.colors[1] or SEA
		local cF = item.colors[2] or FOAM
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 5
		local L = 3
		local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.4, 2.4), color = cW, transp = 0.3, life = L })
		local swirl = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = cF, transp = 0.4, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = cF, transp = 0.4, life = L }),
		}
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.4, 1.4), color = cW, transp = 0.3, life = L })
		local bell = {}
		for i = 1, 3 do
			bell[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4 + i * 1.1, 1.4 + i * 1.1), color = (i == 3) and cF or cW, transp = 0.25, life = L })
		end
		local valves = {}
		for i = 1, 3 do
			valves[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.6, 0.6), color = cF, life = L })
		end
		local st = { h = 0, bend = 0, push = { 0, 0, 0 }, puff = 0 }
		local toP = G.flatDir(Q, P)
		S.loop(function(dt, t)
			if not col.Parent then
				return false
			end
			local h = math.max(0.2, st.h)
			col.Size = Vector3.new(h, 2.4, 2.4)
			col.CFrame = CFrame.new(Q + UP * (h / 2)) * CFrame.Angles(0, t * 6, math.pi / 2)
			for i = 1, 2 do
				local y = ((t * 0.6 + i * 0.5) % 1) * h
				swirl[i].CFrame = CFrame.new(Q + UP * y) * CFrame.Angles(0, t * 9, math.pi / 2)
			end
			local top = Q + UP * h
			local b = st.bend
			local mid = top + toP * 2.5 * b
			tube.Size = Vector3.new(math.max(0.2, 5 * b), 1.4, 1.4)
			tube.CFrame = CFrame.lookAt(mid, mid + toP) * CFrame.Angles(0, math.pi / 2, 0)
			local tip = top + toP * 5 * b
			for i = 1, 3 do
				local s = b * (1 + st.puff * 0.25)
				bell[i].Size = Vector3.new(0.5, (1.4 + i * 1.1) * s, (1.4 + i * 1.1) * s)
				bell[i].CFrame = CFrame.new(tip - UP * (0.4 * i * b)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			for i = 1, 3 do
				valves[i].CFrame = CFrame.new(top + toP * (1 + i * 1.1) * b + UP * (0.9 - st.push[i] * 0.5) * b) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		local function note(i)
			S.anim(0.18, function(a)
				st.push[i] = math.sin(a * math.pi)
			end)
		end
		S.say(P + UP * 9, "GLU GLU...", cW, 0.6)
		S.warn(P, 4, 1.0, c)
		S.anim(0.5, function(a)
			st.h = 10 * S.ease.out(a)
		end)
		S.seq({
			{ 0.45, function()
				S.anim(0.4, function(a)
					st.bend = S.ease.back(a)
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				note(1)
				S.show("label", P + UP * 7, { tx = "PA! PA!", c = cF, size = 1 })
				S.show("glyphs", P + UP * 6, { tx = "♪♫", c = cF, n = 6 })
				S.fx("geyser", { c = cW, pos = P, r = 2.5 })
				S.hit(u, P, 4, 4 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				S.warn(P, 5.5, 0.85, c)
			end },
			{ 1.2, function()
				note(2)
			end },
			{ 1.45, function()
				note(3)
				S.say(bell[3], "FIUUUH...", cF, 0.5)
				S.anim(0.4, function(a)
					st.puff = a
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PAAAAA!", c = cW, size = 1.4 })
				S.show("ring", P + UP, { c = cF, r = 6, n = 3 })
				S.fx("geyser", { c = cW, pos = P, r = 5 })
				S.shake(P, 0.6)
				S.hit(u, P, 5.5, 9 * k, { knock = 32, up = 12, fx = item.fx, bag = bag })
				st.puff = 0
			end },
			{ 2.2, function()
				S.anim(0.5, function(a)
					st.bend = 1 - a
					st.h = 10 * (1 - a)
				end)
				S.show("props", Q + UP, { mode = "ball", c = cF, c2 = cW, n = 10, size = 0.4 })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			trumpet(ps, item)
		end,
	}
end
