-- PALLA AVVELENATA (stella E, lancio): sotto il nemico si accende un mirino a croce che gira (avviso),
-- poi la palla parte a tutta. Se lo prende: "FUORI!", un cerchio di gioco si disegna attorno a lui e la
-- botta lo spinge fuori dal campo, lento e mogio per 2 s. Poi la palla rimbalza sul nemico piu' vicino;
-- se non c'e' nessun altro torna da te e la riprendi al volo: "PRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)

	local function reticle(at, c, time)
		local bars = {}
		for i = 1, 2 do
			bars[i] = S.part({ size = Vector3.new(5, 0.12, 0.3), color = c, neon = true, transp = 0.2, life = time + 0.1 })
		end
		S.anim(time, function(a)
			for i = 1, 2 do
				if bars[i].Parent then
					bars[i].CFrame = CFrame.new(at + UP * 0.15) * CFrame.Angles(0, a * 3 + i * math.pi / 2, 0)
				end
			end
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RED)
			local ball = S.model(item, { height = 1.6 * math.clamp(item.size or 1, 0.8, 1.6) })
			S.remove(ball, 5)
			local hand = G.pos(u) + UP * 2.5
			S.place(ball, CFrame.new(hand))
			S.say(u.model, "PRENDI QUESTA!", c, 0.7)
			local function throw(t, from, last)
				local at = S.ground(t and G.pos(t) or (G.pos(u) + (dir or S.dir(u)) * 18))
				S.warn(at, 3, 0.6, c)
				reticle(at, c, 0.6)
				G.after(0.6, function()
					if not (S.alive(rec) and u.alive and ball.Parent) then
						return
					end
					S.fly(ball, from, at + UP * 2, 0.3, 1.5, function()
						if not (S.alive(rec) and u.alive and ball.Parent) then
							return
						end
						local _, list = S.hit(u, at, 3, (last and 6 or 8) * k, { knock = 70, fx = item.fx, bag = rec })
						local got = list and list[1] and list[1].u
						if got then
							S.show("label", at + UP * 5, { tx = "FUORI!", c = c })
							S.show("ring", at, { c = Color3.new(1, 1, 1), r = 7, n = 1 })
							S.status(got, "slow", 2, 0.5, u)
							S.say(got.model or at, "UFFA...", Color3.new(1, 1, 1), 1.2)
						else
							S.show("label", at + UP * 4, { tx = "MANCATA!", c = c })
						end
						-- rimbalzo: sul nemico piu' vicino che non e' quello appena colpito
						local nxt = nil
						if not last then
							local near = S.targets(u.team, at, 26)
							for i = 1, #near do
								if near[i].u ~= got then
									nxt = near[i].u
									break
								end
							end
						end
						if nxt then
							throw(nxt, at + UP * 2, true)
						else
							S.fly(ball, at + UP * 2, G.pos(u) + UP * 2.5, 0.6, 5, function()
								S.say(u.model, "PRESA!", c, 0.8)
								S.fade(ball, 0.4)
							end, 2)
						end
					end, 3)
				end, "palla")
			end
			G.after(0.25, function()
				if S.alive(rec) and u.alive and ball.Parent then
					throw(S.enemy(u, 50), hand, false)
				end
			end, "palla")
		end,
	}
end
