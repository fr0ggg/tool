-- SEI SETTE (stella D, lancio): due grandi mani a palmo in su ti ballano ai lati, una su e una giu',
-- "SEI..." "SETTE!". Dal cielo cade un 6 gigante fatto di segmenti luminosi: si ribalta come una ruota
-- lungo la fila di cerchi d'avviso e travolge chi c'e'. Poi un 7 enorme precipita sul nemico (cerchio
-- d'avviso) e si pianta a terra come un palo, sbalzando in aria chi ci sta sopra. Infine sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PALM = Color3.fromRGB(255, 215, 170)
	-- segmenti stile display: x, y, orizzontale?
	local W, H, T = 3, 6, 0.9
	local SEG = {
		a = { 0, H / 2, true }, b = { W / 2, H / 4, false }, c = { W / 2, -H / 4, false }, d = { 0, -H / 2, true },
		e = { -W / 2, -H / 4, false }, f = { -W / 2, H / 4, false }, g = { 0, 0, true },
	}

	local function digit(list, color, s)
		local parts = {}
		for i = 1, #list do
			local sg = SEG[list[i]]
			local size = sg[3] and Vector3.new((W + T) * s, T * s, T * s) or Vector3.new(T * s, (H / 2 + T) * s, T * s)
			parts[i] = { p = S.part({ size = size, color = color, neon = true, life = 7 }), off = Vector3.new(sg[1] * s, sg[2] * s, 0) }
		end
		return parts
	end
	local function place(parts, cf)
		for i = 1, #parts do
			if parts[i].p.Parent then
				parts[i].p.CFrame = cf * CFrame.new(parts[i].off)
			end
		end
	end
	local function fadeAll(parts)
		for i = 1, #parts do
			if parts[i].p.Parent then
				S.fade(parts[i].p, 0.5)
			end
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			dir = dir or S.dir(u)
			local c6 = item.colors[1] or Color3.fromRGB(255, 240, 60)
			local c7 = item.colors[2] or Color3.fromRGB(255, 60, 60)
			local s = 1.3 * math.clamp(item.size or 1, 0.8, 1.6)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			-- le due mani che ballano su e giu'
			local hands = { S.part({ size = Vector3.new(1.4, 0.3, 1.8), color = PALM, life = 1.8 }), S.part({ size = Vector3.new(1.4, 0.3, 1.8), color = PALM, life = 1.8 }) }
			S.anim(1.5, function(a)
				if not (u and u.alive) then
					return
				end
				local p = G.pos(u)
				for i = 1, 2 do
					local sgn = i == 1 and 1 or -1
					local y = 1 + math.sin(a * math.pi * 6) * 1.2 * sgn
					hands[i].CFrame = S.face(p + side * 2.4 * sgn + dir * 1.2 + UP * y, dir)
				end
			end)
			S.say(u.model, "SEI...", c6, 0.6)
			local target, start, goal, d
			S.seq({
				{ 0.6, function()
					if u.alive then
						S.say(u.model, "SETTE!", c7, 0.8)
					end
				end },
				-- il 6 cade davanti a te; la sua strada e' segnata
				{ 0.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					target = S.enemy(u, 60)
					start = S.ground(G.pos(u) + dir * 5)
					goal = target and S.ground(G.pos(target)) or S.ground(start + dir * 18)
					d = G.flatDir(start, goal)
					if d.Magnitude < 0.1 then
						d = dir
					end
					goal = goal + d * 6
					for i = 1, 3 do
						S.warn(start:Lerp(goal, i / 3), 3 * s, 1.2, c6)
					end
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive and start) then
						return
					end
					local six = digit({ "a", "f", "g", "e", "d", "c" }, c6, s)
					local r = (H / 2 + T) * s
					S.anim(0.5, function(a)
						place(six, S.face(start + UP * (r + 40 * (1 - a) ^ 2), d))
					end, function()
						S.shake(start, 1)
						S.say(start + UP * r * 2, "SEI!", c6, 0.6)
						local seen = {}
						local prev = start + UP * r
						local len = (goal - start).Magnitude
						S.anim(len / 28, function(a)
							if not (S.alive(rec) and u.alive) then
								return
							end
							local c = start:Lerp(goal, a) + UP * r
							place(six, S.face(c, d) * CFrame.Angles(-a * len / r, 0, 0))
							S.sweep(u, prev, c, r * 0.8, 10 * k, { fx = item.fx, knock = 45, bag = rec }, seen)
							prev = c
						end, function()
							fadeAll(six)
						end)
					end)
				end },
				-- il 7 si pianta sul nemico
				{ 2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = S.enemy(u, 60)
					local at = t and S.ground(G.pos(t)) or S.ground(G.pos(u) + dir * 14)
					local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
					S.warn(at, R, 0.8, c7)
					local seven = digit({ "a", "b", "c" }, c7, s)
					local base = at + UP * (H / 2 - 0.5) * s
					S.anim(0.8, function(a)
						place(seven, S.face(base + UP * (60 * (1 - a) ^ 3), dir))
					end, function()
						if not (S.alive(rec) and u.alive) then
							fadeAll(seven)
							return
						end
						S.fx("crater", { pos = at, r = R })
						S.shake(at, 2)
						local n, list = S.hit(u, at, R, 9 * k, { fx = item.fx, knock = 10, bag = rec })
						for i = 1, #list do
							G.knock(list[i].u, UP * 80)
						end
						S.show("label", at + UP * 8, { tx = "SETTE!", c = c7 })
						S.anim(1.6, function(a)
							place(seven, S.face(base, dir) * CFrame.Angles(math.sin(a * 30) * 0.18 * (1 - a), 0, 0))
						end, function()
							fadeAll(seven)
						end)
					end)
				end },
			})
		end,
	}
end
