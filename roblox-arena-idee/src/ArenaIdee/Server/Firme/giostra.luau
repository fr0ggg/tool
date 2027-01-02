-- GIOSTRA (stella E, cosa grande): la giostra cade dal cielo come sempre. Appena tocca terra parte la
-- musichetta ("TIRO-LIRO-LA'!") e sei cavallini sui pali dorati spuntano tutt'attorno, su e giu',
-- dentro un cerchio d'avviso. Poi la giostra gira sempre piu' veloce: chi c'e' dentro viene trascinato
-- in tondo coi cavalli, e all'"ULTIMO GIRO!" viene sbalzato fuori tutto confuso: "CHE GIRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local HORSE = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 150, 200), Color3.fromRGB(150, 210, 255) }
	local N = 6

	local function ride(rec, me)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 130, 200))
		local at = S.ground(me.pos or G.pos(me))
		local R = math.clamp(8 * (item.size or 1), 7, 14)
		local horses = {}
		for i = 1, N do
			local col = HORSE[(i % 3) + 1]
			horses[i] = {
				body = S.part({ size = Vector3.new(0.9, 1.1, 2.2), color = col, life = 4.6 }),
				head = S.part({ size = Vector3.new(0.7, 1.2, 0.8), color = col, life = 4.6 }),
				pole = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.25, 0.25), color = GOLD, neon = true, life = 4.6 }),
			}
		end
		S.say(at + UP * 9, "TIRO-LIRO-LA'!", GOLD, 1.2)
		S.show("glyphs", at + UP * 5, { tx = "♪♫", c = GOLD, n = 10, mode = "swirl", dur = 3.5 })
		S.warn(at, R, 0.7, c)
		local ang, speed, rise = 0, 0.8, 0
		S.anim(0.6, function(a)
			rise = S.ease.back(a)
		end)
		local pulled = 0
		S.loop(function(dt, t)
			if t > 4.2 or not (S.alive(rec) and u.alive) then
				for i = 1, N do
					local h = horses[i]
					S.fade(h.body, 0.4)
					S.fade(h.head, 0.4)
					S.fade(h.pole, 0.4)
				end
				return false
			end
			if t > 0.7 then
				speed = math.min(6, speed + dt * 2.2)
			end
			ang = ang + speed * dt
			for i = 1, N do
				local h = horses[i]
				local a = ang + (i / N) * math.pi * 2
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local tan = Vector3.new(-out.Z, 0, out.X)
				local p = at + out * R * 0.75 + UP * (rise * 2.5 - 2.5 + 1.5 + math.sin(t * 5 + i * 1.7) * 0.6)
				local cf = CFrame.lookAt(p, p + tan)
				if h.body.Parent then
					h.body.CFrame = cf
					h.head.CFrame = cf * CFrame.new(0, 0.8, -1.1) * CFrame.Angles(0.4, 0, 0)
					h.pole.CFrame = CFrame.new(at + out * R * 0.75 + UP * (rise * 2.5)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			-- trascinati in tondo (dopo l'avviso)
			if t > 0.7 and t < 3.2 then
				pulled = pulled + dt
				if pulled >= 0.2 then
					pulled = 0
					local list = S.targets(u.team, at, R + 1)
					for i = 1, #list do
						local o = list[i].u
						local off = G.pos(o) - at
						local out = Vector3.new(off.X, 0, off.Z)
						if out.Magnitude > 0.5 then
							out = out.Unit
							G.pull(o, Vector3.new(-out.Z, 0, out.X) * speed * 0.6 - out * 0.4)
						end
					end
				end
			end
			return true
		end, 4.5)
		S.seq({
			{ 0.7, function()
				if S.alive(rec) and u.alive then
					S.show("label", at + UP * 6, { tx = "SI PARTE!", c = GOLD })
					S.hit(u, at, R, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				end
			end },
			{ 2.6, function()
				if S.alive(rec) and u.alive then
					S.warn(at, R + 1, 0.6, c)
					S.say(at + UP * 8, "ULTIMO GIRO!", c, 0.8)
				end
			end },
			{ 3.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local n, list = S.hit(u, at, R + 1, 7 * k, { knock = 70, up = 30, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 2, 1, u)
				end
				S.show("label", at + UP * 6, { tx = "CHE GIRO!", c = c, size = 1.3 })
				S.show("confetti", at + UP * 4, { c = c, c2 = GOLD, n = 20 })
				S.show("ring", at, { c = GOLD, r = R + 2 })
			end },
		})
	end

	return {
		onLand = function(rec, me)
			-- passo a tempo: cosi' un errore viene segnalato (onLand e' chiamato in silenzio)
			S.seq({ { 0.05, function()
				ride(rec, me)
			end } })
		end,
	}
end
