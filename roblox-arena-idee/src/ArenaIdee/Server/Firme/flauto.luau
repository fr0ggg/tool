-- FLAUTO (stella G, evocazione): i topi arrivano come sempre. In piu' sopra di te fluttua un flauto
-- d'argento che suona "TIRORI-TIRORA": le note escono e vanno a girare attorno al nemico come un nastro
-- (il cerchio e' l'avviso). Chi resta preso dalla musica balla un attimo senza volerlo; poi l'ultima nota
-- acuta "FIIII!" fa scoppiare tutte le note insieme e i topi partono all'attacco piu' veloci.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local N = 5

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 120, 200))
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
			-- il flauto: canna d'argento con tre buchi, segue la tua spalla e dondola
			local flute = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.35, 0.35), color = SILVER, mat = "Metal", life = 2.6 })
			local holes = {}
			for i = 1, 3 do
				holes[i] = S.part({ size = Vector3.new(0.18, 0.1, 0.18), color = Color3.fromRGB(30, 30, 35), life = 2.6 })
			end
			S.loop(function(dt, t)
				if not (flute.Parent and u.alive and u.root) then
					return false
				end
				local cf = u.root.CFrame * CFrame.new(1.6, 2.6 + math.sin(t * 7) * 0.2, -0.6) * CFrame.Angles(0, 0, math.sin(t * 5) * 0.25)
				flute.CFrame = cf
				for i = 1, 3 do
					holes[i].CFrame = cf * CFrame.new(-0.6 + i * 0.45, 0.18, 0)
				end
				return t < 2.5
			end, 2.6)
			local notes, at = {}, nil
			local orbit = false
			S.seq({
				{ 0.3, function()
					local e = S.enemy(u, 55)
					if not (e and S.alive(rec) and flute.Parent) then
						return
					end
					at = S.ground(G.pos(e))
					S.say(flute, "TIRORI-TIRORA", c, 1)
					S.warn(at, R, 1.2, c)
					for i = 1, N do
						local n = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = 2 })
						notes[i] = n
						local ang = i / N * math.pi * 2
						G.after((i - 1) * 0.08, function()
							if n.Parent and flute.Parent then
								S.fly(n, flute.Position, at + Vector3.new(math.cos(ang) * 3.5, 2.5, math.sin(ang) * 3.5), 0.4, 3)
							end
						end, "flauto")
					end
					G.after(0.75, function()
						orbit = true
					end, "flauto")
					S.loop(function(dt, t)
						if not (S.alive(rec) and notes[1].Parent) then
							return false
						end
						if orbit then
							for i = 1, N do
								local ang = i / N * math.pi * 2 + t * 4
								if notes[i].Parent then
									notes[i].CFrame = CFrame.new(at + Vector3.new(math.cos(ang) * 3.5, 2.5 + math.sin(t * 8 + i) * 0.6, math.sin(ang) * 3.5))
								end
							end
						end
						return t < 1.6
					end, 1.7)
				end },
				{ 0.9, function()
					-- la musica fa ballare chi e' nel cerchio
					if not (at and S.alive(rec) and u.alive) then
						return
					end
					local list = S.targets(u.team, at, R)
					for i = 1, #list do
						local o = list[i].u
						S.status(o, "charm", 0.9, 1, u)
						S.show("glyphs", o, { tx = "~", c = c, n = 4, mode = "orbit", dur = 0.9 })
					end
				end },
				{ 1.5, function()
					if not (at and S.alive(rec) and u.alive) then
						return
					end
					orbit = false
					S.say(flute, "FIIII!", c, 0.7)
					for i = 1, N do
						local n = notes[i]
						if n.Parent then
							S.fly(n, n.Position, at + UP * 1.5, 0.2, 0, function()
								S.remove(n)
							end)
						end
					end
					G.after(0.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 5, { tx = "FIIII!", c = c, size = 1.2 })
						S.fx("nova", { c = c, pos = at, r = R })
						S.hit(u, at, R, 9 * k, { knock = 30, up = 15, fx = item.fx, bag = rec })
						-- i topi partono all'attacco piu' veloci
						for _, r in ipairs(rec.units or {}) do
							if r.alive and r.speed then
								local old = r.speed
								r.speed = old * 1.4
								S.show("glyphs", r, { tx = "!", c = c, n = 1, mode = "rise", dur = 0.6 })
								G.after(3, function()
									if r.alive and not r.heldBy then
										r.speed = old
									end
								end, "flauto")
							end
						end
						S.fade(flute, 0.4)
						for i = 1, 3 do
							S.fade(holes[i], 0.4)
						end
					end, "flauto")
				end },
			})
		end,
	}
end
