-- BARRA SPAZIATRICE (stella O, move): premi forte e voli altissimo, come sempre. Mentre sei in aria la
-- barra spaziatrice gigante atterra accanto al nemico e dietro di lui spunta il CURSORE lampeggiante, la
-- stanghetta "|" di quando scrivi. Ogni "SPAZIO!" la barra si abbassa e il cursore avanza di uno spazio
-- spingendolo di lato come una parola in una riga (il cerchio avvisa prima). Al terzo, "SPAZIOOOOO!",
-- tenuto premuto: il cursore corre a fine riga e lo spedisce lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CUR = Color3.fromRGB(30, 30, 35)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cK = item.colors[1] or Color3.fromRGB(225, 225, 230)
			local c = G.fxColor(item.fx, Color3.fromRGB(90, 170, 255))
			local L = 3.2
			local key = S.part({ size = Vector3.new(12, 1.2, 2.6), color = cK, transp = 1, life = L })
			local cursor = S.part({ size = Vector3.new(0.45, 6, 0.45), color = CUR, neon = true, transp = 1, life = L })
			local st = { K = nil, s = nil, dip = 0, cur = nil, blink = true, done = false }
			S.loop(function(dt, t)
				if st.done or not (key.Parent and u.alive) then
					return false
				end
				if not st.K then
					return true
				end
				key.CFrame = S.face(st.K + UP * (0.6 - st.dip), st.s) * CFrame.Angles(0, math.pi / 2, 0)
				if st.cur then
					cursor.CFrame = CFrame.new(st.cur + UP * 3)
					cursor.Transparency = (st.blink and math.floor(t * 4) % 2 == 1) and 0.85 or 0
				end
				return true
			end, L)
			local P, s, e
			G.after(0.2, function()
				if not u.alive then
					return
				end
				e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				s = Vector3.new(-d.Z, 0, d.X)
				st.s = s
				local K = P - d * 4.5
				key.Transparency = 0
				S.anim(0.3, function(a)
					st.K = K + UP * 20 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = K, r = 4 })
				end)
				st.cur = P - s * 2
				S.say(P + UP * 7, "SCRIVO...", cK, 0.5)
			end, "spazio atterra")
			-- tre pigiate: quando, avviso, danno, quanto avanza, testo
			local presses = { { 0.9, 0.6, 3, 4, "SPAZIO!", 10 }, { 1.5, 0.55, 3, 4, "SPAZIO!", 10 }, { 2.15, 0.6, 6, 12, "SPAZIOOOOO!", 30 } }
			for i = 1, #presses do
				local pr = presses[i]
				local Q
				G.after(pr[1] - pr[2], function()
					if not (u.alive and P) then
						return
					end
					Q = S.ground((e and e.alive) and G.pos(e) or P)
					st.cur = Q - s * 2
					S.warn(Q + s * pr[4] * 0.4, 2.5 + pr[4] * 0.4, pr[2], c)
				end, "spazio avviso")
				G.after(pr[1], function()
					if not (u.alive and Q) then
						return
					end
					st.blink = false
					S.anim(0.08, function(a)
						st.dip = 0.7 * a
					end, function()
						S.anim(0.15, function(a)
							st.dip = 0.7 * (1 - a)
						end)
					end)
					local from, to = Q - s * 2, Q + s * pr[4]
					S.anim(0.15, function(a)
						st.cur = from:Lerp(to, a)
					end, function()
						st.blink = true
					end)
					S.show("label", Q + UP * (6 + i * 0.5), { tx = pr[5], c = cK, size = 0.8 + i * 0.15 })
					local seen = {}
					S.sweep(u, from + UP, to + UP, 2, pr[3] * k, { knock = pr[6], up = (i == 3) and 10 or 2, fx = item.fx, bag = bag }, seen)
				end, "spazio pigia")
			end
			G.after(2.6, function()
				if P then
					S.show("glyphs", st.cur + UP * 3, { tx = "_ _ _", c = CUR, n = 6 })
				end
			end, "spazio riga")
			G.after(2.8, function()
				st.done = true
				S.fade(key, 0.4)
				S.fade(cursor, 0.4)
			end, "spazio fine")
		end,
	}
end
