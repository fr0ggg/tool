-- MARCHINGEGNO (stella I, strike): davanti a te si monta una reazione a catena. L'ingranaggio gira ("TIC
-- TAC..."), una biglia scende dallo scivolo e va a suonare un campanello: "DLIN!". Il campanello sveglia
-- l'UCCELLINO BEVITORE gigante spuntato accanto al nemico, quello di vetro che dondola su e giu' sul suo
-- perno: "GLU?". Comincia a beccare, "TOC! TOC!" (il cerchio e' l'avviso), poi si carica all'indietro e fa
-- la sua grande inchinata: "GLUUUP!", una beccata che lo spedisce via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local COPPER = Color3.fromRGB(200, 120, 70)
	local GLASS = Color3.fromRGB(120, 200, 255)
	local RED = Color3.fromRGB(230, 60, 60)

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
			local k = S.mul(item)
			local wood = item.colors[2] or WOOD
			local copper = item.colors[1] or COPPER
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
			local d0 = dir or S.dir(u)
			local O = S.ground(G.pos(u) + d0 * 3)
			local L = 3.6
			local gear = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = copper, mat = "Metal", life = L,
				cf = S.face(O - d0 * 1.5 + UP * 3.4, d0) })
			S.part({ shape = "Wedge", size = Vector3.new(1.4, 2.2, 4), color = wood, mat = "Wood", life = L, cf = S.face(O + UP * 1.1, d0) })
			local marble = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GLASS, mat = "Glass", life = L })
			local B = O + d0 * 3.4
			S.part({ size = Vector3.new(0.25, 2.4, 0.25), color = copper, mat = "Metal", life = L, cf = CFrame.new(B + UP * 1.2) })
			local bell = S.part({ shape = "Ball", size = Vector3.new(1.3, 1, 1.3), color = Color3.fromRGB(250, 210, 70), mat = "Metal", life = L,
				cf = CFrame.new(B + UP * 2.6) })
			S.spin(gear, 3, 2, "x")
			S.say(gear, "TIC TAC...", copper, 0.9)
			-- l'uccellino: zampe, tubo di vetro, bulbo, testa rossa e becco
			local bird, st = nil, { th = 0, up = 0 }
			local P, side, Pv = nil, nil, nil
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (O + d0 * 16))
					local d = G.flatDir(O, P)
					if d.Magnitude > 0.1 then
						d0 = d
					end
					side = Vector3.new(-d0.Z, 0, d0.X)
					Pv = P + side * 4.6 + UP * 5
					bird = {
						legA = S.part({ size = Vector3.new(0.35, 5.2, 0.35), color = wood, mat = "Wood", life = L }),
						legB = S.part({ size = Vector3.new(0.35, 5.2, 0.35), color = wood, mat = "Wood", life = L }),
						tube = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.6, 0.6), color = GLASS, mat = "Glass", transp = 0.3, life = L }),
						bulb = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = GLASS, mat = "Glass", transp = 0.2, life = L }),
						head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = item.colors[3] or RED, life = L }),
						beak = S.part({ shape = "Wedge", size = Vector3.new(0.6, 0.6, 1.4), color = Color3.fromRGB(255, 200, 60), life = L }),
					}
					local base = Pv - UP * 5
					bird.legA.CFrame = CFrame.lookAt(base + side * 0.8 + d0 * 1.3 + UP * 2.5, Pv) * CFrame.Angles(math.pi / 2, 0, 0)
					bird.legB.CFrame = CFrame.lookAt(base + side * 0.8 - d0 * 1.3 + UP * 2.5, Pv) * CFrame.Angles(math.pi / 2, 0, 0)
					S.fx("build", { c = wood, pos = base, r = 2 })
					S.loop(function(dt, t)
						if not bird.tube.Parent then
							return false
						end
						local th = st.th + math.sin(t * 5) * 0.12 * st.up
						local ax = UP * math.cos(th) - side * math.sin(th)
						local headP = Pv + ax * 4.8
						bird.tube.CFrame = CFrame.lookAt(Pv + ax * 1.2, headP) * CFrame.Angles(0, math.pi / 2, 0)
						bird.bulb.CFrame = CFrame.new(Pv - ax * 2.4)
						bird.head.CFrame = CFrame.new(headP)
						bird.beak.CFrame = CFrame.lookAt(headP - side * 1.1, headP - side * 3) * CFrame.Angles(0, math.pi, 0)
						return S.alive(rec)
					end, L)
					S.warn(P, 3.6, 1.35, c)
					-- la biglia scende dallo scivolo e suona il campanello
					local A = O - d0 * 1.8 + UP * 2.6
					local Bm = O + d0 * 2.2 + UP * 0.6
					S.anim(0.4, function(a)
						marble.CFrame = CFrame.new(A:Lerp(Bm, a * a))
					end, function()
						S.fly(marble, Bm, B + UP * 2.6, 0.2, 1, function()
							S.show("label", B + UP * 4.5, { tx = "DLIN!", c = Color3.fromRGB(250, 210, 70), size = 0.9 })
							S.show("ring", B + UP * 2.6, { c = Color3.fromRGB(250, 210, 70), r = 3 })
							S.spin(bell, 1, 0.3, "z")
							S.fade(marble, 0.3)
						end)
					end)
				end },
				{ 0.95, function()
					if bird and bird.head.Parent then
						st.up = 1
						S.say(bird.head, "GLU?", item.colors[3] or RED, 0.6)
					end
				end },
			})
			local function peck(at, deep, dmg, tx, opts)
				S.seq({
					{ at, function()
						if not (bird and bird.head.Parent) then
							return
						end
						S.anim(0.18, function(a)
							st.th = deep * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = tx, c = c, size = 0.9 + deep * 0.2 })
							S.hit(u, P, opts.r, dmg * k, opts)
							S.anim(0.25, function(a)
								st.th = deep * (1 - S.ease.out(a))
							end)
						end)
					end },
				})
			end
			peck(1.25, 1.55, 4, "TOC!", { r = 3.6, knock = 4, stun = 0.3, fx = item.fx, bag = rec })
			peck(1.6, 1.55, 4, "TOC!", { r = 3.6, knock = 4, stun = 0.3, fx = item.fx, bag = rec })
			S.seq({
				{ 1.75, function()
					if not (S.alive(rec) and P and bird) then
						return
					end
					st.up = 0
					S.warn(P, 4.6, 0.8, c)
					S.say(bird.head, "UUUH...", c, 0.6)
					S.anim(0.5, function(a)
						st.th = -0.6 * S.ease.out(a)
					end)
				end },
				{ 2.35, function()
					if not (S.alive(rec) and P and bird) then
						return
					end
					S.anim(0.18, function(a)
						st.th = -0.6 + 2.7 * a * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "GLUUUP!", c = c, size = 1.4 })
						S.shake(P, 1)
						S.fx("quake", { pos = P, r = 6 })
						S.show("props", P + UP * 2, { mode = "ball", c = GLASS, c2 = copper, n = 8 })
						S.hit(u, P, 4.6, 12 * k, { knock = 26, up = 14, stun = 0.6, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.0, function()
					if bird then
						for _, p in pairs(bird) do
							S.fade(p, 0.5)
						end
					end
					S.fade(gear, 0.5)
					S.fade(bell, 0.5)
				end },
			})
		end,
	}
end
