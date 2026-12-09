-- GIARDINIERE (stella R, strike): i rovi spinosi che spuntano dal terreno restano. In piu' il giardiniere
-- pianta in un lampo uno STECCATO BIANCO accanto al nemico, asse dopo asse ("TOC! TOC! TOC!"), con le rose
-- rampicanti sopra e un CANCELLETTO aperto proprio davanti a lui. Il cancelletto cigola, "CRIIIC...", si
-- spalanca ancora un po' (il cerchio e' l'avviso)... e si richiude di colpo spazzandolo via: "SBAM!". Le
-- rose sbocciano in una pioggia di petali e il giardiniere appende il cartello: "GIARDINO CHIUSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local ROSE = Color3.fromRGB(230, 60, 80)
	local GL = 5.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				local cR = item.colors[2] or ROSE
				local c = G.fxColor(item.fx, item.colors[1] or LEAF)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- cardine a sinistra del nemico; lo steccato continua verso sinistra, il cancello chiuso
				-- passerebbe proprio dove sta lui
				local H = S.ground(P - side * 3)
				local L = 3.5
				local boards = {}
				for i = 1, 5 do
					local p = H - side * (1.1 * i)
					boards[i] = S.part({ size = Vector3.new(0.8, 3, 0.25), color = WHITE, mat = "Wood", transp = 1, cf = CFrame.lookAt(p + UP * 1.5, p + UP * 1.5 + d), life = L })
					S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = (i % 2 == 0) and cR or LEAF, cf = CFrame.new(p + UP * 3.2), life = L, transp = 0 })
				end
				local rail = S.part({ size = Vector3.new(5.8, 0.3, 0.2), color = WHITE, mat = "Wood", transp = 1, cf = CFrame.lookAt(H - side * 3.3 + UP * 2, H - side * 3.3 + UP * 2 + d), life = L })
				local gate = S.part({ size = Vector3.new(GL, 2.6, 0.25), color = WHITE, mat = "Wood", life = L })
				local bar = S.part({ size = Vector3.new(GL, 0.3, 0.35), color = item.colors[1] or LEAF, life = L })
				-- ang = 0: aperto verso di te (-d); ang = 90 gradi: chiuso, in fila con lo steccato (+side)
				local st = { ang = 0.15, rise = 0 }
				S.loop(function()
					if not gate.Parent then
						return false
					end
					local v = -d * math.cos(st.ang) + side * math.sin(st.ang)
					local mid = H + v * (GL / 2) + UP * (1.5 - 3 * (1 - st.rise))
					local cf = CFrame.lookAt(mid, mid + Vector3.new(-v.Z, 0, v.X))
					gate.CFrame = cf
					bar.CFrame = cf * CFrame.new(0, 0.6, 0)
					return S.alive(rec)
				end, L)
				S.say(H + UP * 5, "IL MIO STECCATO!", c, 0.6)
				for i = 1, 5 do
					G.after(0.05 + i * 0.08, function()
						if boards[i].Parent then
							boards[i].Transparency = 0
							if i % 2 == 1 then
								S.show("label", boards[i].Position + UP * 2.5, { tx = "TOC!", c = WHITE, size = 0.6 })
							end
						end
					end, "giardiniere asse")
				end
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end, function()
					rail.Transparency = 0
				end)
				S.warn(P, 3.2, 1.6, c)
				S.seq({
					{ 0.6, function()
						S.say(gate, "CRIIIC...", WHITE, 0.6)
						S.anim(0.6, function(a)
							st.ang = 0.15 - 0.55 * S.ease.out(a) + math.sin(a * 30) * 0.03
						end)
					end },
					{ 1.35, function()
						S.anim(0.18, function(a)
							st.ang = -0.4 + (math.pi / 2 + 0.4) * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "SBAM!", c = WHITE, size = 1.4 })
							S.shake(P, 0.7)
							S.hit(u, P - d * 1.5, 3.5, 10 * k, { knock = 30, up = 10, fx = item.fx, bag = rec })
							S.anim(0.3, function(a)
								st.ang = math.pi / 2 - math.sin(a * math.pi) * 0.12
							end)
						end)
					end },
					{ 1.85, function()
						S.show("confetti", H - side * 2.5 + UP * 3, { c = cR, c2 = Color3.fromRGB(255, 220, 230), n = 14 })
					end },
					{ 2.4, function()
						S.say(gate, "GIARDINO CHIUSO!", c, 0.7)
					end },
					{ 3.0, function()
						S.fade(gate, 0.4)
						S.fade(bar, 0.4)
						S.fade(rail, 0.4)
						for i = 1, 5 do
							S.fade(boards[i], 0.4)
						end
					end },
				})
			end, "giardiniere")
		end,
	}
end
