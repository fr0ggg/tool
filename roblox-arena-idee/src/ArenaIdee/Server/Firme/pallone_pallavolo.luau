-- PALLONE DA PALLAVOLO (stella E, colpo dall'alto): "ALZATA!" il pallone sale altissimo sopra di te mentre
-- un cerchio segna dove scendera' (sul nemico). Salti e "SCHIACCIATA!": il pallone scende dritto come un
-- fulmine, si pianta con un BOOM e rimbalza a campanile su un altro nemico vicino (nuovo cerchio), o di
-- nuovo sullo stesso se e' solo. All'ultimo tocco una rete di luce si alza e la scritta "PUNTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GOLD = Color3.fromRGB(255, 215, 60)
	local BLUE = Color3.fromRGB(50, 110, 255)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local c = G.fxColor(item.fx, cols[2] or GOLD)
		local r = 4 * math.clamp(item.size or 1, 0.8, 1.5)
		local ball = S.model(item, { height = 1.8 })
		S.remove(ball, 4)
		local hand = G.pos(u) + UP * 2
		local top = hand + UP * 16
		S.place(ball, CFrame.new(hand))
		S.say(u.model, "ALZATA!", c, 0.7)
		S.fly(ball, hand, top, 0.6, 0, nil, 2)
		S.seq({
			{ 0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local land = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				S.warn(land, r, 0.95, c)
				S.show("spot", land, { c = c, r = r, dur = 0.95 })
				S.seq({
					{ 0.55, function()
						if u.alive then
							S.fx("jump", { pos = S.ground(G.pos(u)) })
							S.say(u.model, "SCHIACCIATA!", c, 0.7)
						end
					end },
					{ 0.7, function()
						if not ball.Parent then
							return
						end
						S.fx("line", { from = top, to = land + UP, c = c, w = 0.6 })
						S.fly(ball, top, land + UP, 0.25, 0, function()
							if not S.alive(rec) then
								return
							end
							S.fx("boom", { pos = land, r = r, c = c })
							S.show("label", land + UP * 4, { tx = "BOOM!", c = c })
							S.hit(u, land, r, 10 * k, { knock = 45, up = 18, fx = item.fx, bag = rec })
							-- rimbalzo a campanile sul vicino (o sullo stesso)
							local second = nil
							local near = S.targets(u.team, land, 18)
							for i = 1, #near do
								local d = (G.pos(near[i].u) - land)
								if Vector3.new(d.X, 0, d.Z).Magnitude > r then
									second = near[i].u
									break
								end
							end
							second = second or S.enemy(u, 45)
							local to = S.ground(second and G.pos(second) or (land + dir * 8))
							S.warn(to, r * 0.8, 0.7, BLUE)
							S.fly(ball, land + UP, to + UP, 0.7, 9, function()
								if not S.alive(rec) then
									return
								end
								S.hit(u, to, r * 0.8, 5 * k, { knock = 30, stun = 0.4, fx = item.fx, bag = rec })
								S.fx("pop", { pos = to, r = 2, c = WHITE })
								local net = S.part({ size = Vector3.new(8, 3, 0.2), cf = S.face(to + UP * 1.5, dir) * CFrame.Angles(0, math.pi / 2, 0), color = BLUE, neon = true, transp = 0.5, life = 1 })
								S.anim(0.3, function(a)
									if net.Parent then
										net.Size = Vector3.new(8, 3 * a + 0.1, 0.2)
									end
								end)
								S.show("label", to + UP * 5, { tx = "PUNTO!", c = WHITE })
								S.fade(ball, 0.5)
							end, 1)
						end, 3)
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
