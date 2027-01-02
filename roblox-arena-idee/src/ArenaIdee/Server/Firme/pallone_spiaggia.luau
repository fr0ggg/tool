-- PALLONE DA SPIAGGIA (stella L, throw): il pallone che scaraventa via resta. In piu' sopra il nemico
-- cala un PALLONE GIGANTE che si apre a spicchi colorati come un fiore (il cerchio e' l'avviso), poi
-- "CLAP!": gli spicchi si richiudono e il nemico resta chiuso dentro. Il pallone rimbalza sul posto
-- "BOING! BOING!" e alla fine salta il tappo: "POP!", spicchi a raggiera e il nemico sparato via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 6
	local CAP = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(230, 40, 40), item.colors[2] or Color3.fromRGB(250, 210, 40), item.colors[3] or Color3.fromRGB(40, 110, 230) }
			local c = G.fxColor(item.fx, cols[2])
			local s = math.clamp(item.size or 1, 0.8, 1.3)
			local r, H = 2.6 * s, 5.6 * s
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local petals = {}
				for i = 1, N do
					petals[i] = S.part({ size = Vector3.new(2.9 * s, H, 0.35), color = (i % 2 == 0) and CAP or cols[(i % 3) + 1], life = 3.4 })
				end
				local cap = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * s, color = CAP, life = 3.4 })
				local st = { y = 16, open = 0, spin = 0, free = false }
				S.loop(function(dt, t)
					if not cap.Parent then
						return false
					end
					if st.free then
						return false
					end
					local base = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.spin, 0)
					for i = 1, N do
						local a = i * 2 * math.pi / N
						local tilt = st.open * 1.25 - 0.18
						petals[i].CFrame = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(-tilt, 0, 0) * CFrame.new(0, H / 2, 0)
					end
					cap.CFrame = base * CFrame.new(0, H * (1 - st.open * 0.5) + 0.4, 0)
					return S.alive(rec)
				end, 3.4)
				S.say(u.model, "PALLONEEE!", cols[1], 0.7)
				S.warn(P, r + 1, 1.0, c)
				S.anim(0.8, function(a)
					st.y = 16 - 16 * S.ease.out(a)
					st.open = math.min(1, a * 1.6)
					st.spin = a * 3
				end)
				S.seq({
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.open = 1 - a
						end)
						S.show("label", P + UP * (H + 3), { tx = "CLAP!", c = cols[3], size = 1.2 })
						S.hit(u, P, r + 1, 4 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
						S.warn(P, r + 2, 1.3, c)
					end },
					{ 1.3, function()
						for i = 1, 2 do
							G.after((i - 1) * 0.4, function()
								if not S.alive(rec) then
									return
								end
								S.anim(0.38, function(a)
									st.y = math.sin(a * math.pi) * (2 + i)
								end)
								S.show("label", P + UP * (H + 4 + i), { tx = "BOING!", c = cols[i], size = 0.8 + i * 0.15 })
								if u.alive then
									S.hit(u, P, r + 1, 2 * k, { knock = 0, fx = item.fx, bag = rec })
								end
							end, "pallone boing")
						end
					end },
					-- salta il tappo
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.free = true
						S.show("label", P + UP * (H + 4), { tx = "POP!", c = c, size = 1.4 })
						S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[3], n = 20 })
						S.fly(cap, cap.Position, cap.Position + UP * 14, 0.6, 0, function()
							S.fade(cap, 0.2)
						end, 3)
						for i = 1, N do
							local p = petals[i]
							local a = i * 2 * math.pi / N
							local out = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 9 + UP * 0.5
							S.fly(p, p.Position, out, 0.5, 5, function()
								S.fade(p, 0.3)
							end, 2)
						end
						S.hit(u, P, r + 2, 6 * k, { knock = 35, up = 22, fx = item.fx, bag = rec })
					end },
				})
			end, "pallone_spiaggia")
		end,
	}
end
