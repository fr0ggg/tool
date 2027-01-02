-- PENNINO (stella K, melee): gli svolazzi che pungono restano. Al primo colpo e poi ogni quattro, sopra
-- il nemico si posa un PENNINO d'oro gigante: "BELLA GRAFIA...". Per terra si accende la riga e il
-- pennino ci scivola sopra in un solo tratto elegante, sottile-grosso-sottile, "SWISH!", lasciando una
-- riga d'inchiostro. Poi si alza, prende la mira ("E IL PUNTINO...") e si pianta giu': "PUNTO!", una
-- grossa goccia d'inchiostro che stordisce e appiccica.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(20, 20, 40)
	local GOLD = Color3.fromRGB(240, 195, 70)

	local function letter(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.nibBusy = G.now() + 3
		local k = S.mul(item)
		local cI = item.colors[1] or INK
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		G.after(0.15, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 12))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			-- la riga e' un po' di traverso, cosi' sembra calligrafia
			local way = (d + side * 0.5).Unit
			local A = P - way * 6
			local B = P + way * 4
			local L = 2.7
			local lane = S.part({ size = Vector3.new(2.6, 0.06, 10), color = c, neon = true, transp = 0.6, life = 0.7, cf = S.face((A + B) / 2 + UP * 0.08, way) })
			local blade = S.part({ shape = "Wedge", size = Vector3.new(0.25, 4.5, 1.8), color = cG, mat = "Metal", life = L })
			local slit = S.part({ size = Vector3.new(0.3, 2.4, 0.15), color = cI, life = L })
			local holder = S.part({ shape = "Cylinder", size = Vector3.new(4, 1, 1), color = cI, life = L })
			local stroke = S.part({ size = Vector3.new(0.3, 0.07, 0.2), color = cI, life = L + 0.4 })
			local st = { pos = A + UP * 7, len = 0, wdt = 0.3, tilt = 0.5 }
			S.loop(function(dt, t)
				if not blade.Parent then
					return false
				end
				local base = S.face(st.pos, way) * CFrame.Angles(st.tilt, 0, 0)
				blade.CFrame = base * CFrame.new(0, 2.25, 0) * CFrame.Angles(0, 0, math.pi) * CFrame.Angles(0, math.pi / 2, 0)
				slit.CFrame = base * CFrame.new(0, 1.4, 0.05)
				holder.CFrame = base * CFrame.new(0, 6.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
				if st.len > 0.1 then
					stroke.Size = Vector3.new(st.wdt, 0.07, st.len)
					stroke.CFrame = S.face(A + way * (st.len / 2) + UP * 0.05, way)
				end
				return t < L
			end, L)
			S.say(u.model, "BELLA GRAFIA...", cG, 0.8)
			S.warn(P, 2.5, 0.6, c)
			S.anim(0.4, function(a)
				st.pos = A + UP * (7 - 7 * S.ease.out(a))
			end)
			local seen = {}
			S.seq({
				{ 0.6, function()
					if not u.alive then
						return
					end
					S.show("label", A + UP * 5, { tx = "SWISH!", c = cG, size = 1 })
					local last = A
					S.anim(0.35, function(a)
						st.pos = A:Lerp(B, a)
						st.len = (B - A).Magnitude * a
						st.wdt = 0.3 + 1.6 * math.sin(a * math.pi)
						if not u.alive then
							return
						end
						S.sweep(u, last, st.pos, 1.8, 5 * k, { knock = 8, fx = item.fx, bag = w }, seen)
						last = st.pos
					end)
				end },
				{ 1.0, function()
					st.tilt = 0
					S.anim(0.3, function(a)
						st.pos = B:Lerp(P, a) + UP * 6 * S.ease.out(a)
					end)
					S.say(P + UP * 9, "E IL PUNTINO...", cI, 0.7)
					S.warn(P, 3, 0.65, c)
				end },
				{ 1.5, function()
					local top = st.pos
					S.anim(0.15, function(a)
						st.pos = top:Lerp(P, a * a)
					end)
				end },
				{ 1.65, function()
					if not u.alive then
						return
					end
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, 5.5, 5.5), color = cI, life = 1.2, cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
					S.show("label", P + UP * 6, { tx = "PUNTO!", c = cI, size = 1.4 })
					S.shake(P, 0.4)
					S.hit(u, P, 3, 9 * k, { knock = 6, stun = 0.5, slow = 1.2, fx = item.fx, bag = w })
				end },
				{ 2.0, function()
					S.anim(0.4, function(a)
						st.pos = P + UP * 9 * a * a
					end)
					S.fade(blade, 0.5)
					S.fade(slit, 0.5)
					S.fade(holder, 0.5)
					S.fade(stroke, 0.8)
				end },
			})
		end, "pennino")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.nibBusy or 0) then
				return
			end
			letter(ps, item, w)
		end,
	}
end
