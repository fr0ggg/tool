-- CUSTODE DEL MUSEO (stella Q, build): "Non si tocca!" e il nemico finisce in una teca di vetro, come sempre.
-- In piu' ai suoi lati salgono due piedistalli con due statue di marmo, e dietro di lui c'e' il custode col
-- berretto: "NON TOCCARE!". Ma appena il custode si gira, le statue si animano e saltano giu' verso il nemico
-- (il cerchio e' l'avviso)... "EH?!", il custode si volta e loro si bloccano in pose buffe. Si rigira, e le
-- statue gli saltano addosso insieme: "TONF!". "AL VOSTRO POSTO!": e tornano di corsa sui piedistalli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MARBLE = Color3.fromRGB(235, 232, 225)
	local STONE = Color3.fromRGB(150, 145, 140)
	local NAVY = Color3.fromRGB(40, 55, 95)
	local SKIN = Color3.fromRGB(225, 185, 150)
	local GOLD = Color3.fromRGB(230, 185, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local Gd = P + d * 7
				local guard = {
					body = S.part({ size = Vector3.new(1.8, 2.6, 1.1), color = NAVY, life = L }),
					head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SKIN, life = L }),
					cap = S.part({ size = Vector3.new(1.4, 0.45, 1.7), color = NAVY, life = L }),
				}
				local sts = {}
				for i = 1, 2 do
					local sgn = (i == 1) and 1 or -1
					local home = P + side * 6 * sgn
					sts[i] = {
						home = home, pos = home, y = -4, lean = 0, arm = 0.4, sgn = sgn,
						plinth = S.part({ size = Vector3.new(2.4, 2, 2.4), color = STONE, mat = "Marble", life = L }),
						body = S.part({ size = Vector3.new(1.5, 2.6, 1), color = MARBLE, mat = "Marble", life = L }),
						head = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = MARBLE, mat = "Marble", life = L }),
						arm = S.part({ size = Vector3.new(0.45, 1.8, 0.45), color = MARBLE, mat = "Marble", life = L }),
					}
				end
				local st = { yaw = 0, gh = -4, plin = -4 }
				S.loop(function(dt, t)
					if not guard.body.Parent then
						return false
					end
					local gf = S.face(Gd + UP * (st.gh + 1.3), -d) * CFrame.Angles(0, st.yaw, 0)
					guard.body.CFrame = gf
					guard.head.CFrame = gf * CFrame.new(0, 2, 0)
					guard.cap.CFrame = gf * CFrame.new(0, 2.6, -0.15)
					for i = 1, 2 do
						local s = sts[i]
						s.plinth.CFrame = CFrame.new(s.home + UP * (st.plin + 1))
						local f = S.face(s.pos + UP * (s.y + 1.3), -side * s.sgn) * CFrame.Angles(0, 0, s.lean)
						s.body.CFrame = f
						s.head.CFrame = f * CFrame.new(0, 1.9, 0)
						s.arm.CFrame = f * CFrame.new(0.95 * s.sgn, 0.6, 0) * CFrame.Angles(0, 0, s.arm * s.sgn) * CFrame.new(0, 0.7, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					local b = S.ease.back(a)
					st.gh = -4 + 4 * b
					st.plin = -4 + 4 * b
					for i = 1, 2 do
						sts[i].y = -4 + 6 * b
					end
				end)
				S.say(Gd + UP * 5, "NON TOCCARE!", cG, 0.7)
				local function turn(to)
					local from = st.yaw
					S.anim(0.18, function(a)
						st.yaw = from + (to - from) * a
					end)
				end
				local function hop(to, y, tm, done)
					for i = 1, 2 do
						local s = sts[i]
						local p0, y0 = s.pos, s.y
						local p1 = to(s)
						S.anim(tm, function(a)
							s.pos = p0:Lerp(p1, a)
							s.y = y0 + (y - y0) * a + math.sin(a * math.pi) * 3
						end, (i == 1) and done or nil)
					end
				end
				S.seq({
					{ 0.55, function()
						turn(math.pi)
						S.say(Gd + UP * 5, "TUTTO TRANQUILLO...", cG, 0.6)
					end },
					{ 0.7, function()
						S.warn(P, 3.6, 1.15, c)
						S.show("sparkle", P + UP * 3, { c = MARBLE, n = 6 })
						hop(function(s)
							return P + side * 3.2 * s.sgn
						end, 0, 0.35)
					end },
					{ 1.15, function()
						turn(0)
						S.say(Gd + UP * 5, "EH?!", cG, 0.4)
						for i = 1, 2 do
							sts[i].lean = 0.35 * sts[i].sgn
							sts[i].arm = 2.6
						end
						S.show("label", P + UP * 6, { tx = "...", c = MARBLE, size = 1 })
					end },
					{ 1.5, function()
						turn(math.pi)
						for i = 1, 2 do
							sts[i].lean = 0
							sts[i].arm = 0.4
						end
						hop(function(s)
							return P + side * 0.8 * s.sgn
						end, 0, 0.32, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TONF!", c = MARBLE, size = 1.4 })
							S.show("props", P + UP, { mode = "cube", c = MARBLE, n = 6, size = 0.4 })
							S.shake(P, 0.4)
							S.hit(u, P, 3.6, 9 * k, { knock = 10, up = 8, stun = 0.6, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.2, function()
						turn(0)
						S.say(Gd + UP * 5, "AL VOSTRO POSTO!", cG, 0.7)
						hop(function(s)
							return s.home
						end, 2, 0.4)
					end },
					{ 3.2, function()
						for _, p in pairs(guard) do
							S.fade(p, 0.4)
						end
						for i = 1, 2 do
							local s = sts[i]
							for _, p in ipairs({ s.plinth, s.body, s.head, s.arm }) do
								S.fade(p, 0.4)
							end
						end
					end },
				})
			end, "custode_museo")
		end,
	}
end
