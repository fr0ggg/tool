-- RACCOLTA DIFFERENZIATA (stella Q, build): i quattro bidoni colorati che sparano ai nemici restano. In piu'
-- ai piedi del nemico compare un mucchietto di roba mischiata, "CHE DISORDINE!", e attorno spuntano altri
-- quattro bidoni: CARTA, PLASTICA, VETRO e LATTINE. Uno alla volta aprono il coperchio e si risucchiano la
-- loro roba, che gli schizza su sotto il naso (il cerchio e' l'avviso). Poi chiudono, saltano tutti insieme
-- verso il centro e si danno il cinque coi coperchi: "DIFFERENZIATO!", con una pioggia di scintille verdi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TYPES = {
		{ tx = "CARTA!", c = Color3.fromRGB(40, 110, 220), shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), mat = "Fabric" },
		{ tx = "PLASTICA!", c = Color3.fromRGB(250, 205, 40), shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), mat = "Glass" },
		{ tx = "VETRO!", c = Color3.fromRGB(60, 170, 80), shape = "Cylinder", size = Vector3.new(1.1, 0.8, 0.8), mat = "Glass" },
		{ tx = "LATTINE!", c = Color3.fromRGB(180, 185, 195), shape = "Cylinder", size = Vector3.new(0.9, 0.6, 0.6), mat = "Metal" },
	}
	local GREEN = Color3.fromRGB(90, 220, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GREEN)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				-- i colori della voce (giallo, blu, verde) vanno ai primi tre bidoni
				local cols = { item.colors[2] or TYPES[1].c, item.colors[1] or TYPES[2].c, item.colors[3] or TYPES[3].c, TYPES[4].c }
				local bodies, lids, junk, home = {}, {}, {}, {}
				for i = 1, 4 do
					local ty = TYPES[i]
					local a = math.atan2(d.Z, d.X) + math.pi / 4 + (i - 1) * math.pi / 2
					home[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7
					bodies[i] = S.part({ size = Vector3.new(2.2, 2.8, 2.2), color = cols[i], life = L })
					lids[i] = S.part({ size = Vector3.new(2.5, 0.35, 2.5), color = cols[i], life = L })
					for j = 1, 2 do
						local off = Vector3.new(math.cos(a * 3 + j), 0, math.sin(a * 3 + j)) * 1.4
						junk[2 * i - 2 + j] = S.part({ shape = ty.shape, size = ty.size, color = cols[i], mat = ty.mat, transp = ty.mat == "Glass" and 0.2 or 0, cf = CFrame.new(P + off + UP * 0.4) * CFrame.Angles(0, a + j, 0.3), life = L })
					end
				end
				-- y: uscita da terra; hop: 0 a casa, 1 al centro; lid: angolo dei coperchi
				local st = { y = -3, hop = 0, lid = { 0, 0, 0, 0 } }
				S.loop(function(dt, t)
					if not bodies[1].Parent then
						return false
					end
					for i = 1, 4 do
						local B = home[i]:Lerp(P, st.hop * 0.72) + UP * (st.y + math.sin(st.hop * math.pi) * 5)
						local f = S.face(B, G.flatDir(B, P))
						bodies[i].CFrame = f * CFrame.new(0, 1.4, 0)
						lids[i].CFrame = f * CFrame.new(0, 2.9, 1.1) * CFrame.Angles(math.rad(st.lid[i]), 0, 0) * CFrame.new(0, 0, -1.1)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3 * (1 - S.ease.back(a))
				end)
				S.say(P + UP * 7, "CHE DISORDINE!", c, 0.8)
				S.warn(P, 3.5, 0.75, c)
				for i = 1, 4 do
					local at = 0.5 + (i - 1) * 0.28
					G.after(at, function()
						if not S.alive(rec) then
							return
						end
						local ty = TYPES[i]
						S.anim(0.15, function(a)
							st.lid[i] = 100 * a
						end)
						S.say(bodies[i], ty.tx, cols[i], 0.7)
						for j = 1, 2 do
							local p = junk[2 * i - 2 + j]
							local from = p.Position
							G.after(0.1 + j * 0.06, function()
								if p.Parent then
									S.fly(p, from, home[i] + UP * 3.4, 0.4, 5, function()
										if p.Parent then
											p.Transparency = 1
										end
									end, 2)
								end
							end, "differenziata vola")
						end
						G.after(0.25, function()
							if S.alive(rec) and u.alive then
								S.hit(u, P, 3.5, 2 * k, { knock = 0, up = 6, fx = item.fx, bag = rec })
							end
						end, "differenziata toc")
						G.after(0.6, function()
							S.anim(0.12, function(a)
								st.lid[i] = 100 * (1 - a)
							end)
						end, "differenziata chiude")
					end, "differenziata bidone")
				end
				S.seq({
					{ 1.7, function()
						S.show("label", P + UP * 8, { tx = "TUTTI INSIEME!", c = c, size = 0.9 })
						S.warn(P, 4.5, 0.7, c)
						S.anim(0.65, function(a)
							st.hop = a
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 4 do
							st.lid[i] = 60
						end
						S.show("label", P + UP * 7, { tx = "DIFFERENZIATO!", c = c, size = 1.3 })
						S.show("sparkle", P + UP * 3, { c = c, n = 12 })
						S.show("confetti", P + UP * 4, { c = cols[1], c2 = cols[2], n = 10 })
						S.hit(u, P, 4.5, 9 * k, { knock = 20, up = 16, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						for i = 1, 4 do
							st.lid[i] = 0
						end
						S.anim(0.5, function(a)
							st.hop = 1 - a
						end)
					end },
					{ 3.15, function()
						for i = 1, 4 do
							S.fade(bodies[i], 0.3)
							S.fade(lids[i], 0.3)
						end
					end },
				})
			end, "raccolta_differenziata")
		end,
	}
end
