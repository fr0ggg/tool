-- PLASMA (stella F, arma): i dardi normali restano. Al primo colpo e poi ogni quarto spari una sfera di
-- vetro con dentro un nucleo di plasma e lampi viola che sbattono contro il vetro. La sfera avanza piano:
-- quando un nemico le passa vicino, un lampo sottile gli si attacca addosso (l'avviso) e mezzo secondo dopo
-- diventa una scarica vera, "ZAP!". Alla fine la sfera si incrina e scoppia: "FZZZT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(210, 230, 255)

	local function zigzag(segs, a, b, w, transp)
		local pts = { a }
		local d = b - a
		local side = d:Cross(UP)
		side = side.Magnitude > 0.01 and side.Unit or Vector3.new(1, 0, 0)
		for i = 1, #segs - 1 do
			pts[#pts + 1] = a + d * (i / #segs) + side * (math.random() - 0.5) * 1.6 + UP * (math.random() - 0.5) * 1.2
		end
		pts[#pts + 1] = b
		for i = 1, #segs do
			local p, q = pts[i], pts[i + 1]
			segs[i].Size = Vector3.new(w, w, math.max(0.1, (q - p).Magnitude))
			segs[i].CFrame = CFrame.lookAt((p + q) / 2, q)
			segs[i].Transparency = transp
		end
	end

	local function globe(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(200, 80, 255))
		local c2 = item.colors[2] or Color3.fromRGB(255, 255, 255)
		local dir = S.dir(u, ps.aim)
		local foe = G.nearestEnemy(u.team, G.pos(u) + dir * 14, 16)
		if foe then
			dir = G.flatDir(G.pos(u), G.pos(foe))
		end
		local s = math.clamp(item.size or 1, 0.8, 1.5)
		local pos = G.pos(u) + dir * 3 + UP * 1.5
		local glass = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3) * s, cf = CFrame.new(pos), color = GLASS, transp = 0.7, mat = "Glass", life = 3.4 })
		local core = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * s, cf = CFrame.new(pos), color = c2, neon = true, life = 3.4 })
		local inner = {}
		for i = 1, 3 do
			inner[i] = S.part({ size = Vector3.new(0.1, 0.1, 1), color = c1, neon = true, life = 3.4 })
		end
		-- due "tentacoli" di lampo verso i nemici: { bersaglio, segmenti, tempo }
		local arcs = {}
		for i = 1, 2 do
			local segs = {}
			for j = 1, 3 do
				segs[j] = S.part({ size = Vector3.new(0.1, 0.1, 1), color = c1, neon = true, transp = 1, life = 3.4 })
			end
			arcs[i] = { segs = segs }
		end
		S.say(glass, "BZZZ...", c1, 0.8)
		local RANGE = 10 * s
		local cracked = false
		S.loop(function(dt, t)
			if not (u.alive and glass.Parent and ps.weapon == w) or t > 2.6 then
				return false
			end
			pos = pos + dir * 9 * dt
			glass.CFrame = CFrame.new(pos)
			core.CFrame = CFrame.new(pos) * CFrame.Angles(t * 5, t * 7, 0)
			for i = 1, 3 do
				local a = t * 9 + i * 2.1
				local tip = pos + Vector3.new(math.cos(a), math.sin(a * 1.3) * 0.6, math.sin(a)) * 1.4 * s
				inner[i].Size = Vector3.new(0.1, 0.1, (tip - pos).Magnitude)
				inner[i].CFrame = CFrame.lookAt((pos + tip) / 2, tip)
			end
			for i = 1, 2 do
				local arc = arcs[i]
				if arc.t and not (arc.t.alive and (G.pos(arc.t) - pos).Magnitude <= RANGE + 3) then
					arc.t = nil
				end
				if not arc.t and (arc.next or 0) <= t then
					local list = S.targets(u.team, pos, RANGE)
					for j = 1, #list do
						local cand = list[j].u
						if cand ~= arcs[3 - i].t then
							arc.t, arc.at = cand, t
							break
						end
					end
				end
				if arc.t then
					local tp = G.pos(arc.t)
					local age = t - arc.at
					zigzag(arc.segs, pos, tp, (age < 0.5) and 0.08 or 0.3, (age < 0.5) and 0.6 or 0)
					if age >= 0.5 then
						S.fx("bolt", { from = pos, to = tp, c = c1 })
						S.show("label", tp + UP * 3, { tx = "ZAP!", c = c1 })
						S.hitOne(u, arc.t, 5 * k, { knock = 8, stun = 0.25, fx = item.fx, bag = w })
						arc.t, arc.next = nil, t + 0.4
					end
				else
					for j = 1, 3 do
						arc.segs[j].Transparency = 1
					end
				end
			end
			if t > 2.0 and not cracked then
				cracked = true
				S.warn(S.ground(pos + dir * 5.4), 6, 0.6, c1)
				S.say(glass, "CRACK...", c2, 0.6)
			end
			return true
		end, 3)
		S.seq({ { 2.6, function()
			if not (u.alive and glass.Parent and ps.weapon == w) then
				S.remove(glass)
				S.remove(core)
				return
			end
			S.show("label", pos + UP * 3, { tx = "FZZZT!", c = c1, size = 1.2 })
			S.show("props", pos, { c = GLASS, n = 10, mode = "wedge" })
			S.fx("nova", { pos = pos, r = 6, c = c1 })
			S.hit(u, S.ground(pos), 6, 7 * k, { knock = 35, fx = item.fx, bag = w })
			S.remove(glass)
			S.remove(core)
			for i = 1, 3 do
				S.remove(inner[i])
			end
			for i = 1, 2 do
				for j = 1, 3 do
					S.remove(arcs[i].segs[j])
				end
			end
		end } })
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return globe(ps, item, w)
		end,
	}
end
