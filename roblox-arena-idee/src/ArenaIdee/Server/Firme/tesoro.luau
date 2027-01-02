-- TESORO (stella C, bomba): la cassa del bottino cade davanti a te e trema tintinnando ("TINTIN...")
-- con un conto alla rovescia. Il coperchio salta via e il tesoro esplode in una fontana di monete e
-- gemme che piovono attorno. I nemici vicini non resistono: "OOH! MIO!", vengono attirati verso la gemma
-- piu' vicina e si chinano a raccoglierla... ma le gemme lampeggiano rosse: erano TRAPPOLE, e scoppiano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local GEMS = { Color3.fromRGB(80, 220, 255), Color3.fromRGB(255, 70, 120), Color3.fromRGB(120, 255, 110), Color3.fromRGB(190, 110, 255) }
	local RED = Color3.fromRGB(255, 50, 40)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local gold = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, gold)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local R = 9 * sz
		local base = S.ground(spot)
		local chest = S.model(item, { height = 2.4 * sz })
		local look = S.face(base, -dir)
		-- 1) cade e trema
		S.fly(chest, base + UP * 14, base, 0.4, 0, function()
			S.fx("thud", { pos = base, r = 3 })
		end)
		S.seq({
			{ 0.4, function()
				if not S.alive(rec) then
					return
				end
				S.say(chest, "TINTIN...", gold, 1.2)
				S.show("count", chest, { n = 3, tx = "BOTTINO!", c = gold, dur = 1.2 })
				S.warn(base, R, 1.2, c)
				S.anim(1.2, function(a)
					if chest.Parent then
						S.place(chest, look * CFrame.new(math.sin(a * 60) * 0.15 * a, 0, 0) * CFrame.Angles(0, 0, math.sin(a * 50) * 0.08 * a))
					end
				end)
			end },
			-- 2) il coperchio salta, esplosione di monete
			{ 1.6, function()
				if not (S.alive(rec) and u and u.alive) then
					S.remove(chest)
					return
				end
				local lid = S.part({ size = Vector3.new(2.4, 0.5, 1.4) * sz, color = item.colors[1] or Color3.fromRGB(140, 90, 50), mat = "Wood", life = 2 })
				S.fly(lid, base + UP * 2.4 * sz, base + dir * 6 + UP * 0.3, 0.9, 10, function()
					S.fade(lid, 0.3)
				end, 3)
				S.boom(u, base + UP, R, 9 * k, { knock = 30, fx = item.fx, c = gold, bag = rec })
				S.fx("coins", { pos = base + UP * 2 })
				S.show("glyphs", base + UP * 2, { tx = "$", c = gold, n = 12, r = R, mode = "burst" })
				S.fade(chest, 0.6)
				-- 3) gemme che piovono attorno
				local gems = {}
				for i = 1, 5 do
					local ang = (i / 5) * math.pi * 2
					local land = S.ground(base + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (4 + math.random() * 3) * sz)
					local gc = GEMS[(i - 1) % #GEMS + 1]
					local gem = S.part({ size = Vector3.new(0.9, 1.2, 0.9) * sz, color = gc, neon = true, life = 4 })
					gems[i] = { part = gem, pos = land, c = gc }
					S.fly(gem, base + UP * 2, land + UP * 0.6, 0.6, 8, nil, 2)
				end
				-- 4) i nemici vengono attirati verso le gemme
				local list = G.targets(u.team, base, R + 6)
				for i = 1, #list do
					local o = list[i].u
					S.say(G.pos(o) + UP * 3, "OOH! MIO!", gold, 1)
					S.status(o, "slow", 1.6, 1, u)
				end
				S.loop(function(dt, t)
					if not (S.alive(rec) and u.alive) or t > 1.4 then
						return false
					end
					for i = 1, #list do
						local o = list[i].u
						if o.alive and t > 0.6 then
							local best, bd = nil, 1e9
							for j = 1, #gems do
								local d = (gems[j].pos - G.pos(o)).Magnitude
								if d < bd then
									best, bd = gems[j], d
								end
							end
							if best and bd > 1 then
								local d = best.pos - G.pos(o)
								G.pull(o, Vector3.new(d.X, 0, d.Z) * math.min(1, dt * 3))
							end
						end
					end
					return true
				end, 2)
				-- 5) erano trappole: lampeggiano e scoppiano
				G.after(1.0, function()
					for i = 1, #gems do
						local g = gems[i]
						if g.part.Parent then
							S.warn(g.pos, 2.5, 0.7, RED)
							S.anim(0.7, function(a)
								if g.part.Parent then
									g.part.Color = (math.floor(a * 10) % 2 == 0) and RED or g.c
									g.part.CFrame = CFrame.new(g.pos + UP * 0.6) * CFrame.Angles(0, a * 12, 0)
								end
							end, function()
								S.remove(g.part)
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.fx("pop", { pos = g.pos, r = 2.5, c = g.c })
								S.hit(u, g.pos, 2.5, 4 * k, { knock = 25, fx = item.fx, bag = rec })
							end)
						end
					end
					S.say(base + UP * 3, "ERANO FINTE!", RED, 1)
				end, "gemme trappola")
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			dir = dir or S.dir(S.owner(rec))
			dir = Vector3.new(dir.X, 0, dir.Z)
			if dir.Magnitude < 0.01 then
				dir = Vector3.new(0, 0, -1)
			end
			run(rec, spot, dir.Unit)
		end,
	}
end
