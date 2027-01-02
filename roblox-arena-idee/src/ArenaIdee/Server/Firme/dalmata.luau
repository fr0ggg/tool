-- DALMATA (stella F, evocazione): i dalmata corrono a mettersi ai quattro angoli attorno al nemico e si
-- scrollano come dopo il bagno ("SHAKE SHAKE!"): le macchie nere volano via e diventano quattro puntini
-- numerati a terra. Poi un filo nero unisce i puntini 1-2-3-4 come nei giochini dei giornalini
-- e quando il disegno si chiude ("COMPLETATO!") chi e' rimasto dentro viene schiacciato e stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function connect(me, t, rec)
		if not (t and t.alive and S.alive(rec)) or (rec.dotsBusy or 0) > G.now() then
			return false
		end
		rec.dotsBusy = G.now() + 6
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.new(1, 1, 1))
		local cs = item.colors[2] or BLACK
		local R = 6.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local tp = S.ground(G.pos(t))
		local dogs = {}
		for i = 1, #rec.units do
			local d = rec.units[i]
			if d.alive and d.model and d.model.Parent and #dogs < 4 then
				dogs[#dogs + 1] = d
			end
		end
		if #dogs == 0 then
			dogs[1] = me
		end
		local corners = {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + math.pi / 4
			corners[i] = S.ground(tp + Vector3.new(math.cos(a), 0, math.sin(a)) * R)
		end
		S.warn(tp, R, 1.6, cs)
		S.say(dogs[1].model, "SHAKE SHAKE!", cs, 1)
		-- i cani corrono agli angoli
		for i = 1, #dogs do
			local d = dogs[i]
			S.hold(d, 2.6)
			local from, to = d.pos, corners[i] + G.flatDir(tp, corners[i]) * 1.5
			S.anim(0.5, function(a)
				if d.alive then
					d.pos = S.ground(from:Lerp(to, S.ease.out(a)))
				end
			end)
		end
		-- le macchie volano via e diventano i puntini numerati
		local dots = {}
		for i = 1, 4 do
			local d = dogs[((i - 1) % #dogs) + 1]
			S.seq({ { 0.5 + i * 0.1, function()
				if not (d.alive and S.alive(rec)) then
					return
				end
				local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.4, 1.4), color = cs, life = 3.2 })
				S.fly(dot, G.pos(d) + UP * 2, corners[i] + UP * 0.1, 0.35, 3, function()
					if dot.Parent then
						dot.CFrame = CFrame.new(corners[i] + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
						S.say(corners[i] + UP * 1.5, tostring(i), c, 1.6)
					end
				end)
				dots[i] = dot
			end } })
		end
		-- il filo unisce i puntini, uno alla volta
		for i = 1, 4 do
			S.seq({ { 1.1 + i * 0.15, function()
				if not S.alive(rec) then
					return
				end
				local a, b = corners[i] + UP * 0.25, corners[(i % 4) + 1] + UP * 0.25
				S.part({ size = Vector3.new(0.35, 0.2, (b - a).Magnitude), cf = CFrame.lookAt((a + b) / 2, b), color = cs, neon = true, life = 1.6 - i * 0.1 })
			end } })
		end
		S.seq({ { 1.85, function()
			if not S.alive(rec) then
				return
			end
			local fill = S.part({ size = Vector3.new(R * 1.414, 0.15, R * 1.414), cf = CFrame.new(tp + UP * 0.15) * CFrame.Angles(0, math.pi / 4, 0), color = cs, transp = 0.3, life = 1 })
			S.fade(fill, 0.9)
			S.show("label", tp + UP * 5, { tx = "COMPLETATO!", c = c })
			S.show("ring", tp, { c = cs, r = R + 1, n = 2 })
			local _, list = S.hit(dogs[1], tp, R, 12 * k, { knock = 20, stun = 0.7, fx = item.fx, bag = rec })
			for j = 1, #(list or {}) do
				S.show("props", G.pos(list[j].u), { c = cs, n = 6, mode = "ball" })
			end
			for i = 1, #dogs do
				if dogs[i].alive then
					S.say(dogs[i].model, "WOOF!", c, 0.6)
				end
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 28,
				pause = 2.6,
				fn = function(me, t)
					return connect(me, t, rec)
				end,
			}
		end,
	}
end
