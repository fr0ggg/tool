-- BARATTOLI DA ABBATTERE (stella O, bomb): la piramide di barattoli che vola dappertutto resta. In piu' un
-- BARATTOLONE gigante arriva rimbalzando, "CLANG!", e al secondo salto si capovolge sopra il nemico e lo
-- tappa dentro (il cerchio e' l'avviso): "PRESO!". Da dentro si sente "TOC TOC?", il barattolo trema
-- tutto... e poi salta via come un tappo, "SBANG!", sbalzando lontano chi c'era sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(200, 205, 215)
	local DARK = Color3.fromRGB(35, 35, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or TIN
			local cR = item.colors[2] or Color3.fromRGB(220, 40, 50)
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) + d * 3)
				local M = A:Lerp(P, 0.5)
				local L = 3.3
				local body = S.part({ shape = "Cylinder", size = Vector3.new(5, 4.4, 4.4), color = cT, mat = "Metal", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(2, 4.5, 4.5), color = cR, life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 4.1, 4.1), color = DARK, life = L })
				local st = { pos = A, y = 2.5, rot = 0, shake = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local w = math.sin(t * 40) * 0.08 * st.shake
					local cf = CFrame.lookAt(st.pos + UP * st.y, st.pos + UP * st.y + d) * CFrame.Angles(st.rot + w, 0, w) * CFrame.Angles(0, 0, math.pi / 2)
					body.CFrame = cf
					band.CFrame = cf
					hole.CFrame = cf * CFrame.new(2.5, 0, 0)
					return S.alive(rec)
				end, L)
				S.warn(P, 3, 1.05, c)
				S.say(A + UP * 7, "CLANG!", cT, 0.5)
				local function hop(from, to, time, h, r0, r1, done)
					S.anim(time, function(a)
						st.pos = from:Lerp(to, a)
						st.y = 2.5 + 4 * h * a * (1 - a)
						st.rot = r0 + (r1 - r0) * a
					end, done)
				end
				hop(A, M, 0.4, 4, 0, math.pi * 0.5, function()
					S.fx("thud", { pos = M, r = 2 })
					S.show("label", M + UP * 5, { tx = "CLANG!", c = cT, size = 0.8 })
					hop(M, P, 0.6, 7, math.pi * 0.5, math.pi, nil)
				end)
				S.seq({
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PRESO!", c = cR, size = 1.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.shake(P, 0.4)
						S.hit(u, P, 3, 7 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
					end },
					{ 1.35, function()
						st.shake = 1
						S.say(P + UP * 6.5, "TOC TOC?", DARK, 0.7)
						S.warn(P, 4.5, 0.8, c)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						S.show("label", P + UP * 8, { tx = "SBANG!", c = cR, size = 1.5 })
						S.show("props", P + UP * 2, { mode = "cyl", c = cT, c2 = cR, n = 8, size = 0.6 })
						S.fx("pulse", { c = c, pos = P, r = 4.5 })
						S.hit(u, P, 4.5, 6 * k, { knock = 16, up = 10, fx = item.fx, bag = rec })
						local y0 = st.y
						S.anim(0.6, function(a)
							st.y = y0 + 14 * S.ease.out(a)
							st.rot = math.pi + a * math.pi * 3
						end)
					end },
					{ 2.6, function()
						S.fade(body, 0.3)
						S.fade(band, 0.3)
						S.fade(hole, 0.3)
					end },
				})
			end, "barattoli")
		end,
	}
end
