-- BUCO NERO (stella A): lanci una sferetta nera; dove cade si apre un buco nero con due anelli viola
-- che girano (cinematica, tutto si fa buio). Per 3 secondi risucchia a spirale nemici e sassi,
-- rimpicciolendoli; poi li risputa fuori in un'esplosione di stelle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 60, 255)
	local DARK = Color3.fromRGB(15, 5, 25)
	local STAR = Color3.fromRGB(255, 235, 120)
	local PULL = 3

	local function open(ps, item, w, center, R)
		local u = ps.unit
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PURPLE)
		local core = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), cf = CFrame.new(center), color = DARK, life = PULL + 1.5 })
		local ring1 = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = c, neon = true, transp = 0.2, life = PULL + 1 })
		local ring2 = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = item.colors[2] or c, neon = true, transp = 0.4, life = PULL + 1 })
		-- sassi strappati dal terreno che finiscono nel vortice
		local rocks = {}
		for i = 1, 5 do
			local a = i * math.pi * 2 / 5
			local r0 = R * (0.7 + 0.06 * i)
			local rock = S.part({ size = Vector3.new(1.2, 1, 1.1), color = Color3.fromRGB(120, 115, 110), mat = "Slate", life = PULL + 2 })
			rocks[i] = { part = rock, a = a, r0 = r0 }
			S.fx("uproot", { pos = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * r0), r = 1.5 })
		end
		S.fx("vortex", { pos = center, r = R, time = PULL, c = c })
		S.fx("cloud", { pos = center, r = R * 1.2, time = PULL, c = DARK })
		S.say(center + UP * 3, "VUUUUM...", c, 1.2)
		if u then
			local dir = G.flatDir(G.pos(u), center)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			S.cine(u, {
				title = "BUCO NERO!",
				c = c,
				shots = {
					{ from = G.pos(u) - dir * 5 + UP * 5, at = center, t = 1.0, fov = 60 },
					{ from = center + side * R * 0.8 + UP * 4, to = center - side * R * 0.8 + UP * 6, at = center, t = 1.1, fov = 50 },
				},
			})
		end
		local shrunk = {}
		local tickAt = 0.8
		S.loop(function(dt, t)
			if t >= PULL or not (u and u.alive) then
				return false
			end
			local a = t / PULL
			-- il nucleo cresce, gli anelli girano storti
			local s = 1.4 + (R * 0.28) * S.ease.out(math.min(1, a * 3))
			core.Size = Vector3.new(s, s, s)
			local d = s * 2.4
			ring1.Size = Vector3.new(0.15, d, d)
			ring2.Size = Vector3.new(0.15, d * 1.35, d * 1.35)
			ring1.CFrame = CFrame.new(center) * CFrame.Angles(0, t * 3, 0) * CFrame.Angles(0.35, 0, math.pi / 2)
			ring2.CFrame = CFrame.new(center) * CFrame.Angles(0, -t * 2, 0) * CFrame.Angles(-0.5, 0, math.pi / 2)
			-- sassi a spirale che rimpiccioliscono
			for i = 1, #rocks do
				local r = rocks[i]
				if r.part.Parent then
					local rr = r.r0 * (1 - S.ease.inOut(a)) + s * 0.4
					local ang = r.a + t * (1.5 + a * 6)
					local sz = math.max(0.2, 1.2 * (1 - a * 0.8))
					r.part.Size = Vector3.new(sz, sz * 0.8, sz)
					r.part.CFrame = CFrame.new(center + Vector3.new(math.cos(ang) * rr, (1 - a) * 1.5 - 0.5 + a * 1.5, math.sin(ang) * rr)) * CFrame.Angles(t * 4, t * 3, 0)
				end
			end
			-- nemici risucchiati a spirale
			local list = G.targets(u.team, center, R)
			for i = 1, #list do
				local o = list[i].u
				local to = center - G.pos(o)
				local flat = Vector3.new(to.X, 0, to.Z)
				if flat.Magnitude > 0.5 then
					local f = 1 - math.clamp(flat.Magnitude / R, 0, 1)
					local radial = flat.Unit
					local tang = Vector3.new(-radial.Z, 0, radial.X)
					G.pull(o, (radial * 0.4 + tang * 0.25) * (0.3 + f))
				end
				if not shrunk[o] then
					shrunk[o] = true
					S.status(o, "shrink", PULL + 0.5, 0.6, u)
					S.say(G.pos(o) + UP * 2, "AAAH!", Color3.new(1, 1, 1), 0.8)
				end
			end
			if t >= tickAt then
				tickAt = tickAt + 0.8
				S.hit(u, center, R * 0.7, 2 * k, { knock = 0, fx = { dark = true }, bag = w })
			end
			return true
		end, PULL + 0.5)
		-- esplosione di stelle: risputa tutto
		S.seq({
			{ PULL, function()
				if not (u and u.alive) then
					return
				end
				S.flash(center, STAR, R * 1.3)
				S.fx("nova", { pos = center, r = R * 1.3, c = c, big = true })
				S.shake(center, 2)
				S.say(center + UP * 4, "SPLOOOSH!", STAR, 1)
				local list = G.targets(u.team, center, R)
				S.hit(u, center, R, 14 * k, { knock = 80, fx = item.fx, bag = w })
				for i = 1, #list do
					local o = list[i].u
					G.knock(o, G.flatDir(center, G.pos(o)) * 60 + UP * 35)
				end
				for i = 1, 8 do
					local a = i * math.pi / 4
					local star = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = STAR, neon = true, life = 1.4 })
					S.fly(star, center, S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 1.2) + UP * 0.5, 0.7, 6, function()
						S.fx("pop", { pos = star.Position, r = 2, c = STAR })
						S.fade(star, 0.3)
					end)
				end
				for i = 1, #rocks do
					local r = rocks[i].part
					if r.Parent then
						r.Size = Vector3.new(1.2, 1, 1.1)
						local a = rocks[i].a + 0.3
						S.fly(r, center, S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 1.4) + UP * 0.5, 0.8, 8, function()
							S.fade(r, 0.5)
						end, 2)
					end
				end
				S.fade(ring1, 0.3)
				S.fade(ring2, 0.3)
				S.anim(0.4, function(a)
					if core.Parent then
						local s = math.max(0.1, core.Size.X * (1 - a))
						core.Size = Vector3.new(s, s, s)
					end
				end, function()
					S.remove(core)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return false
			end
			local radius = (item.p and item.p.radius) or 14
			local R = math.clamp(radius * math.sqrt(math.max(0.5, item.size or 1)), 9, 24)
			local from = u.root.Position + UP * 2
			local to = S.ground(S.aim(u, ps.aim, 40))
			local center = to + UP * 2.5
			local c = G.fxColor(item.fx, PURPLE)
			-- l'avviso copre volo + risucchio
			S.warn(to, R, 0.8 + PULL, c)
			S.say(u.model, "TIENI!", c, 0.7)
			local orb = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = DARK, mat = "Glass", life = 2 })
			S.fly(orb, from, center, 0.8, 8, function()
				S.remove(orb)
				if u.alive then
					open(ps, item, w, center, R)
				end
			end)
			return true
		end,
	}
end
