-- RISONANZA (stella L, strike): accanto a te cade un diapason gigante e un martelletto lo colpisce:
-- "DIIING!". Vicino al nemico se ne pianta un secondo, gemello... che comincia a vibrare da solo, senza che
-- nessuno lo tocchi, sempre piu' forte: "MMMH... MMMMMMH!" (gli anelli che pulsano e il cerchio sono
-- l'avviso). Quando le due note si accordano trema tutto: "DOOONG!", un'onda che stordisce e lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 225, 240)
	local SKY = Color3.fromRGB(120, 200, 255)
	local WOOD = Color3.fromRGB(150, 100, 60)

	-- un diapason: due rebbi, la curva in basso e il manico
	local function fork(col, z)
		return {
			l = S.part({ size = Vector3.new(0.5, 4.5, 0.5) * z, color = col, mat = "Metal", life = 3.4 }),
			r = S.part({ size = Vector3.new(0.5, 4.5, 0.5) * z, color = col, mat = "Metal", life = 3.4 }),
			b = S.part({ size = Vector3.new(2.1, 0.5, 0.5) * z, color = col, mat = "Metal", life = 3.4 }),
			s = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.45, 0.45) * z, color = col, mat = "Metal", life = 3.4 }),
		}
	end
	local function placeFork(f, base, face, vib, z)
		local cf = CFrame.lookAt(base, base + face)
		f.s.CFrame = cf * CFrame.new(0, 1.1 * z, 0) * CFrame.Angles(0, 0, math.pi / 2)
		f.b.CFrame = cf * CFrame.new(0, 2.4 * z, 0)
		f.l.CFrame = cf * CFrame.new(-(0.8 + vib) * z, 4.6 * z, 0)
		f.r.CFrame = cf * CFrame.new((0.8 + vib) * z, 4.6 * z, 0)
	end
	local function fadeFork(f)
		S.fade(f.l, 0.3)
		S.fade(f.r, 0.3)
		S.fade(f.b, 0.3)
		S.fade(f.s, 0.3)
	end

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
			local cF = item.colors[1] or STEEL
			local c = G.fxColor(item.fx, item.colors[2] or SKY)
			local d0 = S.dir(u)
			local side = Vector3.new(-d0.Z, 0, d0.X)
			local A = S.ground(G.pos(u) + side * 4 + d0 * 2)
			local fA = fork(cF, z)
			local fB = fork(cF, z)
			local mallet = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = WOOD, mat = "Wood", life = 1.5 })
			local st = { aY = 10, bY = 30, va = 0, vb = 0, swing = -1.2, on = true }
			local B, P = A + side * 200, A
			local face = d0
			S.loop(function(dt, t)
				if not (st.on and fA.l.Parent) then
					return false
				end
				placeFork(fA, A + UP * st.aY, d0, math.sin(t * 60) * 0.12 * st.va, z)
				placeFork(fB, B + UP * st.bY, face, math.sin(t * 60) * 0.18 * st.vb, z)
				if mallet.Parent then
					mallet.CFrame = CFrame.new(A + UP * 5.6 * z) * CFrame.lookAt(Vector3.new(), d0).Rotation * CFrame.Angles(0, st.swing, 0) * CFrame.new(0, 0, -2.4 * z)
				end
				return t < 3.4
			end, 3.4)
			S.anim(0.25, function(a)
				st.aY = 10 * (1 - a)
			end)
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = d0
					end
					face = -d
					B = P + Vector3.new(-d.Z, 0, d.X) * 3.5
					S.anim(0.25, function(a)
						st.bY = 14 * (1 - S.ease.out(a))
					end, function()
						S.fx("thud", { pos = B, r = 2 })
					end)
				end },
				{ 0.3, function()
					S.anim(0.12, function(a)
						st.swing = -1.2 + 1.2 * a
					end)
				end },
				{ 0.42, function()
					S.show("label", A + UP * 8, { tx = "DIIING!", c = c, size = 1.1 })
					S.show("ring", A + UP * 4, { c = c, r = 6 })
					st.va = 1
					S.fade(mallet, 0.3)
				end },
				{ 0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local R = 8 * z
					S.warn(P, R, 1.25, c)
					S.say(B + UP * 7, "MMMH...", c, 0.6)
					S.anim(1.2, function(a)
						st.vb = a * a * 2.2
					end)
					for i = 1, 3 do
						G.after(i * 0.35, function()
							if S.alive(rec) then
								S.show("ring", P + UP * 0.5, { c = c, r = R * (0.4 + i * 0.2) })
							end
						end, "risonanza onda")
					end
				end },
				{ 1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(B + UP * 8, "MMMMMMH!", c, 0.6)
					S.show("shake", P, { r = 16, size = 0.4 })
					S.hit(u, P, 8 * z, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				end },
				{ 1.95, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 9, { tx = "DOOONG!", c = c, size = 1.5 })
					S.show("ring", P + UP, { c = c, r = 10 * z, n = 3 })
					S.shake(P, 1)
					S.hit(u, P, 8 * z, 12 * k, { knock = 16, up = 12, stun = 1, fx = item.fx, bag = rec })
				end },
				{ 2.4, function()
					st.va = 0
					st.vb = 0
					fadeFork(fA)
					fadeFork(fB)
				end },
				{ 2.8, function()
					st.on = false
				end },
			})
		end,
	}
end
