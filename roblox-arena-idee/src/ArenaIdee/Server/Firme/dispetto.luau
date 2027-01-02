-- DISPETTO (stella O, throw): il sassolino dispettoso che fa la curva e rimbalza resta. In piu' arriva il
-- suo fratellino birichino, una pallina arancione col sorrisetto, che srotola sotto i piedi del nemico un
-- bel TAPPETINO "BENVENUTO!" (il tappeto e il cerchio sono l'avviso). Afferra le frange, "HIHI... UNO...
-- DUE...", e "ZAC!": glielo tira via da sotto i piedi! Il nemico fa una capriola all'indietro, "PATAPUM!",
-- e il birichino scappa ridendo col tappeto in testa come un mantello.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local PINK = Color3.fromRGB(240, 110, 160)
	local FRINGE = Color3.fromRGB(250, 240, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local cR = item.colors[2] or PINK
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local L = 2.9
				local rug = S.part({ size = Vector3.new(3.6, 0.15, 0.2), color = cR, mat = "Fabric", life = L })
				local frA = S.part({ size = Vector3.new(3.8, 0.12, 0.4), color = FRINGE, mat = "Fabric", life = L })
				local frB = S.part({ size = Vector3.new(3.8, 0.12, 0.4), color = FRINGE, mat = "Fabric", life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cO, life = L })
				local eyeA = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.new(0, 0, 0), life = L })
				local eyeB = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.new(0, 0, 0), life = L })
				local grin = S.part({ size = Vector3.new(0.7, 0.15, 0.1), color = Color3.fromRGB(120, 30, 40), life = L })
				-- len = quanto e' srotolato il tappeto, off = di quanto e' stato tirato, flip = capriola
				local st = { len = 0, off = 0, flip = 0, bp = G.pos(u) + d * 2, cape = false }
				S.loop(function(dt, t)
					if not rug.Parent then
						return false
					end
					local l = 5 * st.len + 0.2
					local centre = P + UP * 0.1 + d * (2.5 - l / 2 + st.off)
					local cf = CFrame.lookAt(centre, centre + d)
					if st.cape then
						cf = CFrame.lookAt(st.bp + UP * 1.2, st.bp + UP * 1.2 + d) * CFrame.Angles(-1.2, 0, 0) * CFrame.new(0, 0, 1.4)
						l = 3
					end
					cf = cf * CFrame.Angles(st.flip, 0, 0)
					rug.Size = Vector3.new(3.6, 0.15, l)
					rug.CFrame = cf
					frA.CFrame = cf * CFrame.new(0, 0, -l / 2)
					frB.CFrame = cf * CFrame.new(0, 0, l / 2)
					local hop = math.abs(math.sin(t * 10)) * 0.5
					local bcf = CFrame.lookAt(st.bp + UP * (0.8 + hop), P + UP * (0.8 + hop))
					ball.CFrame = bcf
					eyeA.CFrame = bcf * CFrame.new(-0.3, 0.3, -0.72)
					eyeB.CFrame = bcf * CFrame.new(0.3, 0.3, -0.72)
					grin.CFrame = bcf * CFrame.new(0, -0.2, -0.76) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.2)
					return true
				end, L)
				S.anim(0.35, function(a)
					st.len = S.ease.out(a)
					st.bp = (G.pos(u) + d * 2):Lerp(P + d * 3.4, a)
				end)
				S.show("label", P + UP * 5, { tx = "BENVENUTO!", c = cR, size = 0.8 })
				S.warn(P, 3, 0.95, c)
				S.seq({
					{ 0.4, function()
						S.say(ball, "HIHI... UNO...", cO, 0.3)
					end },
					{ 0.7, function()
						S.say(ball, "DUE...", cO, 0.25)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.off = 7 * a
							st.flip = a * 2.5
						end)
						st.bp = P + d * 6
						S.show("label", P + UP * 6, { tx = "ZAC!", c = cO, size = 1.2 })
						S.hit(u, P, 3, 6 * k, { knock = 6, up = 24, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "PATAPUM!", c = cR, size = 1 })
						S.fx("thud", { pos = P, r = 3 })
						S.show("glyphs", P + UP * 3, { tx = "*", c = cO, n = 5, mode = "spin" })
						st.cape = true
						st.flip = 0
						S.say(ball, "HIHIHI!", cO, 0.6)
						local from = st.bp
						local side = Vector3.new(-d.Z, 0, d.X)
						S.anim(1.2, function(a)
							st.bp = from + d * (6 * a) + side * math.sin(a * 9) * 2
						end)
					end },
					{ 2.4, function()
						for _, p in ipairs({ rug, frA, frB, ball, eyeA, eyeB, grin }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "dispetto")
		end,
	}
end
