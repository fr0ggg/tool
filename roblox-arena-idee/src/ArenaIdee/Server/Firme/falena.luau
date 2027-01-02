-- FALENA (stella H, aura): la nuvola di polvere che acceca resta. In piu' sopra il nemico si accende una
-- lampadina tremolante (sotto c'e' il cerchio): da te parte uno stormo di falene che vola a spirale verso
-- la luce gridando "LUCEEE!". Ci sbattono contro tutte insieme, "TIN TIN TIN... POF!": la lampadina
-- scoppia, cade una pioggia di polvere scura che fa male e lascia il nemico al buio, tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(200, 185, 160)
	local LIGHT = Color3.fromRGB(255, 240, 170)
	local DARK = Color3.fromRGB(40, 30, 50)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or DUST
		local dk = G.fxColor(item.fx, DARK)
		local P, L, bulb
		local moths = {}
		S.seq({
			-- la lampadina sopra il nemico
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				P = S.ground(e and G.pos(e) or S.front(u, 12, ps.aim))
				L = P + UP * 7
				bulb = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), color = LIGHT, neon = true, life = 2.2, pos = L })
				S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.8, 0.8), color = Color3.fromRGB(120, 120, 130), mat = "Metal", life = 1.4,
					cf = CFrame.new(L + UP * 0.95) * CFrame.Angles(0, 0, math.rad(90)) })
				S.warn(P, 4, 1.1, LIGHT)
				S.show("spot", P, { c = LIGHT, r = 3, dur = 1.1 })
				S.loop(function(dt, t)
					if not bulb.Parent or t > 1.2 then
						return false
					end
					bulb.Transparency = (math.random() < 0.15) and 0.6 or 0
					return true
				end, 1.3)
				-- le falene: due ali che sbattono, a spirale verso la luce
				local from = G.pos(u) + UP * 2
				for i = 1, 6 do
					local m = S.part({ size = Vector3.new(1.1, 0.1, 0.6), color = (i % 2 == 0) and c1 or (item.colors[2] or c1), mat = "Fabric", life = 1.6 })
					moths[i] = m
					local ph = i * math.pi / 3
					S.anim(1, function(a)
						if not m.Parent then
							return
						end
						local r = 3 * (1 - a)
						local ang = ph + a * math.pi * 4
						local p = from:Lerp(L, S.ease.inOut(a)) + Vector3.new(math.cos(ang) * r, math.sin(a * 20 + i) * 0.4, math.sin(ang) * r)
						m.CFrame = CFrame.new(p) * CFrame.Angles(0, ang, math.sin(a * 60 + i) * 0.8)
					end)
				end
				S.say(from + UP * 2, "LUCEEE!", c1, 0.9)
			end },
			{ 1.0, function()
				if bulb and bulb.Parent then
					S.show("label", L + UP * 2, { tx = "TIN TIN TIN...", c = LIGHT, size = 0.8 })
				end
			end },
			-- POF! la lampadina scoppia: polvere scura
			{ 1.35, function()
				if not (bulb and bulb.Parent and u.alive) then
					return
				end
				S.remove(bulb)
				for i = 1, #moths do
					S.remove(moths[i])
				end
				S.show("label", L, { tx = "POF!", c = dk, size = 1.3 })
				S.show("props", L, { mode = "wedge", c = LIGHT, n = 8, size = 0.3 })
				S.fx("cloud", { c = c1, pos = P + UP * 2, r = 4.5, time = 1.6 })
				local _, list = S.hit(u, P, 4, 7 * k, { knock = 6, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					local v = list[i].u
					S.status(v, "confuse", 1.4, 1, u)
					S.show("flash", v, { c = dk, r = 3 })
					S.show("glyphs", v, { tx = "?", c = c1, n = 3 })
				end
			end },
			-- al buio, le ultime falene sbattono addosso
			{ 2.1, function()
				if P and u.alive then
					S.show("label", P + UP * 4, { tx = "FRRR!", c = c1, size = 0.7 })
					S.hit(u, P, 4, 3 * k, { knock = 10, fx = item.fx, bag = bag })
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
