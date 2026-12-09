-- URLO SONICO (stella Q, force): l'urlo che spazza via chi hai davanti resta. Al primo urlo e poi ogni terzo
-- e' cosi' acuto che fa saltare le PIASTRELLE del pavimento: da te al nemico si stacca una fila di mattonelle
-- che tremano ("AAAAAAH!"), poi si alzano una dopo l'altra come la OLA allo stadio e l'onda corre fino a
-- lui. L'ultima mattonella, proprio sotto i suoi piedi, scatta come una molla: "BOING!" e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(160, 90, 230)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local N = 7

	local function wave(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.olaBusy = G.now() + 2.4
		local k = S.mul(item)
		local c1 = item.colors[1] or VIOLET
		local c2 = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local v = P - O
		local dist = math.clamp(Vector3.new(v.X, 0, v.Z).Magnitude, 8, 36)
		local A = O + d * 3
		local step = (dist - 3) / (N - 1)
		local tiles, base = {}, {}
		for i = 1, N do
			base[i] = A + d * (step * (i - 1)) + UP * 0.25
			tiles[i] = S.part({ size = Vector3.new(3, 0.5, math.max(1.5, step - 0.3)), color = (i % 2 == 0) and c2 or c1, mat = "Marble", life = 2.4, cf = S.face(base[i], d) })
		end
		local st = { crest = -1, shake = 1, spring = 0 }
		S.loop(function(dt, t)
			if not tiles[1].Parent then
				return false
			end
			for i = 1, N do
				local h = math.max(0, 1 - math.abs(i - st.crest)) * 3
				local jig = st.shake * math.sin(t * 50 + i * 2) * 0.12
				local tilt = math.max(0, 1 - math.abs(i - st.crest)) * 0.5
				if i == N then
					h = h + st.spring * 3
					tilt = tilt + st.spring * 1.1
				end
				tiles[i].CFrame = S.face(base[i] + UP * (h + jig), d) * CFrame.Angles(tilt, 0, 0)
			end
			return u.alive
		end, 2.4)
		S.say(u.model, "AAAAAAH!", c1, 0.9)
		S.show("ring", G.pos(u) + UP * 1.5, { c = c1, r = 4, dur = 0.6 })
		S.warn(P, 4, 1.25, c)
		local seen = {}
		S.seq({
			-- l'onda della ola corre lungo la fila
			{ 0.6, function()
				if not u.alive then
					return
				end
				st.shake = 0
				local prev = A
				S.anim(0.6, function(a)
					st.crest = 1 + (N - 1) * a
					local here = A + d * (step * (st.crest - 1))
					if u.alive then
						S.sweep(u, prev, here, 2.5, 4 * k, { knock = 6, up = 10, fx = item.fx, bag = w }, seen)
					end
					prev = here
				end)
				S.show("label", A + d * (dist / 2) + UP * 5, { tx = "OLA!", c = c2, size = 1 })
			end },
			-- l'ultima mattonella scatta come una molla
			{ 1.25, function()
				st.crest = N + 3
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.spring = a
				end)
				S.show("label", P + UP * 7, { tx = "BOING!", c = c1, size = 1.4 })
				S.show("props", P + UP, { mode = "cube", c = c2, n = 8, size = 0.4 })
				S.shake(P, 0.5)
				S.hit(u, P, 4, 7 * k, { knock = 12, up = 30, fx = item.fx, bag = w })
			end },
			{ 1.75, function()
				S.anim(0.3, function(a)
					st.spring = 1 - a
				end)
				for i = 1, N do
					S.fade(tiles[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.olaBusy or 0) then
				return
			end
			wave(ps, item, w)
		end,
	}
end
