-- SCOPPIO DI VAPORE (stella M, bomb): la bolla di vapore bollente scoppia come sempre. Con tutto quel
-- vapore avanzato sotto il nemico spunta un ORGANETTO A VAPORE da luna park: cinque canne d'ottone in fila
-- (i cerchi sono l'avviso) che suonano una scaletta, "PI! PO! PA! PE! PU!", e ogni nota e' uno sbuffo
-- bollente. Poi "GRAN FINALE!": tutte le canne si gonfiano e soffiano insieme, "POOOOO!", e lo sparano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(220, 175, 70)
	local STEAM = Color3.fromRGB(240, 245, 250)
	local NOTES = { "PI!", "PO!", "PA!", "PE!", "PU!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[3] or BRASS
			local cS = item.colors[1] or STEAM
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 150, 90))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local L = 3.2
				local pipes, puffs, at, hgt = {}, {}, {}, {}
				local st = { rise = 0, swell = 1, puff = { 0, 0, 0, 0, 0 } }
				for i = 1, 5 do
					at[i] = P + d * (i - 3) * 2.4
					hgt[i] = 2.4 + i * 0.7
					pipes[i] = S.part({ shape = "Cylinder", size = Vector3.new(hgt[i], 1.1, 1.1), color = cB, mat = "Metal", life = L })
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cS, neon = true, transp = 1, life = L })
				end
				local bar = S.part({ size = Vector3.new(1.6, 0.8, 13), color = Color3.fromRGB(150, 40, 50), mat = "Wood", life = L })
				S.loop(function(dt, t)
					if not bar.Parent then
						return false
					end
					local sink = (1 - st.rise) * 7
					bar.CFrame = CFrame.lookAt(P + UP * (0.4 - sink), P + UP * (0.4 - sink) + d)
					for i = 1, 5 do
						local h = hgt[i]
						local w = 1.1 * st.swell
						pipes[i].Size = Vector3.new(h, w, w)
						pipes[i].CFrame = CFrame.new(at[i] + UP * (h / 2 + 0.6 - sink)) * CFrame.Angles(0, 0, math.pi / 2)
						local p = st.puff[i]
						puffs[i].Transparency = p > 0 and (0.2 + 0.6 * (1 - p)) or 1
						local s = 1 + p * 3
						puffs[i].Size = Vector3.new(s, s * 1.4, s)
						puffs[i].CFrame = CFrame.new(at[i] + UP * (h + 1 + p * 2.5 - sink))
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(P + UP * 9, "ORGANETTO A VAPORE!", cB, 0.9)
				for i = 1, 5 do
					S.warn(at[i], 2.2, 0.9 + (i - 1) * 0.2, c)
				end
				local function note(i)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.4, function(a)
						st.puff[i] = math.sin(a * math.pi)
					end)
					S.show("label", at[i] + UP * (hgt[i] + 3), { tx = NOTES[i], c = cS, size = 0.8 })
					S.hit(u, at[i], 2.4, 2 * k, { knock = 8, fx = item.fx, bag = rec })
				end
				local steps = {}
				for i = 1, 5 do
					steps[#steps + 1] = { 0.9 + (i - 1) * 0.2, function()
						note(i)
					end }
				end
				steps[#steps + 1] = { 1.85, function()
					S.say(P + UP * 9, "GRAN FINALE!", cB, 0.7)
					S.warn(P, 6, 0.65, c)
					S.anim(0.6, function(a)
						st.swell = 1 + 0.6 * a + math.sin(a * 40) * 0.06
					end)
				end }
				steps[#steps + 1] = { 2.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.swell = 1
					for i = 1, 5 do
						S.anim(0.6, function(a)
							st.puff[i] = 1 - a * 0.7
						end)
					end
					S.show("label", P + UP * 10, { tx = "POOOOO!", c = cS, size = 1.5 })
					S.show("smoke", P + UP * 3, { c = cS, n = 10 })
					S.shake(P, 0.5)
					S.hit(u, P, 6, 8 * k, { knock = 12, up = 16, fx = item.fx, bag = rec })
				end }
				steps[#steps + 1] = { 2.8, function()
					S.anim(0.4, function(a)
						st.rise = 1 - a
					end)
				end }
				S.seq(steps)
			end, "organetto")
		end,
	}
end
