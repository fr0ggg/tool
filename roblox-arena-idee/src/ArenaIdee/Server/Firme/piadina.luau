-- PIADINA (stella J, throw): la piadina boomerang parte e torna come sempre. In piu' una seconda piadina
-- GIGANTE vola sopra il nemico girando come un disco volante (cerchio a terra: l'avviso), si posa sotto i
-- suoi piedi e accanto spunta l'altra meta'. "PIEGA!": la meta' si alza e si chiude su di lui come un libro,
-- "CLAP!", e diventa un CRESCIONE col ripieno che schizza fuori. Poi si riapre di scatto: "SBOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(240, 215, 160)
	local SPOT = Color3.fromRGB(180, 120, 60)
	local GREEN = Color3.fromRGB(90, 170, 70)
	local RED = Color3.fromRGB(220, 60, 50)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cD = item.colors[1] or DOUGH
			local cS = item.colors[2] or SPOT
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 90))
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local R = 3.5 * sz
			local L = 3.8
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cD, mat = "Sand", life = L })
			local mark = S.part({ shape = "Cylinder", size = Vector3.new(0.32, R, R), color = cS, mat = "Sand", life = L })
			local flap = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cD, mat = "Sand", transp = 1, life = L })
			local st = { pos = G.pos(u) + UP * 3, spin = 0, fold = 0, show = false }
			local P, H, F
			S.loop(function(dt, t)
				if not (S.alive(rec) and disc.Parent) then
					return false
				end
				local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0) * Z90
				disc.CFrame = cf
				mark.CFrame = cf * CFrame.new(0.02, R * 0.3, 0)
				if st.show and H then
					flap.CFrame = H * CFrame.Angles(0, 0, st.fold) * CFrame.new(R, 0, 0) * Z90
				end
				return true
			end, L)
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local d0 = dir or S.dir(u)
					P = S.ground(e and G.pos(e) or (G.pos(u) + d0 * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = d0
					end
					-- cerniera della piega: accanto al nemico
					local base = CFrame.lookAt(P, P + d)
					H = base * CFrame.new(R, 0.45, 0)
					F = P
					S.warn(P, R + 0.5, 1.55, c)
					S.say(disc, "VUUUM!", cD, 0.6)
					local from = st.pos
					S.anim(0.5, function(a)
						st.pos = from:Lerp(P + UP * 8, a) + UP * (4 * 4 * a * (1 - a))
					end)
					S.anim(1.0, function(a, dt)
						st.spin = st.spin + dt * 14
					end)
				end },
				{ 1.25, function()
					if not (S.alive(rec) and P) then
						return
					end
					local top = st.pos
					S.anim(0.2, function(a)
						st.pos = top:Lerp(F + UP * 0.2, a * a)
					end, function()
						S.fx("thud", { pos = F, r = 3 })
					end)
					flap.Transparency = 0
					st.show = true
					S.say(flap, "PIEGA!", cD, 0.7)
				end },
				{ 1.55, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.anim(0.22, function(a)
						st.fold = math.pi * a * a
					end, function()
						S.show("label", F + UP * 5, { tx = "CLAP!", c = cD, size = 1.3 })
						S.shake(F, 0.5)
						if u.alive then
							S.hit(u, F, R + 0.5, 10 * k, { knock = 2, stun = 0.7, fx = item.fx, bag = rec })
						end
						S.show("confetti", F + UP * 1.5, { c = GREEN, c2 = RED, n = 14 })
						S.show("label", F + UP * 8, { tx = "CRESCIONE!", c = c, size = 1 })
					end)
				end },
				{ 2.3, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.warn(F, R + 0.5, 0.6, c)
				end },
				{ 2.9, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.anim(0.15, function(a)
						st.fold = math.pi * (1 - a)
					end)
					S.show("label", F + UP * 6, { tx = "SBOING!", c = cS, size = 1.1 })
					S.hit(u, F, R + 0.5, 4 * k, { knock = 6, up = 34, fx = item.fx, bag = rec })
				end },
				{ 3.3, function()
					S.fade(disc, 0.4)
					S.fade(mark, 0.4)
					S.fade(flap, 0.4)
				end },
			})
		end,
	}
end
