-- YOYO (stella D, arma): i colpi normali (va e torna) restano, con un "ZIIIP!" ogni tanto. Al quarto
-- colpo e poi ogni sei, il GIRO DEL MONDO: il filo si allunga, il yoyo scende ai tuoi piedi girando
-- come una trottola mentre attorno a te si allarga un cerchio (l'avviso), poi parte in un grande giro
-- tutto attorno, sibilando, e spazza via chi c'e' sul percorso. Alla fine risale in mano "ZIIIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRING = Color3.fromRGB(245, 245, 245)

	local function world(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.8)
		local c1 = item.colors[1] or Color3.fromRGB(220, 40, 40)
		local c2 = item.colors[2] or Color3.fromRGB(240, 240, 240)
		local glow = G.fxColor(item.fx, c1)
		local R = 9 * sz
		item.ready = math.max(item.ready or 0, G.now() + 2)
		local halves = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2, 2), color = c1, life = 2.2 }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2, 2), color = c2, life = 2.2 }),
		}
		local cord = S.part({ size = Vector3.new(0.1, 0.1, 1), color = STRING, neon = true, life = 2.2 })
		S.say(u.model, "GIRO DEL MONDO!", glow, 1)
		local p0 = S.ground(G.pos(u))
		S.warn(p0, R + 1, 0.6, glow)
		S.show("ring", p0, { c = glow, r = R, n = 2 })
		local seen = {}
		local last = nil
		local base = math.atan2(u.root.CFrame.LookVector.Z, u.root.CFrame.LookVector.X)
		S.anim(1.7, function(a, dt)
			if not (u.alive and u.root) then
				return
			end
			local hand = u.root.Position + UP * 0.8
			local tt = a * 1.7
			local pos
			if tt < 0.6 then
				-- scende ai piedi e gira sul posto
				pos = hand:Lerp(S.ground(hand) + UP * 1, math.min(1, tt / 0.3))
			elseif tt < 1.4 then
				local f = (tt - 0.6) / 0.8
				local ang = base + f * math.pi * 2
				pos = S.ground(hand) + UP * 2 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
				if last then
					local hits = S.sweep(u, last, pos, 2.2, 7 * k, { knock = 45, fx = item.fx, bag = w }, seen)
					for j = 1, #hits do
						S.show("label", hits[j], { tx = "ZING!", c = glow, size = 0.6 })
					end
				end
				last = pos
			else
				local f = (tt - 1.4) / 0.3
				local from = last or hand
				pos = from:Lerp(hand, math.min(1, f))
			end
			local spin = CFrame.Angles(0, 0, tt * 40)
			local face = CFrame.lookAt(pos, pos + G.flatDir(hand, pos)) * CFrame.Angles(0, math.pi / 2, 0)
			halves[1].CFrame = face * CFrame.new(-0.3, 0, 0) * spin
			halves[2].CFrame = face * CFrame.new(0.3, 0, 0) * spin
			local d = pos - hand
			cord.Size = Vector3.new(0.1, 0.1, math.max(0.2, d.Magnitude))
			cord.CFrame = CFrame.lookAt(hand + d / 2, pos)
		end, function()
			S.remove(halves[1])
			S.remove(halves[2])
			S.remove(cord)
			if u.alive then
				S.say(u.model, "ZIIIP!", glow, 0.6)
			end
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 6 ~= 4 then
				return false
			end
			return world(ps, item, w)
		end,
		onUse = function(ps, item, w)
			if w and (w.n or 0) % 6 == 2 and ps.unit and ps.unit.alive then
				S.show("label", ps.unit, { tx = "ZIIIP!", c = item.colors[1], size = 0.6 })
			end
		end,
	}
end
