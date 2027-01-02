-- TUBA (stella L, strike): accanto a te spunta una tuba d'oro gigante puntata sul nemico. Soffi... "pff",
-- non esce niente. Soffi piu' forte, "PFFFF...!": la tuba si gonfia tutta e trema, e per terra si accende la
-- corsia. "SORDINA!": il tappo che la teneva zitta schizza fuori come un proiettile e colpisce chi trova.
-- Finalmente libera, la tuba suona il suo "PAAAAP!" e il cono di suono scaraventa via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(235, 185, 60)
	local DARK = Color3.fromRGB(60, 45, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local cB = item.colors[1] or BRASS
			local c = G.fxColor(item.fx, cB)
			local L = 3.3
			local body = S.part({ shape = "Ball", size = Vector3.new(4, 4, 2.4) * z, color = cB, mat = "Metal", life = L })
			local pipe = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 1, 1) * z, color = cB, mat = "Metal", life = L })
			local bell = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 4.4, 4.4) * z, color = cB, mat = "Metal", life = L })
			local mouth = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.5, 0.5) * z, color = Color3.fromRGB(200, 200, 205), mat = "Metal", life = L })
			local mute = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.4, 2.4) * z, color = DARK, mat = "Wood", life = L })
			local d0 = S.dir(u)
			local side = Vector3.new(-d0.Z, 0, d0.X)
			local W = S.ground(G.pos(u) + side * 4) + UP * 4 * z
			local st = { d = d0, sw = 1, trem = 0, rise = -6, muteFree = false }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local j = Vector3.new(math.sin(t * 47), math.cos(t * 39), 0) * 0.15 * st.trem
				local cf = S.face(W + UP * st.rise + j, st.d)
				local s = st.sw
				body.Size = Vector3.new(4 * s, 4 * s, 2.4 * s) * z
				body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				pipe.CFrame = cf * CFrame.new(0, 2.2 * z, -1.4 * z) * CFrame.Angles(0, math.pi / 2, 0)
				bell.Size = Vector3.new(1.4, 4.4 * s, 4.4 * s) * z
				bell.CFrame = cf * CFrame.new(0, 2.2 * z, -3.8 * z) * CFrame.Angles(0, math.pi / 2, 0)
				mouth.CFrame = cf * CFrame.new(0, -0.5 * z, 2.2 * z) * CFrame.Angles(0, math.pi / 2, 0)
				if not st.muteFree then
					mute.CFrame = cf * CFrame.new(0, 2.2 * z, -4.3 * z) * CFrame.Angles(0, math.pi / 2, 0)
				end
				return t < L
			end, L)
			S.anim(0.3, function(a)
				st.rise = -6 * (1 - S.ease.back(a))
			end)
			local P, B
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or spot)
					st.d = G.flatDir(W, P)
					if st.d.Magnitude < 0.1 then
						st.d = d0
					end
					S.say(body, "pff...", cB, 0.4)
					S.show("smoke", W + UP * 2 + st.d * 4, { c = Color3.new(1, 1, 1), n = 2 })
				end },
				{ 0.7, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.say(body, "PFFFF...!", cB, 0.6)
					S.anim(0.6, function(a)
						st.sw = 1 + 0.4 * a
						st.trem = a
					end)
					B = W + UP * 2.2 * z + st.d * 4.3 * z
					local len = math.max(2, (P - S.ground(B)).Magnitude + 2)
					local mid = S.ground(B):Lerp(P, 0.5) + st.d * 1
					S.part({ size = Vector3.new(3, 0.08, len), color = c, neon = true, transp = 0.55, life = 1.5, cf = S.face(mid + UP * 0.06, st.d) })
					S.warn(P, 4.5, 1.5, c)
				end },
				{ 1.35, function()
					if not (S.alive(rec) and u.alive and B) then
						return
					end
					st.muteFree = true
					S.show("label", B + UP * 3, { tx = "SORDINA!", c = DARK, size = 1.1 })
					local seen = {}
					local from, to = B, P + UP * 1.5
					local prev = from
					S.anim(0.3, function(a)
						local q = from:Lerp(to, a)
						if mute.Parent then
							mute.CFrame = CFrame.new(q) * CFrame.Angles(a * 14, 0, 0)
						end
						if u.alive then
							S.sweep(u, prev, q, 1.8, 5 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec }, seen)
						end
						prev = q
					end, function()
						S.fx("pop", { c = DARK, pos = to, r = 2 })
						S.fly(mute, to, S.ground(to + st.d * 5), 0.6, 4)
					end)
				end },
				{ 1.55, function()
					S.anim(0.4, function(a)
						st.sw = 1.4 - 0.2 * a
					end)
				end },
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and B) then
						return
					end
					st.trem = 0
					S.anim(0.25, function(a)
						st.sw = 1.2 + 0.5 * math.sin(a * math.pi)
					end)
					S.show("label", B + st.d * 6 + UP * 3, { tx = "PAAAAP!", c = c, size = 1.6 })
					S.show("ring", B, { c = cB, r = 6, n = 3 })
					S.fx("cone", { c = c, dir = st.d, from = B, range = 18 })
					S.shake(B, 1)
					S.cone(u, S.ground(B), st.d, 18, 45, 10 * k, { knock = 36, up = 8, fx = item.fx, bag = rec })
				end },
				{ 2.75, function()
					S.fade(body, 0.4)
					S.fade(pipe, 0.4)
					S.fade(bell, 0.4)
					S.fade(mouth, 0.4)
					S.fade(mute, 0.4)
				end },
			})
		end,
	}
end
