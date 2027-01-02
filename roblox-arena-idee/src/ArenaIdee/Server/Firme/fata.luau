-- FATA (stella B): la fatina fa "TIN-TIN!" e vola in una spirale che si stringe attorno al nemico,
-- lasciando una scia di polvere luccicante: ogni granello si accende dopo mezzo secondo (prima e'
-- pallido) e chi lo tocca si mette a fluttuare in aria, indifeso. Al centro della spirale la polvere
-- scoppia in una nuvola di brillantini (cerchio d'avviso). Poi la fata torna da te e ti avvolge in uno
-- scudo di brillantini che ti gira attorno per qualche secondo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 220)
	local GLINT = Color3.fromRGB(255, 245, 180)

	local function shield(rec, c)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		G.buff(u, "armor", 0.35, 3)
		S.say(u.model, "SCUDO DI BRILLANTINI!", c, 1)
		S.show("sparkle", u, { c = c, n = 10, dur = 1 })
		local dots = {}
		for i = 1, 5 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = i % 2 == 0 and c or GLINT, neon = true, life = 3.2 })
		end
		S.anim(3, function(a)
			if not u.alive then
				return
			end
			local p = G.pos(u)
			for i = 1, #dots do
				local ang = a * 25 + i * math.pi * 2 / 5
				if dots[i].Parent then
					dots[i].CFrame = CFrame.new(p + Vector3.new(math.cos(ang) * 3, 1 + math.sin(ang * 1.5 + i) * 1.2, math.sin(ang) * 3))
				end
			end
		end, function()
			for i = 1, #dots do
				S.remove(dots[i])
			end
		end)
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or PINK
		me.busy = true
		me.dash = nil
		S.hold(me, 3.6)
		local function done()
			me.busy = nil
			S.release(me)
		end
		local center = S.ground(G.pos(t))
		S.say(model, "TIN-TIN!", c, 0.7)
		S.warn(center, 3.2, 1.5, c)
		local start = me.pos
		local a0 = math.atan2(start.Z - center.Z, start.X - center.X)
		local dust = {}
		local touched = {}
		local nextDrop = 0
		-- la spirale: 1,5 giri che si stringono, lasciando polvere
		S.anim(1.5, function(a, dt)
			if not me.alive then
				return
			end
			local ang = a0 + a * math.pi * 3
			local r = 8 - 6 * a
			local p = center + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			me.pos = S.ground(p)
			me.hover = 2.5 + math.sin(a * 12) * 0.6
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			if a >= nextDrop then
				nextDrop = a + 0.08
				local g = S.ground(p) + UP * 1.5
				local d = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), cf = CFrame.new(g), color = c, neon = true, transp = 0.7, life = 2.4 })
				dust[#dust + 1] = { p = d, pos = g, born = G.now() }
			end
		end)
		-- i granelli si accendono dopo 0,5 s; chi li tocca fluttua
		S.loop(function(dt, tm)
			if not (S.alive(rec) and me.alive) then
				for i = 1, #dust do
					S.remove(dust[i].p)
				end
				return false
			end
			local now = G.now()
			local any = false
			for i = 1, #dust do
				local d = dust[i]
				if d.p.Parent then
					any = true
					local live = now - d.born >= 0.5
					d.p.Transparency = live and (0.1 + math.sin(tm * 20 + i) * 0.1) or 0.7
					d.p.Color = live and GLINT or c
					if live then
						for _, e in ipairs(G.targets(me.team, d.pos, 2)) do
							local o = e.u
							if not touched[o] then
								touched[o] = true
								S.hitOne(me, o, 4 * k, { knock = 0, bag = rec })
								S.status(o, "lift", 1.5, 1, me)
								G.knock(o, UP * 40)
								S.say(G.pos(o) + UP * 3, "FLUTTUA~", GLINT, 0.9)
							end
						end
					end
				end
			end
			return any or tm < 1.6
		end, 4.5)
		S.seq({
			-- scoppio di brillantini al centro della spirale
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.show("sparkle", center + UP * 2, { c = GLINT, n = 16, r = 3, dur = 0.8 })
				S.fx("pop", { pos = center + UP * 1, r = 3.5, c = c })
				local _, list = S.hit(me, center, 3.2, 6 * k, { knock = 0, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "lift", 3, 1, me)
					G.knock(o, UP * 55)
				end
				S.say(model, "PLING!", GLINT, 0.6)
			end },
			-- torna da te: scudo di brillantini
			{ 1.7, function()
				local u = S.owner(rec)
				if not (me.alive and u and u.alive) then
					done()
					return
				end
				local from = me.pos
				S.anim(0.6, function(a)
					if me.alive and u.alive then
						me.pos = S.ground(from:Lerp(G.pos(u) + Vector3.new(2, 0, 2), S.ease.inOut(a)))
						me.hover = 2.5 + math.sin(a * math.pi) * 3
					end
				end, function()
					shield(rec, c)
					done()
				end)
			end },
		})
		return true
	end

	return {
		spec = { atk = "fly" },
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.4,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
