-- KRAKEN (stella B): il kraken affonda nel terreno come in mare. Attorno al nemico il prato si crepa in
-- quattro punti (cerchio d'avviso) e spuntano quattro tentacoli enormi che si curvano verso il centro:
-- stringono chi c'e' dentro, lo sollevano e lo sbattono giu'. Poi in mezzo ai tentacoli emerge un occhio
-- gigante che si apre piano: quando la pupilla si stringe, chi gli sta vicino resta paralizzato.
-- Infine tutto sprofonda e il kraken riaffiora al suo posto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(60, 140, 200)
	local EYE = Color3.fromRGB(255, 200, 40)

	local function seg(p, a, b, d)
		local len = math.max(0.2, (b - a).Magnitude)
		p.Size = Vector3.new(len, d, d)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 6, 3, 16)
		local c1 = item.colors[1] or Color3.fromRGB(130, 30, 50)
		local c2 = item.colors[3] or Color3.fromRGB(240, 140, 160)
		local water = G.fxColor(item.fx, SEA)
		me.busy = true
		me.dash = nil
		S.hold(me, 4.6)
		local center = S.ground(G.pos(t))
		local R = math.clamp(3 + h * 0.25, 4, 7)
		local TH = math.clamp(h * 1.1, 7, 14)
		-- 1) il kraken affonda
		S.say(model, "GLU GLU GLU...", water, 0.9)
		S.fx("vortex", { pos = me.pos, r = h * 0.7, c = water, time = 0.6 })
		local sink0 = me.hover or 0
		S.anim(0.45, function(a)
			if me.alive then
				me.hover = sink0 - h * 1.2 * a
			end
		end)
		me.untargetable = true
		-- 2) crepe e avviso attorno al nemico
		S.warn(center, R + 1.5, 0.85, Color3.fromRGB(255, 70, 70))
		local arms = {}
		local all = {}
		for i = 1, 4 do
			local ang = i * math.pi / 2 + 0.4
			local foot = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
			S.fx("uproot", { pos = foot, r = 1.5 })
			local arm = { foot = foot, s = {} }
			for j = 1, 3 do
				local p = S.part({ shape = "Cylinder", color = j == 3 and c2 or c1, life = 5 })
				arm.s[j] = p
				all[#all + 1] = p
			end
			arms[i] = arm
		end
		local st = { rise = 0, curl = 0, sink = 0, on = true }
		local function cleanup()
			st.on = false
			for i = 1, #all do
				S.remove(all[i])
			end
		end
		-- i tentacoli si disegnano da soli ogni frame
		S.loop(function(dt, tm)
			if not (st.on and S.alive(rec) and me.alive) then
				cleanup()
				return false
			end
			for i = 1, #arms do
				local arm = arms[i]
				local inward = G.flatDir(arm.foot, center)
				local hgt = TH * st.rise * (1 - st.sink)
				local p0 = arm.foot - UP * 1
				local wob = math.sin(tm * 5 + i) * 0.6 * (1 - st.curl)
				local p1 = arm.foot + UP * (hgt * 0.45) + inward * (R * 0.15 * st.curl) + Vector3.new(-inward.Z, 0, inward.X) * wob
				local p2 = arm.foot + UP * (hgt * 0.85) + inward * (R * 0.6 * st.curl)
				local p3 = p2 + (UP * (1 - st.curl) + inward * st.curl - UP * 0.6 * st.curl).Unit * (hgt * 0.3)
				local d = math.clamp(h * 0.22, 1, 2.6)
				seg(arm.s[1], p0, p1, d * 1.3)
				seg(arm.s[2], p1, p2, d)
				seg(arm.s[3], p2, p3, d * 0.65)
			end
			return true
		end, 6)
		S.anim(0.85, function(a)
			st.rise = S.ease.back(a) * 0.55
		end)
		local caught = {}
		local eye, iris, pupil
		local function finish()
			cleanup()
			for _, p in ipairs({ eye, iris, pupil }) do
				if p then
					S.remove(p)
				end
			end
			me.untargetable = nil
			me.busy = nil
			S.release(me)
			if me.alive then
				S.fx("geyser", { pos = me.pos, r = h * 0.6, c = water })
				S.say(model, "BLOOORP!", water, 0.8)
			end
		end
		S.seq({
			-- 3) i tentacoli escono e stringono
			{ 0.85, function()
				if not (me.alive and S.alive(rec)) then
					finish()
					return
				end
				S.anim(0.35, function(a)
					st.rise = 0.55 + 0.45 * a
					st.curl = S.ease.out(a)
				end)
				S.shake(center, 1.5)
				local _, list = S.hit(me, center, R + 0.5, 6 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					caught[#caught + 1] = o
					S.status(o, "lift", 1.2, 1, me)
					G.knock(o, UP * 70)
					S.say(G.pos(o) + UP * 3, "STRIIING!", c2, 0.8)
				end
			end },
			-- 4) li sbatte giu'
			{ 1.6, function()
				S.anim(0.25, function(a)
					st.curl = 1 - a * 0.3
					st.rise = 1 - a * 0.5
				end)
				for i = 1, #caught do
					if caught[i].alive then
						G.knock(caught[i], -UP * 90)
					end
				end
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					finish()
					return
				end
				S.fx("crater", { pos = center, r = R })
				S.fx("quake", { pos = center, r = R + 4 })
				for i = 1, #caught do
					if caught[i].alive then
						S.hitOne(me, caught[i], 9 * k, { knock = 25, bag = rec })
					end
				end
				if #caught > 0 then
					S.show("label", center + UP * 4, { tx = "SBADABAM!", c = c2 })
				end
			end },
			-- 5) l'occhio gigante emerge in mezzo e si apre piano (avviso)
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					finish()
					return
				end
				local E = math.clamp(h * 0.55, 3, 7)
				local look = G.flatDir(center, G.pos(S.owner(rec) or me))
				eye = S.part({ shape = "Ball", size = Vector3.new(E, E, E), color = Color3.fromRGB(240, 235, 220), life = 2.8 })
				iris = S.part({ shape = "Cylinder", size = Vector3.new(0.2, E * 0.65, E * 0.65), color = EYE, neon = true, life = 2.8 })
				pupil = S.part({ shape = "Cylinder", size = Vector3.new(0.25, E * 0.5, E * 0.12), color = Color3.new(0, 0, 0), life = 2.8 })
				local Rr = 11
				S.warn(center, Rr, 0.75, EYE)
				S.anim(1.4, function(a)
					local up = math.min(1, a * 2.5)
					local p = center + UP * (E * 0.5 * up - E * 0.6 + E * 0.6 * up)
					local spin = CFrame.Angles(0, math.sin(a * 9) * 0.5 * (1 - a), 0)
					local cf = CFrame.lookAt(p, p - look) * spin
					if eye.Parent then
						eye.CFrame = cf
						local open = math.clamp((a - 0.15) * 3, 0, 1)
						iris.Size = Vector3.new(0.2, E * 0.65 * open, E * 0.65)
						iris.CFrame = cf * CFrame.new(0, 0, E * 0.47) * CFrame.Angles(0, math.pi / 2, 0)
						local slit = a > 0.5 and 0.06 or 0.18
						pupil.Size = Vector3.new(0.25, E * 0.5 * open, E * slit)
						pupil.CFrame = cf * CFrame.new(0, 0, E * 0.5) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end)
				S.say(center + UP * (E + 2), "...", EYE, 0.7)
			end },
			-- 6) la pupilla si stringe: paralisi
			{ 2.85, function()
				if not (me.alive and S.alive(rec)) then
					finish()
					return
				end
				S.show("flash", center, { c = EYE, r = 14 })
				S.fx("nova", { pos = center + UP * 2, r = 11, c = EYE })
				local _, list = S.hit(me, center, 11, 4 * k, { knock = 0, stun = 1.4, bag = rec })
				for i = 1, #list do
					S.say(G.pos(list[i].u) + UP * 3, "!!", EYE, 1)
				end
			end },
			-- 7) tutto sprofonda
			{ 3.7, function()
				S.anim(0.5, function(a)
					st.sink = a
					if eye and eye.Parent then
						eye.CFrame = eye.CFrame - UP * (0.3)
						iris.CFrame = iris.CFrame - UP * 0.3
						pupil.CFrame = pupil.CFrame - UP * 0.3
					end
				end, finish)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			-- entrata: risale da un gorgo (niente danni)
			for _, me in ipairs(rec.units) do
				if me.alive then
					local h = math.clamp(me.height or 6, 3, 16)
					local h0 = me.hover or 0
					S.hold(me, 1.2)
					me.hover = h0 - h
					S.fx("vortex", { pos = me.pos, r = h * 0.8, c = SEA, time = 1 })
					S.anim(1, function(a)
						if me.alive then
							me.hover = h0 - h * (1 - S.ease.out(a))
						end
					end)
					S.say(me.model, "BLUBLUBLU!", SEA, 1)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 4.5,
				next = G.now() + 1.4,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
