-- AURORA BOREALE (stella E, potere): la cupola normale resta. Attorno a lei si alza una tenda di
-- nastri di luce verde e viola che ondeggiano come al vento. Chi attraversa la tenda si colora di
-- verde, rallenta e prende una scossetta ("ZZT!"). Dopo un attimo la tenda si accende tutta (cerchio
-- d'avviso) e si gonfia verso l'esterno in un'onda di luce: "LUCE DEL NORD!". Quando svanisce i nastri
-- ti volano addosso e ti lasciano piu' veloce per 2 s.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 255, 150)
	local VIOLET = Color3.fromRGB(180, 90, 255)

	local function veil(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = G.fxColor(item.fx, item.colors[1] or GREEN)
		local c2 = item.colors[2] or VIOLET
		local R = 11 * math.sqrt(math.max(0.5, item.size or 1))
		local life = math.min(7, (item.p and item.p.time) or 7)
		local center = S.ground(G.pos(u))
		local N = 8
		local ribbons = {}
		for i = 1, N do
			ribbons[i] = S.part({ size = Vector3.new(0.3, 1, 3.6), color = (i % 2 == 1) and c1 or c2, neon = true, transp = 0.35, life = life + 0.5 })
		end
		local spread = 0
		local hot = {}
		S.loop(function(dt, t)
			if t > life - 0.6 or not u.alive then
				return false
			end
			local h = math.min(1, t / 0.6) * 12
			for i = 1, N do
				local p = ribbons[i]
				if p.Parent then
					local ang = (i / N) * math.pi * 2 + t * 0.3
					local rr = R + spread + math.sin(t * 2 + i) * 0.6
					local at = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rr
					p.Size = Vector3.new(0.3, h + math.sin(t * 3 + i * 1.3) * 1.5, 3.6)
					p.CFrame = CFrame.new(at + UP * (p.Size.Y / 2)) * CFrame.Angles(0, -ang, math.sin(t * 2.4 + i) * 0.18)
				end
			end
			-- chi attraversa la tenda (dopo che e' salta su: 0,6 s)
			if t > 0.6 then
				local list = S.targets(u.team, center, R + 2)
				for i = 1, #list do
					local o = list[i].u
					local p = G.pos(o)
					local d = Vector3.new(p.X - center.X, 0, p.Z - center.Z).Magnitude
					if d > R - 2.5 and (hot[o] or 0) < t then
						hot[o] = t + 1.2
						S.hitOne(u, o, 3 * k, { knock = 10, fx = item.fx, bag = bag, slow = 1.5 })
						S.show("tint", o, { c = c1, dur = 1.5 })
						S.say(o.model, "ZZT!", c1, 0.6)
					end
				end
			end
			return true
		end, life + 0.2)
		S.say(u.model, "UUUH...", c1, 1)
		-- la tenda si accende e si gonfia in un'onda di luce
		G.after(1.3, function()
			if u.alive then
				S.warn(center, R + 4, 0.7, c2)
				for i = 1, N do
					if ribbons[i].Parent then
						ribbons[i].Transparency = 0
					end
				end
			end
		end, "avviso aurora")
		G.after(2, function()
			if not u.alive then
				return
			end
			S.show("label", center + UP * 14, { tx = "LUCE DEL NORD!", c = c1, size = 1 })
			S.show("ring", center, { c = c2, r = R + 4, n = 3 })
			S.anim(0.8, function(a)
				spread = math.sin(a * math.pi) * 4
			end)
			local n, list = S.hit(u, center, R + 4, 7 * k, { knock = 45, fx = item.fx, bag = bag, slow = 1.5 })
			for i = 1, #list do
				S.show("tint", list[i].u, { c = c2, dur = 1.5 })
			end
			for i = 1, N do
				if ribbons[i].Parent then
					ribbons[i].Transparency = 0.35
				end
			end
		end, "onda di luce")
		-- quando svanisce: i nastri ti volano addosso e corri di piu'
		G.after(life - 0.6, function()
			for i = 1, N do
				local p = ribbons[i]
				if p.Parent and u.alive then
					S.fly(p, p.Position, G.pos(u), 0.5, 3, function()
						S.remove(p)
					end)
				end
			end
		end, "nastri")
		G.after(life, function()
			if u.alive then
				G.buff(u, "speed", 1.4, 2)
				S.show("sparkle", u, { c = c1, n = 14 })
				S.say(u.model, "VIA COME IL VENTO!", c1, 1)
			end
		end, "velocita'")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			veil(ps, item)
		end,
	}
end
