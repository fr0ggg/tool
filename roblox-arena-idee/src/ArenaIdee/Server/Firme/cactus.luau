-- CACTUS (stella C): il cactus spunta da terra fra te e il nemico e agita le braccia. Si gonfia come un
-- porcospino (gli escono le spine, cerchio verde attorno: "PUNGO, EH!") e spara una raffica di spine in
-- tutte le direzioni; poco dopo una seconda raffica, sfalsata. Chi lo tocca salta in aria gridando
-- "AHIA!" (attorno al cactus resta il cerchio di spine a terra). Alla fine rientra sottoterra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 160, 70)
	local SPINE = Color3.fromRGB(250, 240, 180)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local e = S.enemy(u, 40)
		local pos = S.ground(spot)
		if e then
			local d = (G.pos(e) - G.pos(u))
			local dist = Vector3.new(d.X, 0, d.Z).Magnitude
			pos = S.ground(G.pos(u) + G.flatDir(G.pos(u), G.pos(e)) * math.clamp(dist - 5, 4, 14))
		end
		local h = 3.2 * sz
		local cactus = S.model(item, { height = h })
		S.remove(cactus, 8)
		local arms = {}
		for i = 1, 2 do
			arms[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.4 * sz, 0.6 * sz, 0.6 * sz), color = GREEN, mat = "Grass", life = 8 })
		end
		local spikes = {}
		for i = 1, 8 do
			spikes[i] = S.part({ size = Vector3.new(0.12, 0.12, 0.1), color = SPINE, life = 8 })
		end
		local spikeLen = 0.1
		local live = true
		S.fx("uproot", { pos = pos, r = 2.5 })
		S.say(pos + UP * (h + 1), "EHI TU!", c, 0.8)
		-- sale da terra, poi braccia che salutano e spine che si allungano
		S.loop(function(dt, t)
			if not (live and cactus.Parent) then
				return false
			end
			local rise = math.min(1, t / 0.5)
			local cf = CFrame.new(pos + UP * (h * (rise - 1)))
			S.place(cactus, cf)
			for i = 1, 2 do
				local s = i == 1 and 1 or -1
				arms[i].CFrame = cf * CFrame.new(s * 0.9 * sz, h * 0.55, 0) * CFrame.Angles(0, 0, s * (0.9 + math.sin(t * 8 + i) * 0.5))
			end
			for i = 1, 8 do
				local ang = i * math.pi / 4
				local out = Vector3.new(math.cos(ang), 0.25 * ((i % 2) * 2 - 1), math.sin(ang))
				spikes[i].Size = Vector3.new(0.12, 0.12, spikeLen)
				local p = cf.Position + UP * (h * 0.5) + out * (0.7 * sz + spikeLen / 2)
				spikes[i].CFrame = CFrame.lookAt(p, p + out)
			end
			return true
		end, 7.5)

		-- chi tocca il cactus salta in aria
		local touched = {}
		S.seq({
			{ 0.6, function()
				S.fx("spikes", { pos = pos, r = 3.2 * sz, c = SPINE })
				S.loop(function()
					if not (live and S.alive(rec) and u.alive) then
						return false
					end
					local list = G.targets(u.team, pos, 2.6 * sz)
					for i = 1, #list do
						local t = list[i].u
						if (touched[t] or 0) < G.now() then
							touched[t] = G.now() + 1.5
							S.hitOne(u, t, 5 * k, { knock = 0, fx = item.fx, bag = rec })
							G.knock(t, UP * 75 + G.flatDir(pos, G.pos(t)) * 30)
							S.show("label", t, { tx = "AHIA!", c = SPINE })
						end
					end
					return true
				end, 7)
			end },
		})

		-- due raffiche di spine
		local function volley(off)
			if not (S.alive(rec) and u.alive and cactus.Parent) then
				return
			end
			S.warn(pos, 12 * sz, 0.7, c)
			S.say(pos + UP * (h + 1), "PUNGO, EH!", c, 0.7)
			S.grow(cactus, 1, 1.25, 0.7)
			S.anim(0.7, function(a)
				spikeLen = 0.1 + 1.4 * a
			end, function()
				spikeLen = 0.1
				if not (S.alive(rec) and u.alive and cactus.Parent) then
					return
				end
				S.grow(cactus, 1.25, 1, 0.2)
				S.fx("pulse", { pos = pos + UP * h * 0.5, r = 3, c = SPINE })
				local darts, prev = {}, {}
				local seen = {}
				local center = pos + UP * (h * 0.5)
				for i = 1, 10 do
					local ang = off + i * math.pi / 5
					local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
					darts[i] = { d = d, part = S.part({ size = Vector3.new(0.15, 0.15, 1.2), color = SPINE, life = 0.6 }) }
					prev[i] = center
				end
				S.anim(0.4, function(a)
					for i = 1, 10 do
						local dt = darts[i]
						local p = center + dt.d * (1 + 12 * sz * a)
						if dt.part.Parent then
							dt.part.CFrame = CFrame.lookAt(p, p + dt.d)
						end
						S.sweep(u, prev[i], p, 1, 4 * k, { knock = 15, fx = item.fx, bag = rec }, seen)
						prev[i] = p
					end
				end, function()
					for i = 1, 10 do
						S.remove(darts[i].part)
					end
				end)
			end)
		end

		S.seq({
			{ 0.8, function()
				volley(0)
			end },
			{ 3, function()
				volley(math.pi / 10)
			end },
			{ 6.4, function()
				live = false
				if not cactus.Parent then
					return
				end
				local cf = S.cf(cactus)
				for i = 1, 2 do
					S.remove(arms[i])
				end
				for i = 1, 8 do
					S.remove(spikes[i])
				end
				S.say(pos + UP * (h + 1), "SPINE A RIPOSO!", c, 0.7)
				S.anim(0.5, function(a)
					if cactus.Parent then
						S.place(cactus, cf - UP * (h * a))
					end
				end, function()
					S.remove(cactus)
				end)
				S.fx("poof", { pos = pos, r = 2.5, c = Color3.fromRGB(200, 170, 110) })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7.2
			rec.expires = G.now() + 7.2
			spot = spot or S.front(u, 6)
			S.seq({
				{ 0.1, function()
					if S.alive(rec) and u.alive then
						run(rec, spot, dir or S.dir(u))
					end
				end },
			})
		end,
	}
end
