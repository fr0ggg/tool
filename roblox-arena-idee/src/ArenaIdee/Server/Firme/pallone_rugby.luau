-- PALLONE DA RUGBY (stella G, throw): la palla ovale parte ballonzolando verso il nemico e atterra con un
-- rimbalzo storto. Attorno a lui spuntano da terra quattro sacchi da placcaggio a strisce: "MISCHIA!",
-- un cerchio si accende e i sacchi si buttano tutti insieme al centro: "PLACCAGGIO!". Dal mucchio la palla
-- schizza in alto, passa in mezzo a due pali che spuntano da terra ("META!") e ricade dove capita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(130, 75, 40)
	local PAD = Color3.fromRGB(40, 90, 200)
	local WHITE = Color3.fromRGB(240, 240, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or BROWN)
			local pad = item.colors[2] or WHITE
			local ball = S.prop("ball", "rugby", { item.colors[1] or BROWN, pad }, 1.6 * math.clamp(item.size or 1, 0.8, 1.6))
			S.remove(ball, 4.6)
			S.place(ball, CFrame.new(G.pos(u) + UP * 2))
			local P, side, bags
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					local d = G.flatDir(G.pos(u), P)
					side = Vector3.new(-d.Z, 0, d.X)
					S.warn(P, 4, 0.7, c)
					S.say(u.model, "PASSAAA!", c, 0.6)
					S.fly(ball, G.pos(u) + UP * 2, P + UP * 0.9, 0.6, 7, nil, 3)
				end },
				-- rimbalzo storto e i sacchi da placcaggio
				{ 0.85, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.show("label", P + UP * 4, { tx = "BOING?", c = c, size = 0.8 })
					S.fly(ball, P + UP * 0.9, P + side * 1.5 + UP * 0.9, 0.3, 2, nil, 2)
					S.warn(P, 4, 0.85, PAD)
					S.say(P + UP * 5, "MISCHIA!", PAD, 0.8)
					bags = {}
					for i = 1, 4 do
						local a = i * math.pi / 2 + 0.4
						local off = Vector3.new(math.cos(a), 0, math.sin(a)) * 7
						local b = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.8, 1.8), color = PAD, mat = "Fabric", life = 3 })
						local s = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.9, 1.9), color = WHITE, mat = "Fabric", life = 3 })
						bags[i] = { b = b, s = s, off = off, off0 = off, y = -2, lean = 0 }
					end
					S.anim(0.3, function(a)
						for i = 1, 4 do
							bags[i].y = -2 + 4 * S.ease.back(a)
						end
					end)
				end },
				-- PLACCAGGIO: i sacchi si buttano al centro
				{ 1.7, function()
					if not (S.alive(rec) and bags) then
						return
					end
					S.anim(0.2, function(a)
						for i = 1, 4 do
							bags[i].off = bags[i].off0 * (1 - a * 0.6)
							bags[i].lean = 80 * a
						end
					end, function()
						S.show("label", P + UP * 5, { tx = "PLACCAGGIO!", c = PAD, size = 1.2 })
						S.shake(P, 1)
						S.hit(u, P, 4.5, 10 * k, { knock = 12, stun = 0.7, fx = item.fx, bag = rec })
					end)
				end },
				-- la palla schizza fuori e passa tra i pali
				{ 2.3, function()
					if not (S.alive(rec) and P) then
						return
					end
					local back = P + G.flatDir(G.pos(u), P) * 6
					for i = -1, 1, 2 do
						S.part({ size = Vector3.new(0.4, 9, 0.4), color = WHITE, life = 1.8, cf = CFrame.new(back + side * (2.5 * i) + UP * 4.5) })
					end
					S.part({ size = Vector3.new(5.4, 0.4, 0.4), color = WHITE, life = 1.8, cf = CFrame.lookAt(back + UP * 3, back + UP * 3 + side) * CFrame.Angles(0, math.rad(90), 0) })
					S.fly(ball, P + UP * 1.5, back + UP * 7, 0.5, 6, function()
						S.show("label", back + UP * 10, { tx = "META!", c = c, size = 1.3 })
						S.show("confetti", back + UP * 7, { c = PAD, c2 = WHITE, n = 25 })
					end, 2)
				end },
				-- ricade dove capita: ultimo rimbalzo
				{ 2.9, function()
					if not (S.alive(rec) and P) then
						return
					end
					local Q = S.ground(P + Vector3.new(math.random() * 6 - 3, 0, math.random() * 6 - 3))
					S.warn(Q, 3, 0.6, c)
					S.fly(ball, S.cf(ball).Position, Q + UP * 0.9, 0.6, 3, function()
						S.show("label", Q + UP * 3, { tx = "TUMP!", c = c, size = 0.8 })
						S.hit(u, Q, 3, 4 * k, { knock = 20, up = 15, fx = item.fx, bag = rec })
						S.status(G.nearestEnemy(u.team, Q, 3), "confuse", 1, 1, u)
						S.fade(ball, 0.6)
					end, 3)
				end },
			})
			-- i sacchi seguono il loro posto attorno a P
			S.loop(function()
				if not S.alive(rec) then
					return false
				end
				if bags and P then
					for i = 1, 4 do
						local g = bags[i]
						if not g.b.Parent then
							return false
						end
						local pos = P + g.off + UP * g.y
						local cf = CFrame.lookAt(pos, P + UP * g.y) * CFrame.Angles(math.rad(-g.lean), 0, 0) * CFrame.Angles(0, 0, math.rad(90))
						g.b.CFrame = cf
						g.s.CFrame = cf
					end
				end
				return true
			end, 4.6)
		end,
	}
end
