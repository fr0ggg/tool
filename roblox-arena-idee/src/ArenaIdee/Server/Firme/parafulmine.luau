-- PARAFULMINE (stella I, costruzione): la torretta di rame che scarica fulmini resta. In piu' sopra l'asta
-- si chiude una nuvoletta nera: "ECCOLO!", un fulmine cade sulla punta, l'asta lo beve e si accende tutta.
-- Poi la scarica va nella "messa a terra": un cavo di rame striscia sul prato fino al nemico (la scia e il
-- cerchio d'avviso) e la scossa corre lungo il cavo come una pallina di luce. "A TERRA!": il prato esplode.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ELEC = Color3.fromRGB(255, 240, 120)
	local COPPER = Color3.fromRGB(200, 110, 55)
	local CLOUD = Color3.fromRGB(50, 50, 65)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or ELEC)
			local cu = item.colors[1] or COPPER
			local B = S.ground(spot)
			local TOP = B + UP * (6 * math.clamp(item.size or 1, 0.8, 1.6))
			local st = {}
			-- la nuvoletta nera sopra l'asta
			local puffs = {}
			for i = 1, 3 do
				puffs[i] = S.part({ shape = "Ball", size = Vector3.new(4, 3, 4), color = CLOUD, transp = 0.15, life = 2.2,
					cf = CFrame.new(TOP + UP * 8 + Vector3.new((i - 2) * 2.5, (i % 2) * 0.6, 0)) })
			end
			S.say(TOP + UP * 11, "ECCOLO!", c, 0.7)
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 50)
					st.P = S.ground(e and G.pos(e) or B + (dir or Vector3.new(0, 0, -1)) * 16)
				end },
				-- il fulmine sulla punta: l'asta lo beve
				{ 0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("bolt", { big = true, c = c, from = TOP + UP * 8, to = TOP })
					S.flash(TOP, c, 6)
					S.show("label", TOP + UP * 3, { tx = "PRESO!", c = c, size = 1 })
					st.glow = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, transp = 0.2, life = 1.6, cf = CFrame.new(TOP) })
					S.anim(0.6, function(a)
						if st.glow.Parent then
							local s = 1 + a * 1.5 + math.sin(a * 30) * 0.2
							st.glow.Size = Vector3.new(s, s, s)
						end
					end)
					for i = 1, 3 do
						S.fade(puffs[i], 0.5)
					end
				end },
				-- il cavo della messa a terra striscia fino al nemico
				{ 0.85, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					local len = (P - B).Magnitude
					local segs = {}
					for i = 1, 8 do
						G.after(i * 0.05, function()
							if not S.alive(rec) then
								return
							end
							local a0, a1 = B:Lerp(P, (i - 1) / 8), B:Lerp(P, i / 8)
							local side = Vector3.new(-(a1 - a0).Z, 0, (a1 - a0).X).Unit * math.sin(i * 1.7) * 0.5
							local m = (a0 + a1) / 2 + side + UP * 0.2
							segs[i] = S.part({ size = Vector3.new(0.3, 0.3, len / 8 + 0.4), color = cu, mat = "Metal", life = 2.4, cf = CFrame.lookAt(m, m + (a1 - a0)) })
						end, "parafulmine")
					end
					S.warn(B:Lerp(P, 0.5), 2.5, 0.7, c)
					S.warn(P, 4.5, 1.1, c)
					st.segs = segs
				end },
				-- la scossa corre lungo il cavo
				{ 1.55, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					local ball = st.glow
					if not (ball and ball.Parent) then
						ball = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = c, neon = true, life = 1 })
					end
					local seen = {}
					local prev = B + UP * 0.5
					S.anim(0.4, function(a)
						local p = B:Lerp(P, a) + UP * 0.5
						if ball.Parent then
							ball.CFrame = CFrame.new(p)
						end
						S.sweep(u, prev, p, 1.5, 3 * k, { knock = 8, fx = item.fx, bag = rec }, seen)
						prev = p
					end, function()
						S.remove(ball)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "A TERRA!", c = c, size = 1.2 })
						S.show("bolt", P, { c = c })
						S.fx("spikes", { c = c, pos = P, r = 4 })
						S.shake(P, 1)
						S.hit(u, P, 4.5, 9 * k, { knock = 15, up = 12, stun = 0.7, fx = item.fx, bag = rec })
						for i = 1, #(st.segs or {}) do
							if st.segs[i] then
								S.fade(st.segs[i], 0.6)
							end
						end
					end)
				end },
			})
		end,
	}
end
