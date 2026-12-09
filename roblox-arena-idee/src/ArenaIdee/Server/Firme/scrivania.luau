-- SCRIVANIA (stella J, build): il fortino di scrivania resta. In piu' accanto al nemico spunta da terra
-- un'enorme LAMPADA DA TAVOLO snodata che allunga il collo come un uccello curioso: il cono di luce lo
-- segue ovunque ("SOTTO ESAME!"), poi si ferma (il cerchio e' l'avviso) e la testa della lampada lo becca
-- due volte, "TOC! TOC!". Alla fine la lampadina si scalda a tutta e fa "FLASH!": luce che stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(70, 150, 220)
	local DARK = Color3.fromRGB(40, 40, 48)
	local BULB = Color3.fromRGB(255, 240, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cL = item.colors[3] or STEEL
			local c = G.fxColor(item.fx, BULB)
			local L = 4
			local foot = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.2, 3.2), color = cL, mat = "Metal", life = L })
			local arm1 = S.part({ size = Vector3.new(0.5, 6, 0.5), color = cL, mat = "Metal", life = L })
			local arm2 = S.part({ size = Vector3.new(0.5, 5, 0.5), color = cL, mat = "Metal", life = L })
			local knee = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DARK, mat = "Metal", life = L })
			local shade = S.part({ size = Vector3.new(2.4, 1.4, 2.8), color = cL, mat = "Metal", life = L })
			local bulb = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = BULB, neon = true, life = L })
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6, 6), color = BULB, neon = true, transp = 1, life = L, shadow = false })
			-- t1 = inclinazione del braccio basso, a2 = angolo assoluto del braccio alto
			local st = { B = nil, d = dir, y = -13, t1 = 0.3, a2 = 1.75, glow = 0 }
			local function head()
				local base = S.face(st.B + UP * st.y, st.d)
				local c1 = base * CFrame.new(0, 0.6, 0) * CFrame.Angles(-st.t1, 0, 0)
				local c2 = c1 * CFrame.new(0, 6, 0) * CFrame.Angles(-(st.a2 - st.t1), 0, 0)
				return base, c1, c2, c2 * CFrame.new(0, 5, 0) * CFrame.Angles(st.a2, 0, 0)
			end
			S.loop(function(dt, t)
				if not shade.Parent then
					return false
				end
				if not st.B then
					return true
				end
				if st.track and st.track.alive then
					local f = G.flatDir(st.B, G.pos(st.track))
					if f.Magnitude > 0.5 then
						st.d = f
					end
				end
				local base, c1, c2, h = head()
				foot.CFrame = base * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
				arm1.CFrame = c1 * CFrame.new(0, 3, 0)
				knee.CFrame = c1 * CFrame.new(0, 6, 0)
				arm2.CFrame = c2 * CFrame.new(0, 2.5, 0)
				shade.CFrame = h * CFrame.new(0, 0.3, -0.3)
				bulb.CFrame = h * CFrame.new(0, -0.5, -0.3)
				local s = 1.3 + st.glow * 1.2
				bulb.Size = Vector3.new(s, s, s)
				local g = S.ground(bulb.Position)
				disc.CFrame = CFrame.new(g + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
				return true
			end, L)
			local H
			local function peck(n)
				if not (S.alive(rec) and u.alive and H) then
					return
				end
				S.anim(0.12, function(a)
					st.t1 = 0.3 + 0.3 * a
					st.a2 = 1.75 + 0.55 * a
				end, function()
					S.show("label", H + UP * 5, { tx = "TOC!", c = cL, size = 0.9 + n * 0.1 })
					S.hit(u, H, 3.5, 4 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = rec })
					S.anim(0.25, function(a)
						st.t1 = 0.6 - 0.3 * a
						st.a2 = 2.3 - 0.55 * a
					end)
				end)
			end
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d0 = G.flatDir(G.pos(u), P)
					if d0.Magnitude < 0.5 then
						d0 = dir
					end
					st.d = d0
					st.B = S.ground(P - d0 * 6.7)
					st.track = e
					S.anim(0.35, function(a)
						st.y = -13 * (1 - S.ease.back(a))
					end)
					S.show("label", st.B + UP * 9, { tx = "CLIC!", c = c, size = 0.8 })
				end },
				{ 0.5, function()
					if not st.B then
						return
					end
					disc.Transparency = 0.55
					S.say(shade, "SOTTO ESAME!", c, 0.8)
				end },
				{ 1.0, function()
					if not (st.B and u.alive) then
						return
					end
					st.track = nil
					H = S.ground(st.B + st.d * 7)
					S.warn(H, 3.5, 0.6, c)
				end },
				{ 1.6, function()
					peck(1)
					if H then
						S.warn(H, 3.5, 0.6, c)
					end
				end },
				{ 2.2, function()
					peck(2)
					if H then
						S.warn(H, 4.5, 0.8, Color3.new(1, 1, 1))
						S.anim(0.8, function(a)
							st.glow = a
						end)
					end
				end },
				{ 3.0, function()
					if not (S.alive(rec) and u.alive and H) then
						return
					end
					S.show("flash", H + UP * 3, { c = BULB, r = 9 })
					S.show("label", H + UP * 6, { tx = "FLASH!", c = c, size = 1.3 })
					S.flash(H + UP * 2, BULB, 7)
					S.hit(u, H, 4.5, 7 * k, { knock = 20, up = 10, stun = 1.2, fx = item.fx, bag = rec })
					st.glow = 0
				end },
				{ 3.4, function()
					S.anim(0.5, function(a)
						st.y = -13 * a * a
					end)
					S.fade(disc, 0.3)
				end },
			})
		end,
	}
end
