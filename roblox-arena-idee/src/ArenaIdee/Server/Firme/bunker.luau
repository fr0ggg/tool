-- BUNKER (stella F, scudo): la cupola che ti protegge resta. In piu' attorno a te spuntano da terra
-- quattro muri di cemento con una sirena rossa che gira sul tetto ("ALLARME!"). Davanti si accende la
-- striscia: il muro davanti esce di scatto come un CASSETTO gigante e scaraventa via chi c'e' sulla
-- strada ("SFRATTATO!"), poi rientra con un "CLONK". Alla fine il bunker sprofonda di nuovo nel prato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CONCRETE = Color3.fromRGB(150, 150, 145)
	local SIREN = Color3.fromRGB(255, 40, 30)

	local function fortify(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cw = item.colors[1] or CONCRETE
		local c2 = item.colors[2] or Color3.fromRGB(60, 90, 50)
		local cr = G.fxColor(item.fx, SIREN)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local C = S.ground(G.pos(u))
		local foe = S.enemy(u, 45)
		local dir = foe and G.flatDir(C, G.pos(foe)) or S.dir(u, ps.aim)
		if dir.Magnitude < 0.5 then
			dir = S.dir(u, ps.aim)
		end
		local W, H = 7 * sz, 3.6 * sz
		local L = 16 * sz
		-- muri: 1 = davanti (il cassetto), 2 = dietro, 3/4 = ai lati
		local offs = { { 0, -W / 2 }, { 0, W / 2 }, { -W / 2, 0 }, { W / 2, 0 } }
		local walls = {}
		for i = 1, 4 do
			local side = i >= 3
			walls[i] = S.part({ size = side and Vector3.new(1, H, W) or Vector3.new(W, H, 1), color = (i == 1) and c2 or cw, mat = "Concrete", life = 4.2 })
		end
		local pole = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = Color3.fromRGB(80, 80, 85), life = 4.2 })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cr, neon = true, life = 4.2 })
		local rise, drawer = 0, 0
		local frame = S.face(C, dir)
		S.loop(function(dt, t)
			if t > 4 or not walls[1].Parent then
				return false
			end
			local y = -H / 2 + H * rise
			for i = 1, 4 do
				local o = offs[i]
				local z = o[2]
				if i == 1 then
					z = z - drawer
				end
				walls[i].CFrame = frame * CFrame.new(o[1], y, z)
			end
			local top = frame * CFrame.new(0, y + H / 2, W / 2)
			pole.CFrame = top * CFrame.new(0, 0.7, 0)
			lamp.CFrame = top * CFrame.new(0, 1.6, 0) * CFrame.Angles(0, t * 9, 0)
			lamp.Transparency = (math.floor(t * 6) % 2 == 0) and 0 or 0.6
			return true
		end, 4.2)
		S.fx("thud", { pos = C, r = 4 })
		S.anim(0.35, function(a)
			rise = S.ease.back(a)
		end)
		S.say(lamp, "ALLARME!", cr, 0.9)
		-- avviso: la striscia davanti (0,7 s ferma)
		local start = C + dir * (W / 2)
		local strip = S.part({ size = Vector3.new(W, 0.1, L), cf = S.face(start + dir * L / 2 + UP * 0.06, dir), color = cr, neon = true, transp = 0.65, life = 1.15 })
		S.warn(start + dir * L * 0.7, 4, 0.75, cr)
		S.seq({
			{ 0.4, function()
				S.show("label", start + UP * 5, { tx = "CASSETTO!", c = c2, size = 0.9 })
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				-- il muro davanti esce di scatto
				local seen = {}
				local prev = start
				S.anim(0.22, function(a)
					drawer = L * S.ease.out(a)
					local now = start + dir * drawer
					S.sweep(u, prev + UP, now + UP, W / 2, 9 * k, { knock = 65, up = 10, fx = item.fx, bag = bag }, seen)
					prev = now
				end, function()
					S.shake(start + dir * L, 1.5)
					S.fx("poof", { pos = start + dir * L, r = 4, c = cw })
					for t, _ in pairs(seen) do
						S.say(t.model, "SFRATTATO!", c2, 0.9)
					end
				end)
			end },
			{ 1.9, function()
				S.anim(0.4, function(a)
					drawer = L * (1 - a)
				end, function()
					S.show("label", C + UP * 5, { tx = "CLONK", c = cw, size = 0.7 })
				end)
			end },
			{ 3.4, function()
				S.anim(0.5, function(a)
					rise = 1 - a
				end)
				S.fx("poof", { pos = C, r = 5, c = cw })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			fortify(ps, item)
		end,
	}
end
