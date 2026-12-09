-- SPADA NELLA ROCCIA (stella E, sradica): davanti a te spunta un masso con una spada piantata. La tiri su
-- con tutta la roccia ("NNNGH!"): il masso trema, sale e si stacca in frantumi che piovono in cerchio
-- attorno (ogni frammento ha il suo cerchio d'avviso). Ti resta in mano la lama che si accende di luce:
-- tre fendenti ad arco verso il nemico, ognuno annunciato da una mezzaluna a terra. Alla fine la spada
-- si pianta di nuovo nel terreno con una colonna di luce ("LEGGENDA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 130, 125)
	local STEEL = Color3.fromRGB(215, 225, 235)
	local GOLD = Color3.fromRGB(255, 205, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local glow = G.fxColor(item.fx, cols[3] or GOLD)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local base = S.ground(spot)
			local rock = S.prop("boulder", "boulder", { cols[1] or STONE, STONE }, 3.2)
			S.place(rock, S.face(base, dir))
			S.remove(rock, 2)
			local blade = S.part({ size = Vector3.new(0.35, 4.2, 0.9), color = cols[2] or STEEL, mat = "Metal", life = 6.5 })
			local hilt = S.part({ size = Vector3.new(0.5, 0.4, 2.2), color = glow, mat = "Metal", life = 6.5 })
			local swordPos = base + UP * 4.6
			local function placeSword(cf)
				if blade.Parent then
					blade.CFrame = cf
					hilt.CFrame = cf * CFrame.new(0, 2.1, 0)
				end
			end
			placeSword(CFrame.new(swordPos))
			S.say(rock, "NNNGH!", glow, 1)
			-- 1) il masso trema e sale con la spada
			S.anim(0.7, function(a)
				local j = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.4 * (1 - a)
				if rock.Parent then
					S.place(rock, S.face(base + UP * (2.5 * a) + j, dir))
				end
				placeSword(CFrame.new(swordPos + UP * (2.5 * a) + j))
			end)
			S.shake(base, 1)
			-- 2) i frantumi piovono in cerchio (avvisi subito, colpo dopo 0,75 s)
			local pts = {}
			for i = 1, 6 do
				local ang = i * math.pi / 3
				pts[i] = S.ground(base + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6.5)
				S.warn(pts[i], 3, 0.75 + i * 0.05, STONE)
			end
			S.seq({
				{ 0.7, function()
					if rock.Parent then
						S.fx("uproot", { pos = base, r = 4 })
						S.remove(rock)
					end
					S.show("label", base + UP * 7, { tx = "CRACK!", c = STONE })
					for i = 1, 6 do
						local shard = S.part({ size = Vector3.new(1.4, 1.1, 1.2), color = cols[1] or STONE, mat = "Slate", cf = CFrame.new(base + UP * 3), life = 1.2 })
						S.fly(shard, base + UP * 3, pts[i] + UP * 0.5, 0.35 + i * 0.05, 5, function()
							S.remove(shard)
							if u and u.alive and S.alive(rec) then
								S.fx("thud", { pos = pts[i], r = 2 })
								S.hit(u, pts[i], 3, 4 * k, { knock = 25, fx = item.fx, bag = rec })
							end
						end, 1)
					end
				end },
			})
			-- 3) la lama si accende e va in mano a te: tre fendenti ad arco
			local foe
			local function slash(i)
				if not (u and u.alive and u.root and S.alive(rec)) then
					return
				end
				foe = foe and foe.alive and foe or S.enemy(u, 30)
				local from = G.pos(u)
				local d = foe and G.flatDir(from, G.pos(foe)) or S.dir(u)
				local side = Vector3.new(-d.Z, 0, d.X)
				-- mezzaluna d'avviso (tre cerchi in arco) ferma per 0,55 s
				for j = -1, 1 do
					S.warn(S.ground(from + (d + side * j * 0.6).Unit * 8), 3.5, 0.55, glow)
				end
				G.after(0.55, function()
					if not (u.alive and u.root and S.alive(rec)) then
						return
					end
					local sgn = (i % 2 == 0) and -1 or 1
					S.anim(0.25, function(a)
						if u.root then
							local ang = sgn * (-1.2 + 2.4 * a)
							local v = (d * math.cos(ang) + side * math.sin(ang))
							placeSword(CFrame.lookAt(G.pos(u) + UP * 1.5 + v * 3, G.pos(u) + UP * 1.5 + v * 6) * CFrame.Angles(-math.pi / 2, 0, 0))
						end
					end)
					S.fx("swing", { arc = 160, c = glow, model = u.model, n = 1, reach = 12 })
					S.cone(u, from, d, 13, 120, (i == 3 and 9 or 6) * k, { knock = (i == 3) and 60 or 30, up = (i == 3) and 25 or 0, fx = item.fx, bag = rec })
					S.show("label", from + d * 7 + UP * 4, { tx = (i == 3) and "SHHRING!" or "ZAN!", c = glow })
				end, "firma spada")
			end
			S.seq({
				{ 1.2, function()
					blade.Material = Enum.Material.Neon
					blade.Color = glow
					if u and u.alive then
						S.say(u.model, "E' MIA!", glow, 0.9)
						S.show("sparkle", u, { c = glow, n = 10 })
					end
				end },
				{ 1.3, function() slash(1) end },
				{ 2.2, function() slash(2) end },
				{ 3.1, function() slash(3) end },
				{ 4.3, function()
					if not (u and u.alive) then
						return
					end
					local p = S.front(u, 3)
					placeSword(CFrame.new(p + UP * 1.6))
					S.show("spot", p, { c = glow, dur = 1.2 })
					S.say(p + UP * 3, "LEGGENDA!", glow, 1.2)
					S.fade(blade, 1.4)
					S.fade(hilt, 1.4)
					rec.expires = G.now() + 1.5
				end },
			})
		end,
	}
end
