-- VELOCIRAPTOR (stella B): i tre raptor cacciano in branco. Si chiamano a turno con versi acuti
-- ("KIIH!" "KRRAH!" "KIK-KIK!"), poi corrono ad accerchiare la preda da tre lati (a sinistra, a destra
-- e alle spalle). Sotto la preda compare il cerchio d'avviso: saltano tutti e tre insieme artigli in
-- avanti e la sbranano da tre direzioni. Poi ripartono di corsa verso un altro nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRIES = { "KIIH!", "KRRAH!", "KIK-KIK!" }
	local CLAW = Color3.fromRGB(255, 80, 60)

	local function rot(v, ang)
		return Vector3.new(v.X * math.cos(ang) - v.Z * math.sin(ang), 0, v.X * math.sin(ang) + v.Z * math.cos(ang))
	end

	local function hunt(rec, leader, t)
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or Color3.fromRGB(200, 150, 70)
		local pack = {}
		for _, r in ipairs(rec.units) do
			if r.alive and r.model and r.model.Parent and not r.busy then
				pack[#pack + 1] = r
			end
		end
		if #pack == 0 then
			return false
		end
		for i = 1, #pack do
			local r = pack[i]
			r.busy = true
			r.dash = nil
			S.hold(r, 3.6)
		end
		local function free(r)
			r.busy = nil
			S.release(r)
			if r.model and r.model.Parent then
				S.pose(r.model, "Head", CFrame.new(), 0.2)
				S.pose(r.model, "Jaw", CFrame.new(), 0.2)
			end
		end
		-- 1) si chiamano a turno
		for i = 1, #pack do
			G.after((i - 1) * 0.25, function()
				local r = pack[i]
				if r.alive and r.model then
					S.pose(r.model, "Head", CFrame.Angles(math.rad(-35), 0, 0), 0.12)
					S.pose(r.model, "Jaw", CFrame.Angles(math.rad(30), 0, 0), 0.12)
					S.say(r.model, CRIES[(i - 1) % 3 + 1], Color3.fromRGB(255, 230, 160), 0.7)
				end
			end, "versi")
		end
		-- 2) accerchiano la preda da tre lati (seguendola)
		local base = G.flatDir(G.pos(t), leader.pos)
		local angles = { math.rad(90), math.rad(-90), math.pi }
		local starts = {}
		for i = 1, #pack do
			starts[i] = pack[i].pos
		end
		S.seq({
			{ 0.6, function()
				for i = 1, #pack do
					local r = pack[i]
					if r.model then
						S.pose(r.model, "Head", CFrame.Angles(math.rad(15), 0, 0), 0.15)
						S.pose(r.model, "Jaw", CFrame.new(), 0.15)
					end
				end
				S.anim(0.7, function(a)
					local C = t.alive and S.ground(G.pos(t)) or S.ground(leader.pos)
					for i = 1, #pack do
						local r = pack[i]
						if r.alive then
							local spot = C + rot(base, angles[(i - 1) % 3 + 1]) * 7
							local side = rot(base, angles[(i - 1) % 3 + 1] * 0.5) * math.sin(a * math.pi) * 3
							local p = starts[i]:Lerp(spot, S.ease.inOut(a)) + side
							local prev = r.pos
							r.pos = S.ground(p)
							local mv = G.flatDir(prev, r.pos)
							if (r.pos - prev).Magnitude > 0.01 then
								r.facing = mv
							end
						end
					end
				end)
			end },
			-- 3) cerchio d'avviso sotto la preda, poi il balzo tutti insieme
			{ 1.3, function()
				if not S.alive(rec) then
					for i = 1, #pack do
						free(pack[i])
					end
					return
				end
				local C = t.alive and S.ground(G.pos(t)) or S.ground(leader.pos)
				S.warn(C, 3.2, 0.8, CLAW)
				S.say(C + UP * 4, "!", CLAW, 0.6)
				for i = 1, #pack do
					local r = pack[i]
					if r.alive then
						r.facing = G.flatDir(r.pos, C)
						S.pose(r.model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.2)
					end
				end
				S.seq({
					{ 0.3, function()
						local from = {}
						for i = 1, #pack do
							from[i] = pack[i].pos
						end
						S.anim(0.5, function(a)
							for i = 1, #pack do
								local r = pack[i]
								if r.alive then
									r.pos = S.ground(from[i]:Lerp(C - G.flatDir(from[i], C) * 1.2, a))
									r.hover = 5 * 4 * a * (1 - a)
								end
							end
						end, function()
							if not S.alive(rec) then
								return
							end
							local hits = 0
							for i = 1, #pack do
								local r = pack[i]
								if r.alive then
									r.hover = 0
									S.fx("swing", { model = r.model, arc = 120, reach = 4, c = CLAW, n = 3 })
									hits = hits + S.hit(r, C, 3.2, 5 * k, { knock = 12, fx = item.fx, bag = rec })
								end
							end
							S.show("label", C + UP * 5, { tx = hits > 0 and "SBRAN!" or "MANCATA!", c = CLAW })
							-- tre graffi rossi per terra, uno per raptor
							for i = 1, #pack do
								local d = rot(base, angles[(i - 1) % 3 + 1])
								local mark = S.part({ size = Vector3.new(0.35, 0.08, 3.4), cf = CFrame.lookAt(C + UP * 0.06 + d * 1.2, C + UP * 0.06 - d) * CFrame.Angles(0, 0.35 * (i - 2), 0), color = CLAW, neon = true, life = 1.6 })
								S.fade(mark, 1.4)
							end
							S.fx("bite", { model = leader.model, pos = C })
						end)
					end },
				})
			end },
			-- 4) ripartono di corsa verso un altro nemico (o si sparpagliano)
			{ 2.4, function()
				local other = nil
				for _, e in ipairs(G.targets(leader.team, leader.pos, 40)) do
					if e.u ~= t then
						other = e.u
						break
					end
				end
				for i = 1, #pack do
					local r = pack[i]
					if r.alive then
						local from = r.pos
						local goal
						if other then
							goal = S.ground(G.pos(other) + rot(base, angles[(i - 1) % 3 + 1]) * 6)
						else
							goal = S.ground(from + rot(G.flatDir(from, G.pos(t)), math.pi + (i - 2) * 0.8) * 9)
						end
						r.facing = G.flatDir(from, goal)
						S.fx("dash", { model = r.model, c = c })
						S.anim(0.6, function(a)
							if r.alive then
								r.pos = S.ground(from:Lerp(goal, a))
							end
						end, function()
							free(r)
						end)
					else
						free(r)
					end
				end
				if other and leader.model then
					S.say(leader.model, "KIIIH! KIIIH!", Color3.fromRGB(255, 230, 160), 0.7)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 4,
				range = 30,
				pause = 3,
				next = G.now() + 1.2,
				fn = function(me, t)
					if me.busy or not (t and t.alive) then
						return false
					end
					local now = G.now()
					if rec.packUntil and now < rec.packUntil then
						return false
					end
					rec.packUntil = now + 6.5
					return hunt(rec, me, t)
				end,
			}
		end,
	}
end
