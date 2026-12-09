-- FIUME (stella J, force): la corrente che trascina via i nemici resta. Al primo colpo e poi ogni quattro
-- da te fino al nemico si srotola un ruscello azzurro con la schiuma che scorre (la corsia e' l'avviso),
-- e in cima compare una BARCHETTA DI CARTA gigante: "SALPA LA BARCHETTA!". La barchetta parte a tutta sulla
-- corrente e travolge chi trova; arrivata al nemico s'impenna, si rovescia su di lui e... "PLUF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 235)
	local PAPER = Color3.fromRGB(245, 245, 238)
	local FOAM = Color3.new(1, 1, 1)

	local function boat(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = O + d * 2
		local D = math.max(6, Vector3.new(P.X - A.X, 0, P.Z - A.Z).Magnitude)
		local L = D + 5
		local river = S.part({ size = Vector3.new(5 * sz, 0.12, 0.2), color = c, mat = "Glass", transp = 0.25, life = 2.6 })
		local foam = {}
		for i = 1, 3 do
			foam[i] = S.part({ size = Vector3.new(3 * sz, 0.14, 0.4), color = FOAM, transp = 0.3, life = 2.6 })
		end
		local hull = S.part({ size = Vector3.new(2.4, 1.3, 5) * sz, color = item.colors[2] or PAPER, life = 2.6 })
		local sailF = S.part({ shape = "Wedge", size = Vector3.new(0.3, 2.6, 2.3) * sz, color = PAPER, life = 2.6 })
		local sailB = S.part({ shape = "Wedge", size = Vector3.new(0.3, 2.6, 2.3) * sz, color = PAPER, life = 2.6 })
		local st = { len = 0.2, s = 0, tilt = 0, roll = 0 }
		S.loop(function(dt, t)
			if not hull.Parent then
				return false
			end
			river.Size = Vector3.new(5 * sz, 0.12, st.len)
			river.CFrame = S.face(A + d * (st.len / 2) + UP * 0.08, d)
			for i = 1, 3 do
				local f = (t * 0.8 + i / 3) % 1
				foam[i].CFrame = S.face(A + d * (st.len * f) + UP * 0.12, d)
				foam[i].Transparency = (f * L > st.len) and 1 or 0.3
			end
			local bob = math.sin(t * 7) * 0.2
			local pos = A + d * st.s + UP * (0.8 * sz + bob)
			local base = S.face(pos, d) * CFrame.Angles(st.tilt, 0, st.roll + math.sin(t * 5) * 0.06)
			hull.CFrame = base
			sailF.CFrame = base * CFrame.new(0, 1.95 * sz, -1.15 * sz)
			sailB.CFrame = base * CFrame.new(0, 1.95 * sz, 1.15 * sz) * CFrame.Angles(0, math.pi, 0)
			return true
		end, 2.6)
		S.anim(0.35, function(a)
			st.len = math.max(0.2, L * S.ease.out(a))
		end)
		S.warn(P, 3.5, 1.1, c)
		S.say(hull, "SALPA LA BARCHETTA!", c, 0.7)
		S.seq({
			-- la barchetta parte sulla corrente
			{ 0.6, function()
				if not u.alive then
					return
				end
				local seen = {}
				local prev = A + UP
				S.anim(0.5, function(a)
					st.s = D * a
					local p = A + d * st.s + UP
					S.sweep(u, prev, p, 2.8 * sz, 6 * k, { knock = 28, up = 6, fx = item.fx, bag = w }, seen)
					prev = p
				end)
			end },
			-- s'impenna e si rovescia
			{ 1.0, function()
				if not hull.Parent then
					return
				end
				S.warn(P, 4, 0.6, c)
				S.say(hull, "OPLA'...", c, 0.5)
				S.anim(0.25, function(a)
					st.tilt = 0.7 * a
				end)
			end },
			{ 1.3, function()
				if not hull.Parent then
					return
				end
				S.anim(0.3, function(a)
					st.tilt = 0.7 - 0.7 * a
					st.roll = math.pi * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PLUF!", c = c, size = 1.3 })
					S.fx("geyser", { c = c, pos = P, r = 4 })
					S.hit(u, P, 4, 5 * k, { knock = 20, slow = 1.2, fx = item.fx, bag = w })
					S.fade(hull, 0.4)
					S.fade(sailF, 0.4)
					S.fade(sailB, 0.4)
				end)
			end },
			{ 2.0, function()
				S.fade(river, 0.4)
				for i = 1, 3 do
					S.fade(foam[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			boat(ps, item, w)
		end,
	}
end
