-- BAROMETRO (stella I, lancio): lo lanci come sempre e la lancetta stordisce. In piu' sopra il nemico
-- compare il quadrante gigante del barometro e la lancetta gira da sola, e il tempo le obbedisce:
-- "BELLO..." (un raggio di sole), "VARIABILE..." (due nuvolette), "PIOGGIA!" (uno scroscio che bagna e
-- rallenta, col suo cerchio)... "TEMPESTA!!": il cerchio si fa scuro e un fulmine lo centra in pieno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(215, 175, 70)
	local FACE = Color3.fromRGB(245, 238, 215)
	local SUN = Color3.fromRGB(255, 220, 90)
	local RAIN = Color3.fromRGB(80, 140, 230)
	local STORM = Color3.fromRGB(150, 120, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local gold = item.colors[1] or GOLD
			local st = { ang = 1.3 }
			local function needleTo(a, t)
				local from = st.ang
				S.anim(t or 0.3, function(x)
					st.ang = from + (a - from) * S.ease.back(x)
				end)
			end
			S.seq({
				-- il quadrante sopra il nemico
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or spot)
					st.P = P
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir or Vector3.new(0, 0, -1)
					end
					local ctr = P + UP * 10
					local cf = CFrame.lookAt(ctr, ctr - d)
					st.ctr = ctr
					local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.4, 6.4), color = gold, mat = "Metal", life = 3.6, cf = cf * CFrame.Angles(0, math.pi / 2, 0) })
					local face = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 5.6, 5.6), color = FACE, life = 3.6, cf = cf * CFrame.new(0, 0, -0.05) * CFrame.Angles(0, math.pi / 2, 0) })
					local needle = S.part({ size = Vector3.new(0.25, 2.5, 0.15), color = Color3.fromRGB(30, 30, 35), life = 3.6 })
					st.parts = { rim, face, needle }
					S.loop(function(dt, t)
						if not needle.Parent then
							return false
						end
						needle.CFrame = cf * CFrame.Angles(0, 0, st.ang) * CFrame.new(0, 1.1, -0.35)
						return S.alive(rec)
					end, 3.6)
					S.say(ctr + UP * 4, "BELLO...", SUN, 0.5)
					S.show("spot", P, { c = SUN, r = 2.5, dur = 0.5 })
				end },
				{ 0.75, function()
					if not st.P then
						return
					end
					needleTo(0.45)
					S.say(st.ctr + UP * 4, "VARIABILE...", FACE, 0.5)
					S.show("smoke", st.P + UP * 7, { c = Color3.fromRGB(210, 215, 225), n = 4, r = 2 })
					S.warn(st.P, 4, 0.6, RAIN)
				end },
				-- PIOGGIA: scroscio che bagna e rallenta
				{ 1.35, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					needleTo(-0.45)
					S.show("label", st.ctr + UP * 4, { tx = "PIOGGIA!", c = RAIN, size = 1 })
					for i = 1, 8 do
						local a = i * math.pi / 4
						local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1 + (i % 3))
						local dr = S.part({ size = Vector3.new(0.15, 1, 0.15), color = RAIN, neon = true, transp = 0.2, life = 0.5, cf = CFrame.new(p + UP * 7) })
						S.anim(0.3, function(x)
							if dr.Parent then
								dr.CFrame = CFrame.new(p + UP * (7 - 6.5 * x))
							end
						end)
					end
					S.hit(u, P, 4, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = rec })
					S.warn(P, 4.5, 0.8, STORM)
				end },
				-- TEMPESTA!!
				{ 1.8, function()
					if st.P then
						needleTo(-1.35, 0.4)
						S.show("tint", st.parts and st.parts[2] or st.P, { c = STORM, dur = 0.6 })
					end
				end },
				{ 2.15, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					S.show("label", st.ctr + UP * 4, { tx = "TEMPESTA!!", c = STORM, size = 1.3 })
					S.fx("bolt", { big = true, c = STORM, from = st.ctr, to = P })
					S.flash(P, STORM, 7)
					S.shake(P, 1)
					S.hit(u, P, 4.5, 9 * k, { knock = 20, up = 10, stun = 1, fx = item.fx, bag = rec })
				end },
				-- la lancetta torna su BELLO
				{ 2.9, function()
					if not st.P then
						return
					end
					needleTo(1.3, 0.4)
					S.say(st.ctr + UP * 4, "...BELLO!", SUN, 0.6)
				end },
				{ 3.4, function()
					for i = 1, #(st.parts or {}) do
						S.fade(st.parts[i], 0.3)
					end
				end },
			})
		end,
	}
end
