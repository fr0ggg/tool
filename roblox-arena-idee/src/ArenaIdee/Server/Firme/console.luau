-- CONSOLE (stella C): una console da gioco sale da terra davanti a te, lo schermo si accende
-- ("PREMI START!") e un joypad ti vola in mano, collegato con il filo. Un raggio "aggancia" il
-- nemico piu' vicino come GIOCATORE 2: sopra la testa gli compare l'ologramma "P2" e cammina a
-- caso, come se lo guidassi tu. Poi premi i tasti: SALTA! (lo fai saltare in aria), PUGNO! (un
-- pugno di pixel esce dalla console) e COMBO! (tre blocchi di pixel cadono uno
-- dopo l'altro dove si trova, inseguendolo).
-- Ogni comando ha il suo cerchio d'avviso. Alla fine "GAME OVER" e la console si spegne.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(25, 25, 32)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(170, 80, 255))
			rec.life = 8
			rec.expires = G.now() + 8
			dir = dir or S.dir(u)
			local base = S.ground(spot)

			-- 1) la console sale da terra e si accende
			local box = S.model(item, { height = 2.2 * math.clamp(item.size or 1, 0.8, 1.6) })
			S.place(box, S.face(base + UP * 1.1, -dir))
			S.grow(box, 0.2, 1, 0.5)
			S.say(box, "PREMI START!", c, 1.3)
			S.show("screen", box, { tx = "P2_START_LOADING", c = c, dur = 6 })

			-- joypad: corpo, due tasti luminosi e il filo che lo tiene alla console
			local pad = S.part({ size = Vector3.new(1.8, 0.4, 0.9), color = DARK, life = 7.5 })
			local btnA = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, life = 7.5 })
			local btnB = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.fromRGB(255, 80, 80), neon = true, life = 7.5 })
			local wire = S.part({ size = Vector3.new(0.12, 0.12, 1), color = DARK, life = 7.5 })
			local press = 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and u.root and pad.Parent and box.Parent) then
					return false
				end
				local look = S.dir(u)
				local dip = (t < press) and 0.25 or 0
				local at = u.root.Position + look * 1.6 + UP * (0.3 - dip)
				local cf = S.face(at, look)
				pad.CFrame = cf
				btnA.CFrame = cf * CFrame.new(0.5, 0.25 - dip, 0)
				btnB.CFrame = cf * CFrame.new(0.15, 0.25 - dip, 0.2)
				local from = S.cf(box).Position
				local len = (at - from).Magnitude
				wire.Size = Vector3.new(0.12, 0.12, math.max(0.2, len))
				wire.CFrame = CFrame.lookAt((at + from) / 2, at)
				return true
			end, 7.5)

			local target = S.enemy(u, 45)
			local function command(tx, warnR, warnT, fn)
				if not (S.alive(rec) and u.alive and target and target.alive) then
					return
				end
				press = (G.now() - rec.born) + 0.3
				S.say(u.model, tx, c, 0.8)
				S.show("label", target, { tx = tx, c = c })
				local p = S.ground(G.pos(target))
				S.warn(p, warnR, warnT, c)
				G.after(warnT, function()
					if S.alive(rec) and u.alive then
						fn(p)
					end
				end)
			end

			S.seq({
				{ 0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					target = (target and target.alive) and target or S.enemy(u, 45)
					if not target then
						S.say(box, "NESSUN GIOCATORE 2...", c, 1.5)
						return
					end
					-- 2) aggancio: il nemico diventa il giocatore 2
					S.show("beamto", G.pos(target), { from = S.cf(box).Position, c = c, size = 0.5, dur = 0.8 })
					S.show("holo", target, { tx = "P2", c = c, dur = 4.6, size = 0.6 })
					S.say(target.model, "CONNESSO!", c, 1)
					S.status(target, "confuse", 4, 1, u)
				end },
				{ 1.6, function()
					command("SALTA!", 4.5, 0.7, function(p)
						S.show("props", p, { c = c, n = 8, mode = "cube" })
						local list = G.targets(u.team, p + UP, 4.5)
						S.hit(u, p + UP, 4.5, 5 * k, { fx = item.fx, knock = 5, bag = rec })
						for i = 1, #list do
							G.knock(list[i].u, UP * 75)
						end
					end)
				end },
				{ 3.1, function()
					command("PUGNO!", 4, 0.7, function(p)
						local fist = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = c, neon = true, life = 1 })
						S.fly(fist, S.cf(box).Position + UP, p + UP * 1.5, 0.25, 2, function()
							S.remove(fist)
							S.fx("pop", { pos = p + UP, r = 4, c = c })
							S.show("label", p + UP * 3, { tx = "POW!", c = c })
							S.hit(u, p + UP, 4, 7 * k, { fx = item.fx, knock = 60, bag = rec })
						end)
					end)
				end },
				{ 4.6, function()
					-- COMBO: tre blocchi di pixel inseguono il giocatore 2, ognuno con il suo cerchio
					command("COMBO!", 5, 0.6, function() end)
					for i = 1, 3 do
						G.after((i - 1) * 0.4, function()
							if not (S.alive(rec) and u.alive and target and target.alive) then
								return
							end
							local p = S.ground(G.pos(target))
							local col = (i == 2) and Color3.fromRGB(255, 80, 80) or c
							S.warn(p, 4, 0.6, col)
							local blk = S.part({ size = Vector3.new(3, 3, 3), cf = CFrame.new(p + UP * 30), color = col, neon = true, transp = 0.2, life = 1.2 })
							S.fly(blk, p + UP * 30, p + UP * 1.5, 0.6, 0, function()
								S.remove(blk)
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.fx("pop", { pos = p, r = 4, c = col })
								S.hit(u, p + UP, 4, (i == 3 and 6 or 4) * k, { fx = item.fx, knock = 25, bag = rec })
								if i == 3 then
									S.shake(p, 1)
									S.show("glitch", p, { c = c, dur = 0.8 })
									S.show("label", p + UP * 4, { tx = "COMBO x3!", c = c })
								end
							end)
						end)
					end
				end },
				{ 6.2, function()
					if box.Parent then
						S.show("label", box, { tx = "GAME OVER", c = c })
						S.show("confetti", S.cf(box).Position, { c = c, n = 14 })
					end
				end },
				{ 7, function()
					if box.Parent then
						S.fx("poof", { pos = S.cf(box).Position, r = 3, c = c })
						S.grow(box, 1, 0.1, 0.4, function()
							S.remove(box)
						end)
					end
					S.remove(pad)
					S.remove(btnA)
					S.remove(btnB)
					S.remove(wire)
				end },
			})
		end,
	}
end
