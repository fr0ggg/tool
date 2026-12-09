-- GIARDINIERE (stella R, strike): i rovi spinosi che spuntano dal terreno restano. In piu' il giardiniere
-- pianta in un lampo il suo OROLOGIO DI FIORI attorno al nemico: dodici fiori in tondo e due lancette di
-- siepe potata. "TIC... TAC...": la lancetta lunga fa un giro veloce e spazza chi trova (il cerchio e'
-- l'avviso). Poi le lancette si mettono dritte: "MEZZOGIORNO!", tutti i fiori sbocciano insieme e il
-- nemico vola in aria su una nuvola di petali. Il giardiniere soddisfatto: "PRECISO AL MINUTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local POT = Color3.fromRGB(190, 110, 70)
	local PETALS = { Color3.fromRGB(240, 70, 80), Color3.fromRGB(255, 210, 60), Color3.fromRGB(250, 250, 250), Color3.fromRGB(190, 110, 230) }
	local R = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cL = item.colors[1] or LEAF
				local c = G.fxColor(item.fx, cL)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.9
				local flowers = {}
				for i = 1, 12 do
					local a = i * math.pi / 6
					local f = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = PETALS[(i % 4) + 1], life = L })
					f.CFrame = CFrame.new(P + Vector3.new(math.sin(a), 0, -math.cos(a)) * R + UP * 0.4)
					flowers[i] = f
					G.after(i * 0.03, function()
						if f.Parent then
							S.anim(0.2, function(b)
								local s = 0.3 + 1.1 * S.ease.back(b)
								f.Size = Vector3.new(s, s * 0.7, s)
							end)
						end
					end, "giardiniere fiore")
				end
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.4, 1.4), color = item.colors[2] or POT, life = L })
				pot.CFrame = CFrame.new(P + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2)
				local long = S.part({ size = Vector3.new(0.8, 0.9, R), color = cL, mat = "Grass", life = L })
				local short = S.part({ size = Vector3.new(0.9, 1, R * 0.55), color = cL, mat = "Grass", life = L })
				local st = { m = math.pi * 0.6, h = -math.pi * 0.4 }
				local function arm(p, ang, len, y)
					local v = Vector3.new(math.sin(ang), 0, -math.cos(ang))
					p.CFrame = CFrame.lookAt(P + v * len / 2 + UP * y, P + v * len + UP * y)
				end
				S.loop(function()
					if not long.Parent then
						return false
					end
					arm(long, st.m, R, 0.6)
					arm(short, st.h, R * 0.55, 1.2)
					return true
				end, L)
				S.say(P + UP * 6, "IL MIO OROLOGIO DI FIORI!", cL, 0.8)
				S.warn(P, R + 0.5, 0.9, c)
				local seen = {}
				S.seq({
					{ 0.5, function()
						S.say(P + UP * 6, "TIC... TAC...", PETALS[2], 0.5)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local m0 = st.m
						S.anim(0.8, function(a)
							st.m = m0 + a * math.pi * 2
							local v = Vector3.new(math.sin(st.m), 0, -math.cos(st.m))
							local list = S.targets(u.team, P, R + 0.5)
							for j = 1, #list do
								local o = list[j].u
								local op = G.pos(o)
								local rel = Vector3.new(op.X - P.X, 0, op.Z - P.Z)
								if not seen[o] and (rel.Magnitude < 2 or rel.Unit:Dot(v) > 0.9) then
									seen[o] = true
									S.hitOne(u, o, 6 * k, { knock = 14, fx = item.fx, bag = rec })
									S.show("label", op + UP * 4, { tx = "SWISH!", c = cL, size = 0.9 })
								end
							end
						end)
					end },
					{ 1.8, function()
						local m0, h0 = st.m, st.h
						S.anim(0.4, function(a)
							st.m = m0 + (math.pi * 4 - m0) * S.ease.out(a)
							st.h = h0 + (0 - h0) * S.ease.out(a)
						end)
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "MEZZOGIORNO!", c = PETALS[2], size = 1.3 })
						for i = 1, 12 do
							local f = flowers[i]
							S.anim(0.25, function(a)
								if f.Parent then
									local s = 1.4 + 1.4 * a
									f.Size = Vector3.new(s, s * 0.5, s)
								end
							end)
						end
						S.show("confetti", P + UP * 2, { c = PETALS[1], c2 = PETALS[4], n = 14 })
						S.hit(u, P, 3.5, 9 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.say(pot, "PRECISO AL MINUTO!", cL, 0.6)
						for i = 1, 12 do
							S.fade(flowers[i], 0.5)
						end
						S.fade(long, 0.5)
						S.fade(short, 0.5)
						S.fade(pot, 0.5)
					end },
				})
			end, "giardiniere")
		end,
	}
end
