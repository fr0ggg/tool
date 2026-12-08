-- MULINELLO (stella C): un piccolo vortice d'aria nasce davanti a te e va a zig-zag verso i nemici come
-- una trottola ubriaca (un cerchio a terra segna sempre dove sta andando). Raccoglie le foglie, che gli
-- girano intorno, e chi tocca viene risucchiato e fatto girare in alto lungo l'imbuto ("GIRA TUTTO!").
-- Alla fine il mulinello si gonfia (cerchio d'avviso) e "PUFF!": sparpaglia foglie e nemici tutt'intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AIR = Color3.fromRGB(225, 235, 240)
	local LEAF = Color3.fromRGB(150, 170, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, AIR)
			rec.life = 7
			rec.expires = G.now() + 7
			local sz = math.max(1, math.sqrt(item.size or 1))
			local rings, leaves = {}, {}
			for i = 1, 4 do
				rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1 + i * 1.1 * sz, 1 + i * 1.1 * sz), color = c, transp = 0.55, life = 7.5 })
			end
			for i = 1, 6 do
				leaves[i] = S.part({ size = Vector3.new(0.6, 0.1, 0.4), color = (i % 2 == 0) and LEAF or Color3.fromRGB(200, 120, 50), life = 7.5 })
			end
			local pos = S.ground(spot)
			local caught = {}
			local lastHit = {}
			local nextWarn = 0
			local zig = 1
			local zigT = 0
			S.say(pos + UP * 4, "FRRRR!", c, 0.8)
			local function cleanup()
				for i = 1, #rings do
					S.remove(rings[i])
				end
			end
			S.loop(function(dt, t)
				if not (S.alive(rec) and u and u.alive) then
					cleanup()
					for i = 1, #leaves do
						S.remove(leaves[i])
					end
					return false
				end
				local grow = math.min(1, t / 0.5)
				for i = 1, 4 do
					local y = i * 1.3 * sz
					rings[i].CFrame = CFrame.new(pos + UP * y + Vector3.new(math.sin(t * 7 + i) * 0.3 * i, 0, 0)) * CFrame.Angles(0, t * 12, math.pi / 2)
					rings[i].Transparency = 1 - 0.45 * grow
				end
				for i = 1, #leaves do
					local a = t * 6 + i
					local rr = 1.5 + (i % 3) * sz
					leaves[i].CFrame = CFrame.new(pos + Vector3.new(math.cos(a) * rr, 1 + (i % 4) * 1.2 * sz, math.sin(a) * rr)) * CFrame.Angles(a, a * 2, 0)
				end
				if t < 4.5 then
					-- zig-zag verso il nemico piu' vicino
					zigT = zigT + dt
					if zigT > 0.6 then
						zigT = 0
						zig = -zig
					end
					local e = S.enemy(u, 40)
					local fwd = e and G.flatDir(pos, G.pos(e)) or (dir or S.dir(u))
					local side = Vector3.new(-fwd.Z, 0, fwd.X)
					local move = (fwd + side * zig * 0.8).Unit
					if t >= nextWarn then
						nextWarn = t + 0.5
						S.warn(S.ground(pos + move * 5), 2.5 * sz, 0.6, c)
					end
					if t > 0.6 then
						pos = S.ground(pos + move * 8 * dt)
					end
					-- risucchio e giri lungo l'imbuto
					for _, ee in ipairs(G.targets(u.team, pos + UP * 1.5, 2.6 * sz)) do
						local o = ee.u
						if not caught[o] then
							caught[o] = true
							S.status(o, "lift", 1.5, 1, u)
							S.say(G.pos(o) + UP * 3, "GIRA TUTTO!", c, 0.9)
						end
					end
					for o in pairs(caught) do
						if o.alive then
							local tp = G.pos(o)
							local a = t * 5
							local want = pos + Vector3.new(math.cos(a), 0, math.sin(a)) * 2
							G.pull(o, Vector3.new(want.X - tp.X, 0.15, want.Z - tp.Z) * 0.4)
							if t - (lastHit[o] or -9) > 0.6 then
								lastHit[o] = t
								S.hitOne(u, o, 2 * k, { knock = 0, fx = item.fx, bag = rec })
							end
						end
					end
					return true
				end
				-- il finale: si gonfia e sparpaglia tutto
				local at = pos
				local r = 7 * sz
				S.warn(at, r, 0.6, c)
				S.anim(0.6, function(a)
					for i = 1, 4 do
						if rings[i].Parent then
							local s = (1 + i * 1.1 * sz) * (1 + a)
							rings[i].Size = Vector3.new(0.6, s, s)
						end
					end
				end, function()
					cleanup()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", at + UP * 5, { tx = "PUFF!", c = c })
					S.show("ring", at, { c = c, r = r + 3, n = 2 })
					for i = 1, #leaves do
						local ang = (i / #leaves) * math.pi * 2
						S.fly(leaves[i], leaves[i].Position, S.ground(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 10), 0.7, 4, function()
							S.remove(leaves[i])
						end, 2)
					end
					local list = G.targets(u.team, at + UP * 1.5, r)
					S.hit(u, at + UP * 1.5, r, 8 * k, { knock = 20, fx = item.fx, bag = rec })
					for i = 1, #list do
						G.knock(list[i].u, G.flatDir(at, G.pos(list[i].u)) * 65 + UP * 35)
					end
				end)
				return false
			end, 7)
		end,
	}
end
