-- LUMACA (stella D, trappola): la lumaca striscia verso il nemico con calma ("CHE FRETTA C'E'?") e
-- lascia dietro di se' una scia di bava luccicante: chi ci mette i piedi pattina fuori controllo
-- ("WHEEE!"), confuso. Poi la lumaca si chiude nel guscio ("TOC TOC... CHIUSO!") e rimbalza come un
-- sasso piatto sull'acqua: tre rimbalzi verso il nemico, ognuno col suo cerchio d'avviso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SLIME = Color3.fromRGB(190, 255, 220)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 9
			rec.expires = G.now() + 9
			dir = dir or S.dir(u)
			local c = G.fxColor(item.fx, SLIME)
			local snail = S.model(item, { height = 1.8 * math.clamp(item.size or 1, 0.8, 1.6) })
			local pos = S.ground(spot)
			S.place(snail, S.face(pos, dir))
			S.say(snail, "CHE FRETTA C'E'?", c, 1.4)
			local trail = {}
			local lastDrop = pos
			local slipped = {}
			local target = nil
			local face = dir

			-- striscia + scia di bava (un solo ciclo)
			S.loop(function(dt, t)
				if not (S.alive(rec) and snail.Parent and u and u.alive) then
					return false
				end
				if t > 0.2 and not (target and target.alive) then
					target = S.enemy(u, 60)
				end
				if t < 3.6 and target then
					local flat = Vector3.new(G.pos(target).X - pos.X, 0, G.pos(target).Z - pos.Z)
					if flat.Magnitude > 2 then
						face = flat.Unit
						pos = S.ground(pos + face * 6 * dt)
					end
					local wob = math.sin(t * 8) * 0.06
					S.place(snail, S.face(pos, face) * CFrame.new(0, 0, wob))
					if (pos - lastDrop).Magnitude > 1.6 and #trail < 12 then
						lastDrop = pos
						trail[#trail + 1] = { at = pos, born = t, p = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.4, 2.4), cf = CFrame.new(pos + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.35, life = 8 }) }
					end
				end
				-- chi pesta la bava (vecchia almeno 0,5 s) pattina via
				for i = 1, #trail do
					local tr = trail[i]
					if t - tr.born > 0.5 then
						local list = S.targets(u.team, tr.at, 1.6)
						for j = 1, #list do
							local o = list[j].u
							if not slipped[o] or t - slipped[o] > 1.6 then
								slipped[o] = t
								local a = math.random() * math.pi * 2
								G.knock(o, Vector3.new(math.cos(a), 0, math.sin(a)) * 55 + UP * 5)
								S.status(o, "confuse", 1.2, 1, u)
								S.hitOne(u, o, 3 * k, { knock = 0, fx = item.fx, bag = rec })
								S.show("label", o, { tx = "WHEEE!", c = c })
							end
						end
					end
				end
				return t < 8
			end, 8.5)

			-- chiusa nel guscio: rimbalzi come un sasso piatto
			local function skip(n)
				if not (S.alive(rec) and snail.Parent and u.alive) or n > 3 then
					if snail.Parent then
						S.say(snail, "...ZZZ", c, 0.8)
						S.fade(snail, 1)
					end
					return
				end
				local goal = (target and target.alive) and S.ground(G.pos(target)) or S.ground(pos + face * 8)
				local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.5)
				S.warn(goal, R, 0.6, c)
				local from = pos
				pos = goal
				S.fly(snail, from + UP * 0.5, goal + UP * 0.5, 0.6, 5 - n, function()
					S.fx("pop", { pos = goal, r = R, c = c })
					S.say(goal + UP * 2, n == 3 and "PLOC!" or "TOC!", c, 0.4)
					S.hit(u, goal, R, 6 * k, { fx = item.fx, knock = 25, bag = rec })
					skip(n + 1)
				end, 2)
			end
			S.seq({
				{ 3.7, function()
					if snail.Parent then
						S.say(snail, "TOC TOC... CHIUSO!", c, 0.8)
						S.spin(snail, 1, 0.5)
					end
				end },
				{ 4.3, function()
					skip(1)
				end },
			})
		end,
	}
end
