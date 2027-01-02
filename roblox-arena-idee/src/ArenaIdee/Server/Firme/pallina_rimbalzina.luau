-- PALLINA RIMBALZINA (stella M, throw): la pallina impazzita che rimbalza da un nemico all'altro resta.
-- In piu' attorno al nemico spuntano quattro sponde di gomma colorata, come un recinto da flipper:
-- "IN GABBIA!". Una seconda pallina ci entra e rimbalza da una sponda all'altra a tutta velocita',
-- contando i rimbalzi ("1!", "2!"...). Al sesto vola altissima, "BOING!", e ricade al centro con un
-- botto che sparpaglia le sponde.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(80, 230, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(255, 60, 200)
			local c2 = item.colors[2] or Color3.fromRGB(170, 255, 60)
			local c = G.fxColor(item.fx, c1)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			local H = 6 * s
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local L = 3.9
				local walls = {}
				local sides = { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }
				for i = 1, 4 do
					local n = sides[i]
					local w = S.part({ size = Vector3.new(0.5, 2.5, 2 * H + 0.5), color = (i % 2 == 0) and c2 or RUBBER, neon = true, transp = 0.35, life = L })
					walls[i] = { p = w, n = n }
				end
				local function placeWalls(h, tilt)
					for i = 1, 4 do
						local n = walls[i].n
						local cf = CFrame.lookAt(P + n * H, P + n * H + Vector3.new(-n.Z, 0, n.X))
						walls[i].p.CFrame = cf * CFrame.new(0, -1.3 + h * 2.6, 0) * CFrame.Angles(0, 0, tilt)
					end
				end
				placeWalls(0, 0)
				S.anim(0.4, function(a)
					placeWalls(S.ease.back(a), 0)
				end)
				S.say(P + UP * 7, "IN GABBIA!", RUBBER, 0.8)
				S.warn(P, H, 0.8, c)
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6) * s, color = c1, neon = true, life = L })
				S.fly(ball, G.pos(u) + UP * 3, P + Vector3.new(H - 1, 2.5, 0.7), 0.8, 5)
				local bs = { p = P + Vector3.new(H - 1, 0, 0.7), v = Vector3.new(-1, 0, -0.15).Unit * 55, n = 0, t = 0, on = false, seen = {}, hits = 0 }
				G.after(0.8, function()
					bs.on = true
				end, "rimbalzina via")
				S.loop(function(dt)
					if not (ball.Parent and S.alive(rec) and u.alive) or bs.n >= 6 then
						return false
					end
					if not bs.on then
						return true
					end
					bs.t = bs.t + dt
					if bs.t > 0.45 then
						bs.t = 0
						bs.seen = {}
					end
					local prev = ball.Position
					local p = bs.p + bs.v * dt
					local off = p - P
					if math.abs(off.X) > H - 0.9 or math.abs(off.Z) > H - 0.9 then
						-- rimbalzo impazzito: riparte verso il centro (piu' o meno)
						bs.n = bs.n + 1
						p = P + Vector3.new(math.clamp(off.X, -H + 1, H - 1), 0, math.clamp(off.Z, -H + 1, H - 1))
						local jit = Vector3.new(math.random() * 3 - 1.5, 0, math.random() * 3 - 1.5)
						local nd = G.flatDir(p, P + jit)
						if nd.Magnitude < 0.1 then
							nd = -bs.v.Unit
						end
						bs.v = nd * (55 + bs.n * 6)
						S.show("label", p + UP * 4, { tx = tostring(bs.n) .. "!", c = c2, size = 0.7 })
						S.show("ring", p + UP * 2, { c = RUBBER, r = 2, n = 1 })
					end
					bs.p = p
					local np = p + UP * (2.4 + math.abs(math.sin(G.now() * 14)) * 1.4 * s)
					ball.CFrame = CFrame.new(np)
					if bs.hits < 4 then
						local got = S.sweep(u, prev, np, 1.1 * s, 4 * k, { knock = 8, fx = item.fx, bag = rec }, bs.seen)
						bs.hits = bs.hits + #got
					end
					return true
				end, L)
				-- finale: BOING! in alto e giu' al centro
				G.after(2.6, function()
					if not (ball.Parent and S.alive(rec) and u.alive) then
						return
					end
					bs.n = 6
					S.say(ball, "BOING!", c1, 0.6)
					S.warn(P, 4 * s, 0.7, c)
					S.fly(ball, ball.Position, P + UP * 1.2, 0.7, 18)
					G.after(0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SBOING!", c = c2, size = 1.3 })
						S.fx("thud", { pos = P, r = 4 * s })
						S.show("confetti", P + UP * 3, { c = c1, c2 = c2, n = 12 })
						S.hit(u, P, 4 * s, 7 * k, { knock = 20, up = 14, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							placeWalls(1, a * 1.4)
						end)
						for i = 1, 4 do
							S.fade(walls[i].p, 0.5)
						end
						S.fade(ball, 0.5)
					end, "rimbalzina botto")
				end, "rimbalzina boing")
			end, "pallina rimbalzina")
		end,
	}
end
