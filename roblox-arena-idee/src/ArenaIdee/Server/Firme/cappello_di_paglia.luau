-- CAPPELLO DI PAGLIA (stella P, throw): lo lanci come un frisbee e ti torna in testa, come sempre. In piu' una
-- folata ne porta via uno gigante: cade di taglio e ROTOLA sulla tesa come una ruota lungo la striscia,
-- travolgendo il nemico ("ROTOLA!"). Arrivato sopra di lui si inclina e gira come una moneta che sta per
-- fermarsi, sempre piu' basso e sempre piu' veloce, "VRRRRR..." (il cerchio e' l'avviso), finche' si
-- schiaccia giu' di piatto: "CLAC!". Poi fa un salto e vola via: "IL MIO CAPPELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRAW = Color3.fromRGB(235, 205, 130)
	local RIBBON = Color3.fromRGB(220, 50, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STRAW
			local cR = item.colors[2] or RIBBON
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local A = O + d * 3
				local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 6, 6), color = cS, mat = "Fabric", life = L })
				local crown = S.part({ shape = "Cylinder", size = Vector3.new(2, 3, 3), color = cS, mat = "Fabric", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.55, 3.1, 3.1), color = cR, life = L })
				local bow = S.part({ size = Vector3.new(0.4, 0.8, 1.2), color = cR, life = L })
				local strip = S.part({ size = Vector3.new(2.4, 0.1, (P - A).Magnitude + 2), color = c, neon = true, transp = 0.5, life = 1.3 })
				strip.CFrame = CFrame.lookAt((A + P) / 2 + d + UP * 0.1, P + d + UP * 0.1)
				-- mode "roll": di taglio che rotola; "wob": inclinato che gira come una moneta
				local st = { mode = "roll", pos = A + UP * 9, roll = 0, tilt = 1.3, prec = 0, spin = 0, h = 0 }
				S.loop(function(dt, t)
					if not brim.Parent then
						return false
					end
					local hcf
					if st.mode == "roll" then
						hcf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, -math.pi / 2) * CFrame.Angles(0, st.roll, 0)
					else
						hcf = CFrame.new(P + UP * (0.2 + 3 * math.sin(st.tilt) + st.h)) * CFrame.Angles(0, st.prec, 0) * CFrame.Angles(st.tilt, 0, 0) * CFrame.Angles(0, st.spin, 0)
					end
					brim.CFrame = hcf * CFrame.Angles(0, 0, math.pi / 2)
					crown.CFrame = hcf * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
					band.CFrame = hcf * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					bow.CFrame = hcf * CFrame.new(1.6, 0.5, 0)
					return S.alive(rec)
				end, L)
				S.say(A + UP * 8, "CHE VENTO!", cR, 0.6)
				local a0 = A + UP * 9
				S.anim(0.4, function(a)
					st.pos = a0:Lerp(A + UP * 3, S.ease.bounce(a))
				end)
				S.warn(P, 3, 0.9, c)
				local seen = {}
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(A + UP * 6, "ROTOLA!", cS, 0.6)
						local last = A + UP * 3
						S.anim(0.6, function(a)
							local p = A:Lerp(P, a) + UP * 3
							st.roll = -(p - A - UP * 3).Magnitude / 3
							st.pos = p
							if u.alive then
								S.sweep(u, last, p, 2.8, 6 * k, { knock = 8, fx = item.fx, bag = rec }, seen)
							end
							last = p
						end)
					end },
					{ 1.35, function()
						st.mode = "wob"
						st.tilt = 1.25
						S.warn(P, 3.8, 1, c)
						S.say(P + UP * 7, "VRRRRR...", cS, 0.9)
						S.anim(1, function(a, dt)
							dt = dt or 0.016
							st.tilt = 1.25 * (1 - a) + 0.12 * a
							st.prec = st.prec + (3 + 30 * a) * dt
							st.spin = st.spin + 3 * dt
						end)
						S.show("ring", P + UP * 0.3, { c = cS, r = 4 })
					end },
					{ 2.4, function()
						st.tilt = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CLAC!", c = cR, size = 1.3 })
						S.fx("thud", { pos = P, r = 3.5 })
						S.show("props", P + UP, { c = cS, n = 8, mode = "wedge" })
						S.hit(u, P, 3.8, 9 * k, { knock = 6, stun = 1, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.say(P + UP * 5, "IL MIO CAPPELLO!", cR, 0.7)
						S.anim(0.6, function(a, dt)
							st.h = 10 * S.ease.out(a)
							st.prec = st.prec + 18 * (dt or 0.016)
						end)
						for _, p in ipairs({ brim, crown, band, bow }) do
							S.fade(p, 0.6)
						end
					end },
				})
			end, "cappello_di_paglia")
		end,
	}
end
