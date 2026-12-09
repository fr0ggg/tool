-- GRAVITA' (stella C, arma di forza): un uso si e uno no il pozzo normale resta. All'altro, la
-- "GRAVITA' AL CONTRARIO": dove miri si accende per terra un disco viola con frecce che puntano in
-- su, e la sfera si capovolge sopra di lui ("SU E' GIU'!"). Dopo l'avviso tutto quello che sta sul
-- disco cade verso il cielo: i nemici volano in alto girando insieme ai sassi. Poi la gravita'
-- torna: sotto di loro si segna il punto d'arrivo e ricadono di colpo con un grosso "TONF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 70, 230)
	local DARK = Color3.fromRGB(40, 20, 60)
	local STONE = Color3.fromRGB(130, 120, 140)

	local function invert(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PURPLE)
		local R = math.clamp(((item.p and item.p.radius) or 20) * 0.5, 7, 16) * math.clamp(item.size or 1, 0.8, 1.6)
		local o0 = S.enemy(u, 45)
		local p = o0 and S.ground(G.pos(o0)) or S.ground(S.aim(u, ps.aim, 45))

		-- disco con 4 frecce (cunei che puntano in su) e la sfera che si capovolge
		local disc = S.part({ size = Vector3.new(0.2, R * 2, R * 2), shape = "Cylinder", cf = CFrame.new(p + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = DARK, neon = true, transp = 0.55, life = 3.6 })
		local arrows = {}
		for i = 1, 4 do
			local ang = i * math.pi / 2
			arrows[i] = S.part({ size = Vector3.new(0.4, 2, 1.4), shape = "Wedge", color = c, neon = true, life = 3.6 })
			arrows[i]:SetAttribute("Ang", ang)
		end
		local orb = S.part({ size = Vector3.new(2.4, 2.4, 2.4), shape = "Ball", color = DARK, mat = "Glass", transp = 0.2, life = 3.6 })
		local ring = S.part({ size = Vector3.new(0.2, 3.6, 3.6), shape = "Cylinder", color = c, neon = true, life = 3.6 })
		S.warn(p, R, 0.9, c)
		S.say(p + UP * 7, "SU E' GIU'!", c, 1.2)
		S.anim(3.4, function(a, dt)
			local h = 7 + math.sin(a * 12) * 0.4
			if orb.Parent then
				orb.CFrame = CFrame.new(p + UP * h)
				ring.CFrame = CFrame.new(p + UP * h) * CFrame.Angles(math.min(1, a * 4) * math.pi, a * 10, math.pi / 2)
			end
			for i = 1, 4 do
				local ar = arrows[i]
				if ar.Parent then
					local ang = ar:GetAttribute("Ang") + a * 3
					local lift = (a * 6 % 1) * 2.5
					ar.CFrame = CFrame.new(p + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * 0.6 + UP * (1.2 + lift)) * CFrame.Angles(0, -ang, 0)
				end
			end
			if disc.Parent then
				disc.Transparency = 0.55 + 0.2 * math.sin(a * 30)
			end
		end, function()
			S.remove(disc)
			S.remove(orb)
			S.remove(ring)
			for i = 1, 4 do
				S.remove(arrows[i])
			end
		end)

		local caught = {}
		S.seq({
			-- 1) si cade verso il cielo (insieme a 5 sassi)
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("ring", p, { c = c, r = R })
				S.fx("force", { pos = p, mode = "gravity", r = R, time = 1.4, c = c })
				for i = 1, 5 do
					local ang = i * 1.256
					local q = p + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * 0.5 * (0.5 + (i % 2) * 0.5)
					local rock = S.part({ size = Vector3.new(1, 0.9, 1.1), color = STONE, mat = "Slate", pos = q, life = 2.6 })
					S.anim(2.2, function(a)
						if rock.Parent then
							local y = a < 0.6 and 16 * S.ease.out(a / 0.6) or 16 * (1 - ((a - 0.6) / 0.4) ^ 2)
							rock.CFrame = CFrame.new(q + UP * (y + 0.5)) * CFrame.Angles(a * 7, a * 5 + i, 0)
						end
					end, function()
						S.remove(rock)
					end)
				end
				local list = G.targets(u.team, p, R)
				for i = 1, #list do
					local o = list[i].u
					caught[#caught + 1] = o
					S.status(o, "lift", 1.4, 1, u)
					G.knock(o, UP * 75)
					S.show("glyphs", G.pos(o) + UP * 2, { tx = "?!", c = c, n = 3, mode = "up" })
				end
			end },
			-- 2) l'avviso del punto d'arrivo
			{ 1.6, function()
				for i = 1, #caught do
					local o = caught[i]
					if o.alive then
						S.warn(S.ground(G.pos(o)), 5, 0.7, Color3.fromRGB(255, 70, 50))
					end
				end
			end },
			-- 3) la gravita' torna: TONF
			{ 2.3, function()
				if not u.alive then
					return
				end
				local bag = w or { item = item }
				for i = 1, #caught do
					local o = caught[i]
					if o.alive then
						local q = S.ground(G.pos(o))
						G.knock(o, UP * -90)
						S.hitOne(u, o, 12 * k, { knock = 0, stun = 0.5, bag = bag })
						S.fx("crater", { pos = q, r = 4 })
						S.fx("quake", { pos = q, r = 8 })
						S.show("label", q + UP * 4, { tx = "TONF!", c = c })
					end
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if w and (w.n or 1) % 2 == 0 then
				return false
			end
			return invert(ps, item, w)
		end,
	}
end
