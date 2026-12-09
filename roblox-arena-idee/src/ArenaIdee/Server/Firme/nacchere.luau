-- NACCHERE (stella H, melee): i tre pizzicotti normali restano. Al primo colpo e poi ogni quattro tieni il
-- ritmo: tre cerchi si accendono uno dopo l'altro verso il nemico ("UNO, DUE... TRE!"). Su ognuno un paio
-- di nacchere giganti spunta da terra aperto come un libro e si chiude di scatto: "CLAC!", "CLAC!", e
-- sull'ultimo, piu' grande, sotto i piedi del nemico: "CLAAAC!", che lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORD = Color3.fromRGB(230, 40, 40)

	local function rhythm(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local wood = item.colors[1] or Color3.fromRGB(90, 50, 30)
		local c = G.fxColor(item.fx, item.colors[2] or CORD)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local spots = { A:Lerp(P, 0.4), A:Lerp(P, 0.7), P }
		local scale = { 1, 1.1, 1.5 }
		local snapT = { 0.65, 1.0, 1.4 }
		local half = {}
		for i = 1, 2 do
			half[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3 * sz, 3 * sz), color = wood, mat = "Wood", life = 1.9 })
		end
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CORD, life = 1.9 })
		local st = { at = spots[1], open = 0, s = 1, h = 0 }
		S.loop(function(dt, t)
			if not half[1].Parent then
				return false
			end
			local F = S.face(st.at + UP * st.h, d)
			local rr = 1.5 * sz * st.s
			local ang = math.rad(55) * st.open
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				half[i].Size = Vector3.new(0.5, 2 * rr, 2 * rr)
				half[i].CFrame = F * CFrame.Angles(0, 0, sg * ang) * CFrame.new(-sg * 0.25, rr, 0)
			end
			knot.CFrame = F * CFrame.new(0, 2 * rr + 0.2, 0)
			return t < 1.85
		end, 1.9)
		S.say(u.model, "UNO, DUE... TRE!", c, 1.2)
		for i = 1, 3 do
			G.after((i - 1) * 0.25 + 0.01, function()
				S.warn(spots[i], 3.2 * sz * scale[i], snapT[i] - (i - 1) * 0.25, c)
			end, "nacchere avviso")
		end
		for i = 1, 3 do
			local t0 = (i == 1) and 0.05 or (snapT[i - 1] + 0.08)
			G.after(t0, function()
				if not half[1].Parent then
					return
				end
				local from = st.at
				local to = spots[i]
				S.anim(math.max(0.15, snapT[i] - t0 - 0.1), function(a)
					st.at = from:Lerp(to, a)
					st.h = (i > 1) and (2.5 * 4 * a * (1 - a)) or 0
					st.open = S.ease.out(a)
					st.s = scale[i]
				end)
			end, "nacchere salto")
			G.after(snapT[i], function()
				if not (u.alive and half[1].Parent) then
					return
				end
				S.anim(0.06, function(a)
					st.open = 1 - a
				end)
				local big = (i == 3)
				S.show("label", spots[i] + UP * 5, { tx = big and "CLAAAC!" or "CLAC!", c = c, size = big and 1.3 or 0.9 })
				S.fx("pop", { c = wood, pos = spots[i] + UP * 2, r = 2 * scale[i] })
				S.hit(u, spots[i], 3.2 * sz * scale[i], (big and 6 or 3) * k,
					{ knock = big and 30 or 5, up = big and 15 or 0, stun = big and 0.9 or 0.25, fx = item.fx, bag = w })
			end, "nacchere clac")
		end
		G.after(1.6, function()
			for i = 1, 2 do
				if half[i].Parent then
					S.fade(half[i], 0.25)
				end
			end
			if knot.Parent then
				S.fade(knot, 0.25)
			end
		end, "nacchere via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			rhythm(ps, item, w)
		end,
	}
end
