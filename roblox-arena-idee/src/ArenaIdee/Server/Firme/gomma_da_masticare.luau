-- GOMMA DA MASTICARE (stella C): mastichi ("CIAF CIAF") e davanti alla tua faccia si gonfia una bolla
-- rosa enorme, attaccata alla bocca da un filo di gomma. Con un "PFFT!" la bolla si stacca e galleggia
-- piano dietro al nemico, dondolando; a meta' strada si ferma e a terra si accende il cerchio d'avviso. Poi "POP!": la bolla
-- scoppia e a ogni nemico sotto resta attaccato un ELASTICO di gomma rosa che lo tiene incollato al punto
-- dello scoppio (si vede il filo tirarsi). Finita la colla gli elastici fanno "STAC!" e tornano indietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 190)

	-- filo di gomma (cilindro) fra due punti
	local function strand(p, a, b, w)
		local d = b - a
		local len = math.max(0.1, d.Magnitude)
		p.Size = Vector3.new(len, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or PINK
			local c2 = item.colors[2] or c
			dir = dir or S.dir(u)
			local R = math.clamp(6 * (item.size or 1), 4, 12)

			local bubble = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, transp = 0.25, life = 8 })
			local thread = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.25, 0.25), color = c2, life = 8 })
			local pos = G.pos(u) + UP * 1.5 + dir * 2
			local foe = S.enemy(u, 45)
			local goal = foe and G.pos(foe) or (G.pos(u) + dir * 18)
			local gnd = S.ground(goal)

			-- 1) masticare e gonfiare (attaccata alla bocca)
			S.say(u.model, "CIAF CIAF", c, 0.8)
			S.anim(1.3, function(a)
				if not (bubble.Parent and u.alive and u.root) then
					return
				end
				local wob = 1 + math.sin(a * 30) * 0.06
				local s = 1 + (R * 0.9 - 1) * S.ease.out(a)
				local mouth = G.pos(u) + UP * 1.6
				pos = mouth + dir * (1 + s / 2)
				bubble.Size = Vector3.new(s * wob, s / wob, s)
				bubble.CFrame = CFrame.new(pos)
				strand(thread, mouth, pos, 0.25)
			end)

			S.seq({
				{ 1.3, function()
					if not (S.alive(rec) and bubble.Parent) then
						return
					end
					-- 2) PFFT: la bolla si stacca e galleggia verso il cerchio
					S.say(u.model, "PFFT!", c, 0.6)
					S.remove(thread)
					if not (foe and foe.alive) then
						foe = S.enemy(u, 45)
					end
					S.show("bubble", bubble, { tx = "blub... blub...", c = c, dur = 1.4 })
					-- per meta' volo insegue il nemico, poi si ferma e segna a terra dove scoppiera' (0,8 s)
					local from = pos
					local locked = false
					S.anim(1.6, function(a)
						if not bubble.Parent then
							return
						end
						if not locked then
							if foe and foe.alive then
								gnd = S.ground(G.pos(foe))
							end
							if a >= 0.5 then
								locked = true
								S.warn(gnd, R, 0.8, c)
							end
						end
						local to = gnd + UP * (R * 0.5 + 1)
						local s = R * (0.9 + 0.1 * a)
						local wob = 1 + math.sin(a * 18) * 0.08
						bubble.Size = Vector3.new(s * wob, s / wob, s)
						bubble.CFrame = CFrame.new(from:Lerp(to, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3) * CFrame.Angles(0, 0, math.sin(a * 9) * 0.2)
					end)
				end },
				{ 2.9, function()
					S.remove(bubble)
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- 3) POP! e gli elastici
					S.show("label", gnd + UP * (R + 1), { tx = "POP!", c = c })
					S.show("confetti", gnd + UP * 3, { c = c, c2 = c2, n = 14 })
					S.fx("pop", { pos = gnd + UP * 2, r = R, c = c })
					local _, list = S.hit(u, gnd, R, 9 * k, { knock = 0, fx = item.fx, bag = rec })
					local blob = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = c, cf = CFrame.new(gnd + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2), life = 3.5 })
					local held = {}
					for i = 1, math.min(#list, 6) do
						local o = list[i].u
						S.status(o, "glue", 2.2, 1, u)
						held[#held + 1] = { o = o, p = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.4, 0.4), color = c, life = 3.2 }) }
						S.say(G.pos(o) + UP * 3, "APPICCICATO!", c, 1.2)
					end
					if #held == 0 then
						S.say(gnd + UP * 2, "BLEAH...", c, 0.8)
					end
					S.loop(function(dt, t)
						if t > 2.4 or not S.alive(rec) then
							for i = 1, #held do
								local h = held[i]
								if h.p.Parent and h.o.alive then
									-- STAC: l'elastico torna indietro
									S.fly(h.p, h.p.Position, gnd, 0.25, 0, function()
										S.remove(h.p)
									end)
									S.say(G.pos(h.o) + UP * 2.5, "STAC!", c, 0.6)
									-- lo schiocco dell'elastico (si vedeva teso da 2,4 s)
									if S.alive(rec) and u.alive then
										S.hitOne(u, h.o, 4 * k, { knock = 20, fx = item.fx, bag = rec })
									end
								else
									S.remove(h.p)
								end
							end
							S.fade(blob, 0.6)
							return false
						end
						for i = 1, #held do
							local h = held[i]
							if h.p.Parent and h.o.alive then
								local w = 0.45 - 0.15 * math.min(1, t / 2.4)
								strand(h.p, gnd + UP * 0.3, G.pos(h.o), w)
							end
						end
						return true
					end, 3)
				end },
			})
		end,
	}
end
