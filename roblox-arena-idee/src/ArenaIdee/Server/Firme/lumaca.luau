-- LUMACA (stella D, trappola): la lumaca striscia verso il nemico con calma ("CHE FRETTA C'E'?") e
-- lascia una scia di bava luccicante dove si pattina ("WHEEE!"). Poi tira un filo di bava e gli scrive
-- attorno, una lettera alla volta, L... E... N... T... (ogni lettera si accende prima e poi incolla). L'ultima
-- e' la O: un anello di bava tutto attorno a lui (il cerchio e' l'avviso), che scoppia in bolle: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SLIME = Color3.fromRGB(190, 255, 220)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 5
			rec.expires = G.now() + 5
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
				if t < 1.4 and target then
					local flat = Vector3.new(G.pos(target).X - pos.X, 0, G.pos(target).Z - pos.Z)
					if flat.Magnitude > 2 then
						face = flat.Unit
						pos = S.ground(pos + face * 6 * dt)
					end
					local wob = math.sin(t * 8) * 0.06
					S.place(snail, S.face(pos, face) * CFrame.new(0, 0, wob))
					if (pos - lastDrop).Magnitude > 1.6 and #trail < 12 then
						lastDrop = pos
						trail[#trail + 1] = { at = pos, born = t, p = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.4, 2.4), cf = CFrame.new(pos + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.35, life = 4.6 }) }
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
				return t < 4.6
			end, 4.8)

			-- scrive L E N T O attorno al nemico col filo di bava
			local LET = { "L", "E", "N", "T" }
			local function letter(i)
				if not (S.alive(rec) and snail.Parent and u.alive and target and target.alive) then
					return
				end
				local an = i * math.pi * 2 / 5
				local q = S.ground(G.pos(target) + Vector3.new(math.cos(an), 0, math.sin(an)) * 3.2)
				S.fx("line", { from = pos + UP * 1.2, to = q + UP * 0.3, c = c, w = 0.15 })
				S.warn(q, 1.9, 0.5, c)
				G.after(0.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.6, 2.6), cf = CFrame.new(q + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.3, life = 2.2 })
					S.show("label", q + UP * 2.5, { tx = LET[i], c = c, size = 0.9 })
					S.show("sparkle", q + UP, { c = c, n = 4 })
					S.hit(u, q, 1.9, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				end, "lumaca lettera")
			end
			local P
			S.seq({
				{ 0.9, function()
					if snail.Parent then
						S.say(snail, "TI SCRIVO UNA COSA...", c, 0.9)
					end
					letter(1)
				end },
				{ 1.12, function()
					letter(2)
				end },
				{ 1.34, function()
					letter(3)
				end },
				{ 1.56, function()
					letter(4)
				end },
				{ 1.85, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					P = (target and target.alive) and S.ground(G.pos(target)) or S.ground(pos + face * 6)
					S.warn(P, 3.6, 0.7, c)
					S.fx("line", { from = pos + UP * 1.2, to = P + UP * 0.3, c = c, w = 0.15 })
					for j = 1, 8 do
						local an = j * math.pi / 4
						S.part({ shape = "Ball", size = Vector3.new(1.2, 0.8, 1.2), cf = CFrame.new(P + Vector3.new(math.cos(an), 0.3, math.sin(an)) * 3), color = c, mat = "Glass", transp = 0.25, life = 0.8 })
					end
					S.show("label", P + UP * 3, { tx = "O", c = c, size = 1.2 })
				end },
				{ 2.6, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PLOP!", c = c, size = 1.4 })
					S.show("props", P + UP * 2, { c = c, n = 12, mode = "ball", dur = 0.7 })
					S.fx("pop", { pos = P, r = 3.6, c = c })
					S.hit(u, P, 3.6, 8 * k, { knock = 14, up = 10, slow = 2, fx = item.fx, bag = rec })
					if snail.Parent then
						S.say(snail, "LENTO... MA PRECISO!", c, 1)
					end
				end },
				{ 4.2, function()
					if snail.Parent then
						S.fade(snail, 0.6)
					end
				end },
			})
		end,
	}
end
