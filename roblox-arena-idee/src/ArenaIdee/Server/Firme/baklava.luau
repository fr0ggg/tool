-- BAKLAVA (stella S, throw): la sfoglia al miele che incolla i nemici resta. In piu' sopra il nemico compare
-- un rombo di baklava gigante che comincia a sfogliarsi: i fogli sottilissimi si staccano uno a uno e
-- scendono dondolando come foglie d'autunno, "FRUSC... FRUSC...", e gli si posano in cerchio attorno come un
-- nido. Poi dall'alto scende un filo di miele a spirale (il cerchio e' l'avviso): "MIELE!", e lui resta
-- incollato nel nido. Per finire l'ultimo pezzetto, tutto pistacchi, scoppia in briciole verdi: "CRUNCH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTRY = Color3.fromRGB(230, 180, 90)
	local PIST = Color3.fromRGB(130, 190, 80)
	local HONEY = Color3.fromRGB(255, 185, 40)
	local N = 8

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local c1 = item.colors[1] or PASTRY
				local c2 = item.colors[2] or PIST
				local c = G.fxColor(item.fx, HONEY)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.7
				local H = P + UP * 10
				local core = S.part({ size = Vector3.new(3, 0.9, 3), color = c2, life = L })
				local sheets = {}
				for i = 1, N do
					sheets[i] = { a = -1, p = S.part({ size = Vector3.new(3.4, 0.12, 3.4), color = (i % 2 == 0) and c1 or Color3.fromRGB(240, 205, 130), life = L }) }
				end
				local st = { coreY = 0, spin = 0 }
				S.loop(function(dt, tt)
					if not core.Parent then
						return false
					end
					local diamond = CFrame.Angles(0, math.pi / 4 + st.spin, 0)
					core.CFrame = CFrame.new(H + UP * st.coreY) * diamond
					for i = 1, N do
						local s = sheets[i]
						local an = i * math.pi * 2 / N
						local o = Vector3.new(math.cos(an), 0, math.sin(an))
						if s.a < 0 then
							-- ancora sul rombo, impilato
							s.p.CFrame = CFrame.new(H + UP * (0.5 + (N - i) * 0.14 + st.coreY)) * diamond
						else
							local a = s.a
							local land = P + o * 3.2 + UP * 1.4
							local p = (H + UP * 1.5):Lerp(land, a) + Vector3.new(-o.Z, 0, o.X) * math.sin(a * math.pi * 3) * 1.6
							local tilt = math.sin(a * math.pi * 4) * 0.6 * (1 - a) + 1.1 * a
							s.p.CFrame = CFrame.new(p) * CFrame.lookAt(Vector3.new(), o) * CFrame.Angles(tilt, 0, 0)
						end
					end
					return true
				end, L)
				S.say(H + UP * 3, "SI SFOGLIA...", c1, 0.7)
				for i = 1, N do
					G.after(0.1 + i * 0.1, function()
						local s = sheets[i]
						S.anim(0.8, function(a)
							s.a = a
						end)
					end, "baklava foglio")
				end
				local lk = { Q = P, Z = P }
				S.seq({
					{ 0.4, function()
						S.show("label", P + UP * 6, { tx = "FRUSC... FRUSC...", c = c1, size = 0.7 })
					end },
					{ 0.9, function()
						-- il miele punta dove il nemico e' adesso (e li' resta)
						lk.Q = (e and e.alive) and S.ground(G.pos(e)) or P
						S.warn(lk.Q, 3.4, 1.0, c)
						for i = 1, 7 do
							local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = HONEY, neon = true, transp = 0.1, life = 1.4 })
							S.anim(0.9, function(a)
								local aa = math.clamp(a * 1.3 - i * 0.04, 0, 1)
								local an = aa * math.pi * 6 + i * 0.3
								local r = 2.6 * (1 - aa) + 0.4
								drop.CFrame = CFrame.new(H + (lk.Q + UP * 2 - H) * aa + Vector3.new(math.cos(an) * r, 0, math.sin(an) * r))
							end)
							S.fade(drop, 1.3)
						end
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", lk.Q + UP * 6, { tx = "MIELE!", c = HONEY, size = 1.2 })
						local n, list = S.hit(u, lk.Q, 3.4, 6 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec }) print("MIELE", n, rec.sceneDmg, (G.pos(e) - lk.Q).Magnitude)
						for i = 1, n do
							S.status(list[i].u, "glue", 1.2)
						end
						lk.Z = lk.Q
						if e and e.alive and (S.ground(G.pos(e)) - lk.Q).Magnitude < 6 then
							lk.Z = S.ground(G.pos(e))
						end
						S.warn(lk.Z, 3.4, 0.65, c)
						S.anim(0.6, function(a)
							st.coreY = -6.5 * S.ease.inOut(a)
							st.spin = a * 3
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.remove(core)
						S.show("props", lk.Z + UP * 4, { mode = "ball", c = c2, n = 12, size = 0.3 })
						S.show("label", lk.Z + UP * 7, { tx = "CRUNCH!", c = c2, size = 1.3 })
						print("CRUNCH", G.now(), e.alive, (G.pos(e) - lk.Z).Magnitude, rec.sceneDmg, S.hit(u, lk.Z, 3.4, 7 * k, { knock = 20, up = 8, fx = item.fx, bag = rec }), rec.sceneDmg)
					end },
					{ 3.0, function()
						for i = 1, N do
							S.fade(sheets[i].p, 0.4)
						end
					end },
				})
			end, "baklava")
		end,
	}
end
