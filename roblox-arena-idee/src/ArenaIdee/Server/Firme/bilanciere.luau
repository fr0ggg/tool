-- BILANCIERE (stella H, melee): l'elica di ferro normale resta. Al primo colpo e poi ogni tre, sbatti il
-- bilanciere per terra e i due DISCHI si sfilano dalle estremita': "DISCHI LIBERI!". Rotolano in piedi
-- come ruote lungo due curve (una a destra e una a sinistra, segnate per terra) e si chiudono a tenaglia
-- sul nemico: "CLANG!", chi sta in mezzo resta stordito, e i dischi cadono di piatto girando come monete.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(45, 45, 50)
	local RIM = Color3.fromRGB(200, 200, 210)
	local TRACK = Color3.fromRGB(255, 170, 40)

	local function plates(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, TRACK)
		local PR = 1.8 * math.clamp(item.size or 1, 0.8, 1.5)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local CURVE = 7
		local function at(s, a)
			return A:Lerp(P, a) + side * (s * CURVE * math.sin(math.pi * a))
		end
		S.say(u.model, "DISCHI LIBERI!", c, 0.9)
		S.fx("thud", { pos = A + d * 2, r = 2 })
		S.warn(P, 4, 1.2, c)
		-- le due curve segnate per terra (l'avviso)
		for s = -1, 1, 2 do
			for i = 1, 5 do
				local a = i / 6
				local p = at(s, a)
				local q = at(s, a + 0.05)
				S.part({ size = Vector3.new(0.6, 0.1, 1.8), color = c, neon = true, transp = 0.4, life = 1.2,
					cf = CFrame.lookAt(p + UP * 0.1, q + UP * 0.1) })
			end
		end
		local wheels = {}
		for s = -1, 1, 2 do
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, PR * 2, PR * 2), color = item.colors[2] or IRON, mat = "Metal", life = 3.4 })
			local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.7, PR * 0.6, PR * 0.6), color = RIM, mat = "Metal", life = 3.4 })
			local mark = S.part({ size = Vector3.new(0.7, PR * 1.2, 0.3), color = RIM, life = 3.4 })
			wheels[#wheels + 1] = { s = s, disc = disc, hub = hub, mark = mark, roll = 0 }
		end
		local function put(wh, p, t, flat)
			if wh.disc.Parent then
				local cf = S.face(p, t) * CFrame.Angles(wh.roll, 0, 0)
				if flat then
					cf = CFrame.new(p) * CFrame.Angles(0, wh.roll, 0) * CFrame.Angles(0, 0, math.rad(90))
				end
				wh.disc.CFrame = cf
				wh.hub.CFrame = cf
				wh.mark.CFrame = cf * CFrame.new(0, PR * 0.4, 0)
			end
		end
		for i = 1, #wheels do
			put(wheels[i], A + d * 1.5 + side * wheels[i].s * 2 + UP * PR, d)
		end
		local seen = {}
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				for i = 1, #wheels do
					local wh = wheels[i]
					local prev = at(wh.s, 0) + UP * PR
					S.anim(0.75, function(a)
						local p = at(wh.s, a) + UP * PR
						local t = G.flatDir(prev, p)
						wh.roll = wh.roll - (p - prev).Magnitude / PR
						put(wh, p, t)
						if u.alive then
							S.sweep(u, prev, p, PR, 3 * k, { knock = 10, fx = item.fx, bag = w }, seen)
						end
						prev = p
					end)
				end
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLANG!", c = c, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = c, n = 12, r = 2 })
				S.shake(P, 0.8)
				S.hit(u, P, 4, 8 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = w })
				-- cadono di piatto girando come monete
				for i = 1, #wheels do
					local wh = wheels[i]
					local p0 = P + side * wh.s * PR
					S.anim(0.6, function(a)
						wh.roll = wh.roll + 0.4 * (1 - a)
						put(wh, p0 + side * wh.s * 2 * a + UP * (PR * (1 - a) + 0.3), d, a > 0.15)
					end, function()
						S.fade(wh.disc, 0.4)
						S.fade(wh.hub, 0.4)
						S.fade(wh.mark, 0.4)
					end)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			plates(ps, item, w)
		end,
	}
end
