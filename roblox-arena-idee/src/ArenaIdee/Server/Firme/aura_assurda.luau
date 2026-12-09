-- AURA ASSURDA (stella D, forza): la realta' si piega. Un lampo lilla, un arcobaleno spunta dal nulla,
-- due alberelli si alzano sulle gambe e passeggiano verso il nemico, una mucca attraversa il cielo
-- girando su se stessa ("MUUU?"). I nemici si guardano intorno: "MA DOVE SIAMO?". Intanto un cerchio
-- a terra avvisa: poi parte un vortice che li fa girare in tondo a ogni giro, e alla fine "PLOP!"
-- li sputa in aria. Gli alberi salutano e svaniscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 140, 255)
	local LIME = Color3.fromRGB(170, 255, 80)
	local LINES = { "MA DOVE SIAMO?", "CHE POSTO E'?", "ALBERI CHE CAMMINANO?!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c1 = item.colors[1] or LILAC
			local c2 = item.colors[2] or LIME
			local R = 9 * math.clamp(item.size or 1, 0.8, 1.5)
			dir = dir or S.dir(u)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			S.show("flash", G.pos(u), { c = c1, r = 40 })
			S.say(u.model, "BENVENUTI...", c2, 0.9)
			S.seq({ { 0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local center = e and S.ground(G.pos(e)) or S.front(u, 14)
				S.show("rainbow", center, { c = c1, c2 = c2 })
				S.warn(center, R, 1.55, c2)
				-- due alberelli che camminano
				local walkers = {}
				for i = 1, 2 do
					local sgn = (i == 1) and -1 or 1
					local tree = S.prop("tree", (i == 1) and "oak" or "pine", { Color3.fromRGB(110, 75, 45), c2 }, 5)
					S.remove(tree, 4.8)
					S.place(tree, S.face(S.ground(center + side * sgn * 12), -side * sgn))
					local w = S.legs(tree, { n = 2, len = 1.8, color = Color3.fromRGB(110, 75, 45) })
					w:go(center + side * sgn * (R + 2), 6)
					walkers[i] = w
				end
				-- la mucca che vola
				local cow = S.prop("quad", "cow", { Color3.new(1, 1, 1), Color3.fromRGB(30, 30, 30) }, 3)
				S.remove(cow, 3)
				local a0 = center - side * 26 + UP * 13
				local b0 = center + side * 26 + UP * 15
				S.say(cow, "MUUU?", Color3.new(1, 1, 1), 1.6)
				S.anim(2.6, function(a)
					if cow.Parent then
						local p = a0:Lerp(b0, a) + UP * math.sin(a * 9) * 1.5
						S.place(cow, CFrame.lookAt(p, p + side) * CFrame.Angles(0, 0, a * 8))
					end
				end)
				S.seq({
					{ 0.4, function()
						local list = S.targets(u.team, center, R + 4)
						for j = 1, #list do
							S.say(list[j].u.model, LINES[math.random(1, #LINES)], c2, 1.3)
							S.show("glyphs", list[j].u, { tx = "?!", c = c1, n = 6 })
						end
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("vortex", { pos = center, r = R, time = 2.1, c = c1 })
						local tick = 0
						S.loop(function(dt, t)
							if not (S.alive(rec) and u.alive) then
								return false
							end
							if t >= tick * 0.5 and tick < 4 then
								tick = tick + 1
								local _, list = S.hit(u, center, R, 3 * k, { knock = 0, fx = item.fx, bag = rec })
								for j = 1, #(list or {}) do
									local o = list[j].u
									local to = G.flatDir(G.pos(o), center)
									G.knock(o, Vector3.new(-to.Z, 0, to.X) * 28 + to * 10 + UP * 10)
								end
							end
							return t < 2
						end, 2.2)
						S.warn(center, R, 2.1, c1)
					end },
					{ 3.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", center + UP * 4, { tx = "PLOP!", c = c2, size = 1.4 })
						S.show("confetti", center + UP * 3, { c = c1, c2 = c2, n = 16 })
						S.hit(u, center, R, 6 * k, { knock = 40, up = 45, fx = item.fx, bag = rec })
						for i = 1, 2 do
							local w = walkers[i]
							if w.model.Parent then
								S.say(w.model, "CIAO!", c2, 0.8)
								w:hop(1.5, 0.5, function()
									w:stop()
									S.fade(w.model, 0.5)
								end)
							end
						end
					end },
				})
			end } })
		end,
	}
end
