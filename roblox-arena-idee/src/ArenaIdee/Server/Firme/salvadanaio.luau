-- SALVADANAIO (stella E, lancio): lanci il porcellino di ceramica ad arco: vola girando e grugnisce
-- ("OINK OINK!"), con il cerchio rosa dove cadra'. CRASH! Si rompe in cocci sul nemico e dalla fessura
-- esplode una cascata di monetine che rimbalzano tutt'intorno: chi c'e' sotto ci scivola sopra e gira su se
-- stesso. Due monete rotolano di taglio fino a te e ti curano un pochino ("TLIN!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 190)
	local COIN = Color3.fromRGB(255, 205, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local pink = item.colors[1] or PINK
			local coin = G.fxColor(item.fx, COIN)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.6)
			dir = dir or S.dir(u)
			local pig = S.model(item, { height = 1.8 * math.clamp(item.size or 1, 0.7, 2) })
			S.remove(pig, 2)
			local from = G.pos(u) + UP * 2 + dir
			S.place(pig, S.face(from, dir))
			local land = nil
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive and pig.Parent) then
						return
					end
					local e = S.enemy(u, 50)
					land = S.ground(e and G.pos(e) or (from + dir * 14))
					S.warn(land, R, 0.8, pink)
					S.say(pig, "OINK OINK!", pink, 0.8)
					S.fly(pig, from, land + UP, 0.8, 7, nil, 2)
				end },
				-- CRASH: cocci, monetine e scivoloni
				{ 1.0, function()
					S.remove(pig)
					if not (S.alive(rec) and u.alive and land) then
						return
					end
					S.show("label", land + UP * 3, { tx = "CRASH!", c = pink })
					S.show("props", land + UP, { c = pink, n = 8, mode = "wedge" })
					S.show("glyphs", land + UP * 2, { tx = "$", c = coin, n = 10, mode = "burst", dur = 0.8 })
					S.fx("coins", { pos = land })
					local _, list = S.hit(u, land, R, 10 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						local v = list[i].u
						S.status(v, "slow", 1.5, 0.6, u)
						S.say(G.pos(v) + UP * 2, "SCIVOLO!", coin, 0.8)
						-- scivola di lato sulle monetine
						local a = math.random() * math.pi * 2
						G.knock(v, Vector3.new(math.cos(a), 0, math.sin(a)) * 45 + UP * 10)
					end
					-- monetine che saltellano attorno
					for i = 1, 6 do
						local a = i * math.pi / 3
						local c = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.8, 0.8), color = coin, mat = "Metal", life = 2 })
						S.fly(c, land + UP, land + Vector3.new(math.cos(a), 0.1, math.sin(a)) * (R * 0.8), 0.5, 2.5, function()
							S.fade(c, 0.8)
						end, 2)
					end
					-- due monete rotolano fino a te
					for i = 1, 2 do
						local c = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = coin, mat = "Metal", neon = item.fx ~= nil, life = 3 })
						local off = (i == 1 and 1 or -1) * 1.5
						S.anim(1.2, function(a)
							if not (u.alive and c.Parent) then
								return
							end
							local goal = G.pos(u)
							local d = G.flatDir(land, goal)
							local side = Vector3.new(-d.Z, 0, d.X)
							local p = S.ground(land:Lerp(goal, a)) + UP * 0.6 + side * off * (1 - a)
							c.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(-a * 20, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
						end, function()
							S.remove(c)
							if u.alive then
								G.heal(u, 4, u)
								S.say(G.pos(u) + UP * 2, "TLIN!", coin, 0.5)
							end
						end)
					end
				end },
			})
		end,
	}
end
