-- LASER (stella B, arma): i raggi normali restano. Al primo colpo (e poi uno si' e uno no) un cristallo
-- si accende sopra la tua mano e in aria compaiono degli specchi, ognuno appena dietro a un nemico (gli altri a zig-zag).
-- Per un attimo si vede il percorso tratteggiato; poi il raggio parte dal cristallo e rimbalza di specchio
-- in specchio colpendo tutti quelli che attraversa. Alla fine gli specchi si incrinano e vanno in pezzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAY = Color3.fromRGB(255, 60, 90)
	local GLASS = Color3.fromRGB(200, 240, 255)

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function zigzag(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or RAY)
		local dir = S.dir(u, ps.aim)
		local nMirrors = math.clamp(3 + (item.count or 1), 4, 6)
		item.ready = math.max(item.ready or 0, G.now() + 2.2)

		-- 1) il cristallo e gli specchi
		local hand = u.root.Position + UP * 2.5
		local crystal = S.part({ size = Vector3.new(0.7, 1.3, 0.7), color = c, neon = true, transp = 0.1, cf = CFrame.new(hand), life = 1.8 })
		S.anim(1.2, function(a)
			if crystal.Parent and u.alive and u.root then
				hand = u.root.Position + UP * 2.5
				crystal.CFrame = CFrame.new(hand) * CFrame.Angles(0, a * 12, 0.4)
			end
		end, function()
			S.fade(crystal, 0.3)
		end)
		S.say(u.model, "SPECCHI!", GLASS, 0.7)

		local pts = { hand }
		local prev = hand
		local heading = dir
		local list = G.targets(u.team, G.pos(u) + dir * 18, 26)
		local used = 0
		for i = 1, #list do
			if used >= nMirrors - 1 then
				break
			end
			local o = list[i].u
			local p = G.pos(o) + UP * 0.5
			local d = p - prev
			if d.Magnitude > 2 then
				local m = p + d.Unit * 3
				pts[#pts + 1] = m
				heading = Vector3.new(d.X, 0, d.Z).Unit
				prev = m
				used = used + 1
			end
		end
		local zig = 1
		while #pts < nMirrors + 1 do
			zig = -zig
			local m = prev + rotY(heading, zig * 0.9) * 10
			m = Vector3.new(m.X, S.ground(m).Y + 3, m.Z)
			pts[#pts + 1] = m
			prev = m
		end

		local mirrors = {}
		for i = 2, #pts do
			local p = pts[i]
			local inD = (p - pts[i - 1])
			local face = Vector3.new(inD.X, 0, inD.Z)
			if face.Magnitude < 0.01 then
				face = dir
			end
			local m = S.part({ size = Vector3.new(2.4, 0.2, 0.2), color = GLASS, mat = "Glass", transp = 0.2, cf = S.face(p, face), life = 2.4 })
			mirrors[#mirrors + 1] = m
			S.anim(0.3, function(a)
				if m.Parent then
					m.Size = Vector3.new(2.4, 3.2 * S.ease.back(a) + 0.2, 0.2)
				end
			end)
			-- tratteggio d'avviso
			S.fx("line", { from = pts[i - 1], to = p, c = c, w = 0.15 })
		end
		for i = 2, #pts do
			S.warn(S.ground(pts[i]), 2.5, 0.6, c)
		end

		S.seq({
			-- 2) il raggio rimbalza di specchio in specchio
			{ 0.65, function()
				if not u.alive then
					return
				end
				local seen = {}
				local opts = { bag = w, fx = item.fx, knock = 20 }
				S.say(pts[2] + UP * 2, "ZIIING!", c, 0.7)
				for i = 2, #pts do
					local a, b = pts[i - 1], pts[i]
					S.seq({
						{ (i - 2) * 0.06, function()
							S.fx("line", { big = true, from = a, to = b, c = c, w = 0.7 })
							S.fx("beamhit", { pos = b, c = c })
							local hits = S.sweep(u, a, b, 1.3, 12 * k, opts, seen)
							for j = 1, #hits do
								S.fx("hit", { pos = G.pos(hits[j]), c = c })
							end
						end },
					})
				end
			end },
			-- 3) gli specchi vanno in pezzi
			{ 1.3, function()
				for i = 1, #mirrors do
					local m = mirrors[i]
					if m.Parent then
						S.show("props", m.Position, { c = GLASS, n = 4, mode = "wedge" })
						S.spin(m, 1, 0.25)
						S.fade(m, 0.3)
					end
				end
				S.say(pts[#pts] + UP * 2, "TLINK!", GLASS, 0.6)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 2 ~= 1 then
				return false
			end
			return zigzag(ps, item, w)
		end,
	}
end
