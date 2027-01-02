-- PORTINAIO (stella K, build): la porta che sbarra la strada a chi non abita qui resta. In piu' accanto al
-- nemico spunta il citofono, "DRIIN! CHI E'?", e sopra di lui arriva un mazzo gigante di chiavi che
-- tintinna. Il portinaio le prova una per una nella serratura che si disegna a terra (l'avviso):
-- "QUESTA NO..." (toc), "NEMMENO..." (toc), "ECCOLA!": la chiave giusta gira due volte, "CLIC-CLAC!",
-- e il nemico resta chiuso a chiave sul posto, stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(215, 175, 70)
	local DARK = Color3.fromRGB(30, 25, 22)
	local PANEL = Color3.fromRGB(190, 190, 195)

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
			local cK = item.colors[2] or BRASS
			local c = G.fxColor(item.fx, cK)
			local L = 3.9
			local keys = {}
			for i = 1, 3 do
				keys[i] = {
					shaft = S.part({ size = Vector3.new(0.35, 3, 0.35), color = cK, mat = "Metal", life = L, transp = 1 }),
					bow = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = cK, mat = "Metal", life = L, transp = 1 }),
					bit = S.part({ size = Vector3.new(0.7, 0.5, 0.25), color = cK, mat = "Metal", life = L, transp = 1 }),
				}
			end
			local ring = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cK, mat = "Metal", life = L, transp = 1 })
			local st = { rot = 0, key = 0, dip = 0, turn = 0 }
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.P = P
					local side = Vector3.new(-d.Z, 0, d.X)
					local panel = S.part({ size = Vector3.new(1.2, 2, 0.3), color = PANEL, mat = "Metal", life = 1.6, cf = S.face(P + side * 3.5 + UP * 2.5, -d) })
					S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(255, 220, 90), neon = true, life = 1.6, cf = panel.CFrame * CFrame.new(0, -0.3, -0.2) })
					S.say(panel, "DRIIN! CHI E'?", DARK, 0.9)
					S.show("glyphs", P + UP * 8, { tx = "CLINK", c = cK, n = 4 })
					ring.Transparency = 0
					for i = 1, 3 do
						keys[i].shaft.Transparency = 0
						keys[i].bow.Transparency = 0
						keys[i].bit.Transparency = 0
					end
					local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.8, 1.8), color = DARK, life = 3.4, cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
					local slot = S.part({ size = Vector3.new(0.8, 0.1, 1.8), color = DARK, life = 3.4, cf = S.face(P + UP * 0.06 + d * 1.2, d) })
					G.after(3.2, function()
						S.fade(hole, 0.2)
						S.fade(slot, 0.2)
					end, "portinaio")
					S.loop(function(dt, t)
						if not ring.Parent then
							return false
						end
						st.rot = st.rot + (dt or 0.03) * 1.5
						local R = P + UP * (8 + math.sin(t * 4) * 0.3)
						ring.CFrame = CFrame.new(R)
						for i = 1, 3 do
							local a = st.rot + i * math.pi * 2 / 3
							local top = R + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.3
							local tw = 0
							if i == st.key then
								top = top:Lerp(P + UP * 3.3, st.dip)
								tw = st.turn
							end
							local cf = CFrame.new(top) * CFrame.Angles(0, -a + tw, 0)
							keys[i].bow.CFrame = cf * CFrame.new(0, 0.5, 0)
							keys[i].shaft.CFrame = cf * CFrame.new(0, -1.5, 0)
							keys[i].bit.CFrame = cf * CFrame.new(0.45, -2.6, 0)
						end
						return S.alive(rec)
					end, L)
				end },
			})
			-- i tre tentativi: { inizio, colpo, raggio, danno, testo }
			local tries = { { 0.5, 1.2, 2.6, 3, "QUESTA NO..." }, { 1.4, 2.0, 2.6, 3, "NEMMENO..." }, { 2.2, 2.75, 3.2, 0, "ECCOLA!" } }
			for i = 1, 3 do
				local tr = tries[i]
				G.after(tr[1], function()
					if not (st.P and S.alive(rec)) then
						return
					end
					st.key, st.dip, st.turn = i, 0, 0
					S.warn(st.P, tr[3], (i == 3) and 0.8 or tr[2] - tr[1], c)
					S.anim(tr[2] - tr[1] - 0.05, function(a)
						st.dip = S.ease.inOut(a)
					end)
				end, "portinaio")
				G.after(tr[2], function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					S.show("label", P + UP * 5, { tx = tr[5], c = cK, size = 0.9 })
					if i < 3 then
						S.hit(u, P, tr[3], tr[4] * k, { knock = 5, fx = item.fx, bag = rec })
						S.anim(0.18, function(a)
							st.dip = 1 - a
						end)
						return
					end
					S.anim(0.25, function(a)
						st.turn = a * math.pi * 2
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6.5, { tx = "CLIC-CLAC!", c = cK, size = 1.4 })
						S.fx("pulse", { c = c, pos = P, r = 3.5 })
						S.shake(P, 0.6)
						S.hit(u, P, 3.2, 9 * k, { knock = 2, stun = 1.3, fx = item.fx, bag = rec })
					end)
				end, "portinaio")
			end
			G.after(3.4, function()
				S.fade(ring, 0.4)
				for i = 1, 3 do
					S.fade(keys[i].shaft, 0.4)
					S.fade(keys[i].bow, 0.4)
					S.fade(keys[i].bit, 0.4)
				end
			end, "portinaio")
		end,
	}
end
