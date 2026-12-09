-- BASSO (stella R, aura): le note bassissime che fanno tremare il pavimento restano. In piu' accanto a te
-- il basso suona tutto offeso, "NON MI SENTE NESSUNO?"... e infatti non si sente niente. Ma sotto i piedi
-- del nemico il pavimento lo sente eccome: si crepa a raggiera (il cerchio e' l'avviso), i sassolini
-- saltellano a tempo, "dum... dum...", e alla fine la lastra di pietra schizza su come un pistone:
-- "ADESSO MI SENTITE?", e il nemico vola in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 90, 200)
	local STONE = Color3.fromRGB(120, 110, 100)
	local CRACK = Color3.fromRGB(40, 35, 30)
	local N = 6

	local function groove(ps, item)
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
		local cB = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local bass = S.model(item, { height = 4 })
		S.remove(bass, L)
		local slab = S.part({ shape = "Cylinder", size = Vector3.new(1, 8, 8), color = STONE, mat = "Slate", life = L })
		local cracks = {}
		for i = 1, N do
			cracks[i] = S.part({ size = Vector3.new(0.3, 0.12, 0.1), color = CRACK, life = L })
		end
		-- y: altezza della lastra; crack: quanto sono lunghe le crepe; buzz: quanto vibra il basso
		local st = { y = -0.45, crack = 0, buzz = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not slab.Parent then
				return false
			end
			if bass.Parent and u.alive then
				local B = G.pos(u) + side * 3 + UP * (2 + math.sin(t * 3) * 0.3)
				S.place(bass, CFrame.lookAt(B, B + d) * CFrame.Angles(0, 0, 0.6 + math.sin(t * 40) * 0.05 * st.buzz))
			end
			slab.CFrame = CFrame.new(P + UP * st.y) * CFrame.Angles(st.tilt, 0, math.pi / 2)
			for i = 1, N do
				local a = i * math.pi * 2 / N + 0.3
				local o = Vector3.new(math.cos(a), 0, math.sin(a))
				local len = 0.1 + 3.6 * st.crack
				cracks[i].Size = Vector3.new(0.3, 0.12, len)
				cracks[i].CFrame = CFrame.lookAt(P + UP * 0.08 + o * (4 + len / 2), P + UP * 0.08 + o * 9)
			end
			return u.alive
		end, L)
		S.say(G.pos(u) + side * 3 + UP * 5, "NON MI SENTE NESSUNO?", cB, 1)
		st.buzz = 1
		S.show("glyphs", P + UP * 5, { tx = "?", c = c, n = 3, mode = "rise" })
		S.warn(P, 4.5, 1.9, c)
		S.anim(1.6, function(a)
			st.crack = a
		end)
		for j = 1, 3 do
			G.after(0.45 + j * 0.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "dum...", c = c, size = 0.5 + j * 0.15 })
				S.show("props", P + UP * 0.5, { c = STONE, n = 4 + j, mode = "cube" })
				S.anim(0.2, function(a)
					st.y = -0.45 + math.sin(a * math.pi) * 0.5 * j
				end)
				if j > 1 then
					S.hit(u, P, 4.5, 2 * k, { knock = 0, up = 5, fx = item.fx, bag = bag })
				end
			end, "basso dum")
		end
		S.seq({
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "ADESSO MI SENTITE?", c = cB, size = 1.3 })
				S.fx("quake", { pos = P, r = 6 })
				S.shake(P, 1)
				S.anim(0.18, function(a)
					st.y = -0.45 + 4 * S.ease.out(a)
					st.tilt = 0.25 * a
				end)
				S.hit(u, P, 4.5, 9 * k, { knock = 8, up = 26, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				st.buzz = 0
				S.anim(0.6, function(a)
					st.y = 3.55 - 4 * a
					st.crack = 1 - a
				end)
			end },
			{ 3.0, function()
				S.fade(slab, 0.3)
				if bass.Parent then
					S.fade(bass, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				groove(ps, item)
			end, "basso")
		end,
	}
end
