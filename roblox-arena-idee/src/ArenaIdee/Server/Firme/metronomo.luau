-- METRONOMO (stella H, trap): le trappole "a tempo" si posano come sempre. In piu' accanto al nemico spunta
-- un metronomo gigante e l'asta comincia a battere il tempo sbattendo a terra a destra e a sinistra:
-- "TIC!" "TAC!". Prima di ogni colpo si illumina la striscia dove cadra'. Il pesetto scivola giu' e il
-- ritmo accelera, fino al "PRESTO!" finale che stordisce. Poi l'asta si ferma dritta: "FINE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 95, 55)
	local GOLD = Color3.fromRGB(240, 195, 70)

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
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local wood = item.colors[1] or WOOD
			local gold = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, gold)
			local L = 12 * sz
			local st = { th = 0, w = 0.8 }
			local body = S.part({ shape = "Wedge", size = Vector3.new(3 * sz, 3 * sz, 2.4 * sz), color = wood, mat = "Wood", life = 3.8, transp = 1 })
			local rod = S.part({ size = Vector3.new(0.4, L, 0.4), color = gold, mat = "Metal", life = 3.8, transp = 1 })
			local weight = S.part({ size = Vector3.new(1.4, 1.2, 1.4) * sz, color = gold, mat = "Metal", life = 3.8, transp = 1 })
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local B = S.ground(P + S.face(P, d).RightVector * 6 * sz)
					st.F = S.face(B, d)
					body.Transparency = 0
					rod.Transparency = 0
					weight.Transparency = 0
					S.fx("spawn", { c = gold, pos = B, r = 3 })
					S.loop(function(dt, t)
						if not rod.Parent then
							return false
						end
						local F = st.F
						body.CFrame = F * CFrame.new(0, 1.5 * sz, 0) * CFrame.Angles(0, math.rad(90), 0)
						local pv = F * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, st.th)
						rod.CFrame = pv * CFrame.new(0, L / 2, 0)
						weight.CFrame = pv * CFrame.new(0, L * st.w, 0)
						return t < 3.5
					end, 3.6)
					-- i battiti: lato +1 = verso il nemico, -1 = dall'altra parte
					local beats = { { 1.1, 1 }, { 1.7, -1 }, { 2.2, 1 }, { 2.6, -1 }, { 3.0, 1 } }
					local prev = 0
					for i = 1, #beats do
						local T, sd = beats[i][1] - 0.25, beats[i][2]
						local wT = T - 0.6
						local fromT = (i == 1) and 0.3 or (beats[i - 1][1] - 0.25 + 0.05)
						local tip = S.ground(B - st.F.RightVector * sd * L)
						local mid = (B + tip) / 2
						local last = (i == #beats)
						G.after(wT, function()
							S.part({ size = Vector3.new(L, 0.1, (last and 4.4 or 3.4) * sz), color = c, neon = true, transp = 0.5,
								life = T - wT, cf = S.face(mid + UP * 0.08, d) })
						end, "metronomo striscia")
						local a0 = prev
						local a1 = sd * math.rad(82)
						prev = a1
						G.after(fromT, function()
							S.anim(T - fromT, function(a)
								st.th = a0 + (a1 - a0) * a * a
								st.w = 0.8 - 0.45 * ((i - 1 + a) / #beats)
							end)
						end, "metronomo asta")
						G.after(T, function()
							if not (u.alive and rod.Parent) then
								return
							end
							local tx = last and "PRESTO!" or ((sd > 0) and "TIC!" or "TAC!")
							S.show("label", tip + UP * 4, { tx = tx, c = c, size = last and 1.4 or 0.9 })
							S.shake(mid, last and 1 or 0.5)
							S.line(u, B, tip, (last and 2.2 or 1.7) * sz, (last and 7 or 4) * k,
								{ knock = last and 35 or 10, up = last and 20 or 0, slow = 1, stun = last and 1 or nil, fx = item.fx, bag = rec })
						end, "metronomo colpo")
					end
				end },
				{ 3.15, function()
					S.anim(0.3, function(a)
						st.th = st.th * (1 - a)
					end)
					if rod.Parent then
						S.say(rod, "FINE", c, 0.6)
					end
				end },
				{ 3.45, function()
					for _, p in ipairs({ body, rod, weight }) do
						if p.Parent then
							S.fade(p, 0.3)
						end
					end
				end },
			})
		end,
	}
end
