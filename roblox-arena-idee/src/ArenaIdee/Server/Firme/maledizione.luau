-- MALEDIZIONE (stella H, colpo): gridi "MALEDIZIONE!" e la parolaccia da fumetto prende vita: sopra la
-- testa del nemico si forma una nuvola viola e i simboli arrabbiati # @ % ci girano attorno come mosche
-- (cerchio viola: l'avviso). Poi gli piovono in testa uno alla volta, "#!", "@!", "%!", e alla fine cade un
-- enorme PUNTO ESCLAMATIVO che lo pianta per terra: chi c'e' sotto resta avvelenato e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(150, 60, 220)
	local SMOG = Color3.fromRGB(60, 30, 80)
	local TOXIC = Color3.fromRGB(140, 255, 90)
	local SYM = { "#!", "@!", "%!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or VIOLET)
			local P
			local bits, cloud, down = {}, {}, {}
			local shapes = { "Block", "Ball", "Wedge" }
			S.say(u.model, "MALEDIZIONE!", c, 0.9)
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					for i = 1, 3 do
						cloud[i] = S.part({ shape = "Ball", size = Vector3.new(3.4, 2.4, 3.4), color = SMOG, transp = 0.2, life = 3.4,
							cf = CFrame.new(P + UP * 8.5 + Vector3.new((i - 2) * 2.2, (i == 2) and 0.6 or 0, 0)) })
					end
					for i = 1, 3 do
						bits[i] = S.part({ shape = (shapes[i] ~= "Block") and shapes[i] or nil, size = Vector3.new(0.9, 0.9, 0.9),
							color = (i == 2) and TOXIC or c, neon = true, life = 3 })
					end
					S.warn(P, 5, 1.0, c)
					S.show("glyphs", P + UP * 7, { tx = "#@%!", c = c, n = 8, mode = "spin", dur = 1.2 })
					S.loop(function(dt, t)
						if not (S.alive(rec) and bits[3].Parent) then
							return false
						end
						for i = 1, 3 do
							local b = bits[i]
							if b.Parent and not down[i] then
								local a = t * 5 + i * 2.1
								b.CFrame = CFrame.new(P + UP * (6 + math.sin(t * 9 + i) * 0.5) + Vector3.new(math.cos(a), 0, math.sin(a)) * 3) * CFrame.Angles(t * 4, t * 3, 0)
							end
						end
						return true
					end, 2)
				end },
			})
			-- i tre simboli piovono in testa
			for i = 1, 3 do
				G.after(1.2 + (i - 1) * 0.22, function()
					local b = bits[i]
					if not (S.alive(rec) and u.alive and P and b and b.Parent) then
						return
					end
					down[i] = true
					S.fly(b, b.Position, P + UP * 1.5, 0.1, 0, function()
						S.show("label", P + UP * (4 + i * 0.5), { tx = SYM[i], c = c, size = 0.7 + i * 0.1 })
						S.hit(u, P, 5, 3 * k, { knock = 6, fx = item.fx, bag = rec })
						S.remove(b)
					end)
				end, "maledizione")
			end
			-- il punto esclamativo gigante
			G.after(1.45, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				S.warn(P, 5, 0.6, TOXIC)
				local bar = S.part({ size = Vector3.new(1.2, 4, 1.2), color = c, neon = true, life = 2.4 })
				local dot = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = c, neon = true, life = 2.4 })
				S.anim(0.6, function(a)
					local y = 22 - 8 * a + math.sin(a * 30) * 0.2
					if bar.Parent then
						bar.CFrame = CFrame.new(P + UP * (y + 3.2))
						dot.CFrame = CFrame.new(P + UP * y)
					end
				end, function()
					S.anim(0.12, function(a)
						local y = 14 - 13.2 * a
						if bar.Parent then
							bar.CFrame = CFrame.new(P + UP * (y + 3.2))
							dot.CFrame = CFrame.new(P + UP * y)
						end
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7, { tx = "!!!", c = TOXIC, size = 1.4 })
						S.fx("blast", { c = c, pos = P, r = 5 })
						S.shake(P, 0.7)
						local n, list = S.hit(u, P, 5, 8 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
						for j = 1, n do
							S.status(list[j].u, "confuse", 2.5, 1, u)
						end
						for j = 1, #cloud do
							S.fade(cloud[j], 0.6)
						end
						G.after(0.8, function()
							S.fade(bar, 0.4)
							S.fade(dot, 0.4)
						end, "maledizione")
					end)
				end)
			end, "maledizione")
		end,
	}
end
