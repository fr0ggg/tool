-- ROSA (stella E, lancio): la rosa parte girando su se stessa come un dardo verso il nemico (mirino a
-- terra sotto di lui). Se lo prende gli resta PIANTATA addosso: "TUNK!", i petali esplodono in una
-- nuvola di cuoricini che lo rallentano ("NON MUOVERTI..."). Per 3 s il gambo spinoso resta li': ogni
-- volta che lui corre troppo le spine si drizzano rosse e lo pungono ("AHI!"). Poi la rosa appassisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 60)
	local THORN = Color3.fromRGB(40, 120, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RED)
			local rose = S.model(item, { height = 2.2 * math.clamp(item.size or 1, 0.8, 1.6) })
			S.remove(rose, 6)
			local hand = G.pos(u) + UP * 2
			S.place(rose, CFrame.new(hand))
			S.say(u.model, "UNA ROSA... SPINOSA!", c, 0.7)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and rose.Parent) then
					return
				end
				-- bersaglio scelto ora e poi bloccato: chi si sposta in tempo la schiva
				local t = S.enemy(u, 45)
				local at = S.ground(t and G.pos(t) or (G.pos(u) + (dir or S.dir(u)) * 16))
				S.warn(at, 2.5, 0.6, c)
				S.fly(rose, hand, at + UP * 2, 0.6, 2, function()
					if not (S.alive(rec) and u.alive and rose.Parent) then
						return
					end
					local stuck = nil
					if t and t.alive and Vector3.new(G.pos(t).X - at.X, 0, G.pos(t).Z - at.Z).Magnitude < 3.5 then
						stuck = t
					end
					S.show("label", at + UP * 4, { tx = stuck and "TUNK!" or "MANCATA!", c = c })
					S.show("glyphs", at + UP * 2, { tx = "<3", c = c, n = 10, mode = "burst", dur = 1.2 })
					S.show("confetti", at + UP * 2, { c = c, c2 = Color3.fromRGB(255, 170, 200), n = 14 })
					S.hit(u, at, 2.5, 8 * k, { knock = 8, slow = 2.5, fx = item.fx, bag = rec })
					if not stuck then
						S.place(rose, CFrame.new(at + UP * 0.8) * CFrame.Angles(0.4, 0, 0))
						S.fade(rose, 1.2)
						return
					end
					S.say(stuck.model or G.pos(stuck), "NON MUOVERTI...", c, 1.3)
					-- la rosa resta piantata addosso: le spine pungono chi corre
					local last = G.pos(stuck)
					local pricks, tick = 0, 0
					local thorns = {}
					for i = 1, 3 do
						thorns[i] = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.5, 0.3), color = THORN, life = 3.6 })
					end
					S.loop(function(dt, tt)
						if tt > 3.2 or not (S.alive(rec) and stuck.alive and rose.Parent) then
							for i = 1, 3 do
								S.remove(thorns[i])
							end
							if rose.Parent then
								S.fade(rose, 0.6)
							end
							return false
						end
						local p = G.pos(stuck)
						local cf = CFrame.new(p + UP * 1.2) * CFrame.Angles(0, tt * 0.5, 0.5)
						S.place(rose, cf)
						local moved = Vector3.new(p.X - last.X, 0, p.Z - last.Z).Magnitude
						local angry = moved > 2.5
						for i = 1, 3 do
							thorns[i].Color = angry and RED or THORN
							thorns[i].CFrame = cf * CFrame.Angles(0, i * 2.1, 0) * CFrame.new(0.35, -0.2 + i * 0.25, 0)
						end
						tick = tick + dt
						-- le spine si drizzano dopo almeno 0,6 s dall'impatto (l'avviso e' la rosa addosso)
						if tick >= 0.6 then
							tick = 0
							if moved > 4 and pricks < 4 then
								pricks = pricks + 1
								S.hitOne(u, stuck, 3 * k, { knock = 0, fx = item.fx, bag = rec })
								S.show("label", p + UP * 4, { tx = "AHI!", c = RED, size = 0.8 })
							end
							last = p
						end
						return true
					end, 3.5)
				end, 3)
			end, "rosa")
		end,
	}
end
