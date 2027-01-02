-- MORSA (stella I, trap): la trappola che stringe il piede resta. In piu' attorno al nemico spunta una morsa
-- da banco gigante: le due ganasce ai lati, la vite in mezzo e la leva che gira da sola, "CRIC... CRIC...
-- CRIC...". A ogni giro le ganasce si avvicinano di uno scatto; all'ultimo lo stringono: "STRETTO!".
-- Poi la molla della vite salta e le ganasce si spalancano lanciandolo in aria: "SBANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(110, 115, 125)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local blue = item.colors[1] or Color3.fromRGB(40, 90, 200)
			local iron = item.colors[2] or IRON
			local c = G.fxColor(item.fx, blue)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local st = { gap = 6 * sz, crank = 0 }
				local jawL = S.part({ size = Vector3.new(1.4, 4, 4) * sz, color = blue, mat = "Metal", life = 3.4 })
				local jawR = S.part({ size = Vector3.new(1.4, 4, 4) * sz, color = blue, mat = "Metal", life = 3.4 })
				local padL = S.part({ size = Vector3.new(0.3, 2.6, 3.6) * sz, color = iron, mat = "DiamondPlate", life = 3.4 })
				local padR = S.part({ size = Vector3.new(0.3, 2.6, 3.6) * sz, color = iron, mat = "DiamondPlate", life = 3.4 })
				local screw = S.part({ shape = "Cylinder", size = Vector3.new(16 * sz, 0.7, 0.7), color = iron, mat = "Metal", life = 3.4 })
				local lever = S.part({ size = Vector3.new(0.4, 5 * sz, 0.4), color = iron, mat = "Metal", life = 3.4 })
				S.warn(P, 4 * sz, 1.6, c)
				S.loop(function(dt, t)
					if not jawL.Parent then
						return false
					end
					local rise = math.min(1, t / 0.3)
					local base = S.face(P + UP * (2 * sz * rise - 2 * sz * (1 - rise)), d)
					local g = st.gap
					jawL.CFrame = base * CFrame.new(-g - 0.7 * sz, 0, 0)
					jawR.CFrame = base * CFrame.new(g + 0.7 * sz, 0, 0)
					padL.CFrame = base * CFrame.new(-g + 0.15, 0, 0)
					padR.CFrame = base * CFrame.new(g - 0.15, 0, 0)
					screw.CFrame = base * CFrame.new(0, 1.2 * sz, 0) * CFrame.Angles(st.crank, 0, 0)
					lever.CFrame = base * CFrame.new(g + 8 * sz, 1.2 * sz, 0) * CFrame.Angles(st.crank, 0, 0)
					return t < 3.3
				end, 3.4)
				local gaps = { 4.5 * sz, 3 * sz, 1.4 * sz }
				for i = 1, 3 do
					G.after(0.35 + (i - 1) * 0.45, function()
						if not (S.alive(rec) and u.alive and jawL.Parent) then
							return
						end
						local g0 = st.gap
						local c0 = st.crank
						S.show("label", P + side * (g0 + 8 * sz) + UP * 5, { tx = "CRIC...", c = iron, size = 0.7 })
						S.anim(0.25, function(a)
							st.gap = g0 + (gaps[i] - g0) * S.ease.out(a)
							st.crank = c0 + a * math.pi
						end)
						if i == 3 then
							S.show("label", P + UP * 6, { tx = "STRETTO!", c = c, size = 1.3 })
							S.shake(P, 0.6)
							local _, list = S.hit(u, P, 3.2 * sz, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								S.status(list[j].u, "glue", 0.8)
							end
						elseif i == 2 then
							S.hit(u, P, 3.2 * sz, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = rec })
						end
					end, "morsa cric")
				end
				-- la molla salta: SBANG!
				G.after(1.95, function()
					if not (S.alive(rec) and u.alive and jawL.Parent) then
						return
					end
					S.warn(P, 4 * sz, 0.5, Color3.fromRGB(255, 230, 90))
					S.say(P + UP * 4, "...TOING?", iron, 0.5)
				end, "morsa avviso")
				G.after(2.5, function()
					if not (S.alive(rec) and u.alive and jawL.Parent) then
						return
					end
					S.anim(0.2, function(a)
						st.gap = 1.4 * sz + 6 * sz * S.ease.back(a)
						st.crank = st.crank - 0.6
					end)
					S.show("label", P + UP * 7, { tx = "SBANG!", c = Color3.fromRGB(255, 230, 90), size = 1.4 })
					S.fx("pop", { c = c, pos = P + UP, r = 4 })
					S.hit(u, P, 4 * sz, 4 * k, { knock = 8, up = 20, fx = item.fx, bag = rec })
					local list = { jawL, jawR, padL, padR, screw, lever }
					for j = 1, #list do
						S.fade(list[j], 0.6)
					end
				end, "morsa sbang")
			end, "morsa")
		end,
	}
end
