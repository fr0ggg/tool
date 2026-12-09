-- JUKEBOX (stella H, build): il jukebox che cura resta. In piu' gli lanci una monetina ("DLIN!"), dalla
-- cima schizza fuori un disco gigante che rotola in piedi fino al nemico e li' si INCANTA: saltella sul
-- posto "LA-LA-LA... LA-LA-LA..." e a ogni salto fa tremare il cerchio (e a te ridà un po' di vita). Poi
-- spunta uno stivale che dà un calcione al jukebox, "TUNK!", e il disco scoppia in note: "PROSSIMO BRANO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 190)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local VINYL = Color3.fromRGB(25, 20, 30)
	local BOOT = Color3.fromRGB(120, 70, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			-- dove il comportamento normale mette il jukebox (3 passi davanti)
			local J = S.ground(G.pos(u) + u.root.CFrame.LookVector * 3)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[3] or PINK)
			local R = 2.6 * math.clamp(item.size or 1, 0.8, 1.4)
			local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = GOLD, mat = "Metal", life = 1 })
			S.fly(coin, G.pos(u) + UP * 2, J + UP * 6, 0.35, 3, function()
				S.remove(coin)
				S.say(J + UP * 7, "DLIN!", GOLD, 0.6)
			end, 3)
			local st = { roll = 0 }
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.35, R * 2, R * 2), color = VINYL, mat = "Glass", life = 4.2 })
			local lab = S.part({ shape = "Cylinder", size = Vector3.new(0.4, R * 0.8, R * 0.8), color = c, neon = true, life = 4.2 })
			local dot = S.part({ size = Vector3.new(0.45, 0.3, R * 0.6), color = Color3.new(1, 1, 1), life = 4.2 })
			local function put(p, d)
				if disc.Parent then
					local cf = S.face(p, d) * CFrame.Angles(st.roll, 0, 0)
					disc.CFrame = cf
					lab.CFrame = disc.CFrame
					dot.CFrame = cf * CFrame.new(0, 0, -R * 0.55)
				end
			end
			put(J + UP * 6, dir)
			local P, d
			S.seq({
				{ 0.4, function()
					local e = S.enemy(u, 50)
					P = e and S.ground(G.pos(e)) or S.ground(J + dir * 16)
					d = G.flatDir(J, P)
					S.warn(P, 5, 0.85, c)
					S.say(u.model, "LA MIA CANZONE!", c, 0.8)
					local A = J + UP * 6
					local B = P + UP * R
					S.anim(0.55, function(a)
						st.roll = st.roll - 0.5
						put(A:Lerp(B, a) + UP * (5 * 4 * a * (1 - a)), d)
					end)
				end },
			})
			-- il disco incantato salta sul posto: TUC! TUC! TUC!
			local WORDS = { "LA-LA-LA...", "LA-LA-LA...", "LA-LA-LA..." }
			local function skip(i)
				if not (S.alive(rec) and u.alive and P and disc.Parent) then
					return
				end
				S.say(P + UP * (R * 2 + 2), WORDS[i], c, 0.45)
				S.anim(0.4, function(a)
					st.roll = st.roll + 0.15
					put(P + UP * (R + 3 * math.sin(a * math.pi)), d)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("ring", P + UP * 0.3, { c = c, r = 5, dur = 0.4 })
					S.show("glyphs", P + UP * 3, { tx = "♪", c = c, n = 4, mode = "burst", dur = 0.6 })
					S.hit(u, P, 5, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = rec })
					G.heal(u, 3, u)
				end)
			end
			S.seq({
				{ 0.9, function() skip(1) end },
				{ 1.4, function() skip(2) end },
				{ 1.9, function()
					skip(3)
					if P then
						S.warn(P, 6, 0.75, GOLD)
					end
				end },
				-- lo stivale prende a calci il jukebox
				{ 2.15, function()
					if not (S.alive(rec) and u.alive and d) then
						return
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					local hip = J - side * 4 + UP * 4
					local leg = S.part({ size = Vector3.new(0.9, 3, 0.9), color = Color3.fromRGB(60, 70, 140), mat = "Fabric", life = 1 })
					local boot = S.part({ size = Vector3.new(1.3, 1, 2), color = BOOT, life = 1 })
					S.anim(0.45, function(a)
						local sw = (a < 0.6) and (-0.9 * a / 0.6) or (-0.9 + 2.4 * (a - 0.6) / 0.4)
						local cf = CFrame.lookAt(hip, hip + side) * CFrame.Angles(sw, 0, 0)
						leg.CFrame = cf * CFrame.new(0, -1.5, 0)
						boot.CFrame = cf * CFrame.new(0, -3.2, -0.5)
					end, function()
						S.show("label", J + UP * 7, { tx = "TUNK!", c = GOLD, size = 1 })
						S.shake(J, 0.6)
						S.fade(leg, 0.3)
						S.fade(boot, 0.3)
					end)
				end },
				{ 2.65, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PROSSIMO BRANO!", c = c, size = 1.2 })
					S.show("glyphs", P + UP * 3, { tx = "♪♫♪", c = c, n = 14, mode = "burst", dur = 1 })
					S.fx("nova", { c = c, pos = P, r = 6 })
					S.hit(u, P, 6, 7 * k, { knock = 35, up = 20, fx = item.fx, bag = rec })
					S.remove(disc)
					S.remove(lab)
					S.remove(dot)
				end },
			})
		end,
	}
end
