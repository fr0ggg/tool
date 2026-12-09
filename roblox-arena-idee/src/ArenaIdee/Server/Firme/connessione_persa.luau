-- CONNESSIONE PERSA (stella G, potere): il congelamento normale resta. In piu' da te parte un cavo di rete
-- che serpeggia per terra fino al nemico e gli si attacca nel cerchio con la spina ("CLIC"). Il cavo
-- lampeggia sempre piu' in fretta, poi "SCOLLEGATO!": la spina salta via, il nemico prende la scossa e resta
-- chiuso in un cubo grigio di pixel con la X rossa. Quando il cubo si sbriciola, un'ultima scossa: "OFFLINE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 155, 165)
	local RED = Color3.fromRGB(235, 50, 50)
	local CABLE = Color3.fromRGB(60, 120, 230)
	local N = 9

	local function unplug(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local cc = item.colors[1] or CABLE
		local foe = S.enemy(u, 45)
		local me = S.ground(G.pos(u))
		local P = foe and foe.alive and S.ground(G.pos(foe)) or S.front(u, 14, ps.aim)
		local d = G.flatDir(me, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local segs = {}
		local pts = {}
		for i = 0, N do
			local f = i / N
			pts[i] = S.ground(me:Lerp(P, f)) + side * math.sin(f * math.pi * 3) * 1.2 * (1 - f) + UP * 0.2
		end
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = cc, transp = 1, life = 2.8 })
		end
		local plug = S.part({ size = Vector3.new(0.9, 0.7, 1.3), color = GREY, mat = "Metal", life = 2.8 })
		local shown, blink = 0, 0
		S.loop(function(dt, t)
			if not plug.Parent then
				return false
			end
			for i = 1, N do
				local s = segs[i]
				if s.Parent then
					local a, b = pts[i - 1], pts[i]
					s.Size = Vector3.new(0.3, 0.3, (b - a).Magnitude + 0.1)
					s.CFrame = CFrame.lookAt((a + b) / 2, b)
					s.Transparency = (i / N <= shown) and 0 or 1
					if blink > 0 and math.sin(t * blink) > 0 then
						s.Color = c
					else
						s.Color = cc
					end
				end
			end
			return t < 2.7
		end, 2.8)
		-- 1) il cavo striscia fino al nemico
		S.anim(0.5, function(a)
			shown = a
			if plug.Parent then
				local i = math.max(1, math.ceil(a * N))
				plug.CFrame = CFrame.lookAt(pts[i], pts[i] + d)
			end
		end, function()
			if plug.Parent then
				plug.CFrame = CFrame.lookAt(P + UP * 0.3, P + UP * 0.3 + d)
				S.say(plug, "CLIC", GREY, 0.4)
			end
		end)
		S.warn(P, 3.5, 1.2, c)
		S.anim(1.2, function(a)
			blink = 6 + a * 40
		end)
		S.seq({
			-- 2) SCOLLEGATO: la spina salta, scossa e cubo di pixel
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.fly(plug, plug.Position, S.ground(P - d * 4) + UP * 0.4, 0.45, 5, nil, 3)
				for i = 1, N do
					S.fade(segs[i], 0.4)
				end
				S.show("label", P + UP * 5, { tx = "SCOLLEGATO!", c = c, size = 1.1 })
				S.fx("bolt", { c = c, from = P + UP * 8, to = P })
				local _, list = S.hit(u, P, 3.5, 8 * k, { stun = 0.9, knock = 0, fx = item.fx, bag = bag })
				local victim = list and list[1] and list[1].u
				if not victim then
					return
				end
				local cube = S.part({ size = Vector3.new(4, 6, 4), color = GREY, transp = 0.45, mat = "Glass", life = 1.3 })
				local x1 = S.part({ size = Vector3.new(0.35, 3, 0.1), color = RED, neon = true, life = 1.3 })
				local x2 = S.part({ size = Vector3.new(0.35, 3, 0.1), color = RED, neon = true, life = 1.3 })
				S.show("glitch", victim, { c = GREY, dur = 0.9 })
				S.anim(0.9, function(a)
					if victim.alive and cube.Parent then
						local cf = CFrame.lookAt(G.pos(victim), G.pos(victim) - d)
						cube.CFrame = cf
						x1.CFrame = cf * CFrame.new(0, 3.8, 0) * CFrame.Angles(0, 0, 0.7)
						x2.CFrame = cf * CFrame.new(0, 3.8, 0) * CFrame.Angles(0, 0, -0.7)
					end
				end, function()
					-- 3) il cubo si sbriciola in pixel: ultima scossa a chi c'e' dentro
					local q = cube.Parent and cube.Position or P
					S.remove(cube)
					S.remove(x1)
					S.remove(x2)
					if u.alive then
						S.show("props", q, { c = GREY, mode = "cube", n = 10 })
						S.show("label", q + UP * 4, { tx = "OFFLINE", c = GREY, size = 0.8 })
						S.hit(u, q, 3, 4 * k, { knock = 20, fx = item.fx, bag = bag })
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			unplug(ps, item)
		end,
	}
end
