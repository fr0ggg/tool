-- SIRENA (stella C): la sirena alza la testa e canta "LA LA LAAA~": tre note musicali luccicanti
-- fluttuano lente verso i nemici (si vedono arrivare). Chi viene toccato da una nota resta incantato
-- (cuoricini) e scivola piano verso di lei. Quando ce l'ha vicino, attorno a lei si accende un cerchio
-- color acqua: la coda gigante si alza e spazza tutto in giro con un'onda ("SPLAAASH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(70, 220, 210)
	local NOTE = Color3.fromRGB(255, 150, 220)

	local function song(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		local nc = item.colors[3] or NOTE
		S.hold(me, 3.4)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.pose(model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.3)
		S.say(model, "LA LA LAAA~", nc, 1.4)

		-- 1) note che fluttuano verso fino a tre nemici
		local foes = G.targets(me.team, me.pos, 24)
		local charmed = {}
		for i = 1, 3 do
			local o = foes[i] and foes[i].u or (i == 1 and t) or nil
			if o and not charmed[o] then
				charmed[o] = false
				local note = S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", color = nc, neon = true, life = 2 })
				local stem = S.part({ size = Vector3.new(0.15, 1.2, 0.15), color = nc, neon = true, life = 2 })
				local from = me.pos + UP * ((me.height or 5) * 0.9)
				S.anim(0.9 + i * 0.15, function(a)
					if not (note.Parent and o.alive) then
						return
					end
					local p = from:Lerp(G.pos(o) + UP * 1.5, a) + UP * math.sin(a * math.pi * 3) * 1.2
					note.CFrame = CFrame.new(p)
					stem.CFrame = CFrame.new(p + Vector3.new(0.3, 0.6, 0))
				end, function()
					S.remove(note)
					S.remove(stem)
					if o.alive and me.alive and S.alive(rec) then
						charmed[o] = true
						S.status(o, "charm", 2, 1, me)
						S.show("glyphs", G.pos(o) + UP * 2, { tx = "<3", c = nc, n = 3, mode = "rise" })
						S.hitOne(me, o, 2 * k, { knock = 0, bag = rec })
					end
				end)
			end
		end

		-- 2) gli incantati scivolano verso di lei
		S.seq({
			{ 1.3, function()
				S.anim(1.0, function(a, dt)
					if not me.alive then
						return
					end
					for o, ok in pairs(charmed) do
						if ok and o.alive then
							local d = me.pos - G.pos(o)
							local flat = Vector3.new(d.X, 0, d.Z)
							if flat.Magnitude > 4 then
								G.pull(o, flat.Unit * 9 * dt)
							end
						end
					end
				end)
				S.warn(S.ground(me.pos), 9, 1.0, c)
				S.pose(model, "Tail", CFrame.Angles(math.rad(70), 0, 0), 0.8)
			end },
			-- 3) colpo di coda a giro
			{ 2.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "Tail", CFrame.Angles(math.rad(-40), 0, 0), 0.15)
				S.pose(model, "Head", CFrame.new(), 0.3)
				local g = S.ground(me.pos)
				S.fx("geyser", { pos = g, r = 9, c = c })
				S.fx("swing", { model = model, c = c, arc = 360, reach = 9, n = 1, spin = true })
				S.show("ring", g, { c = c, r = 9, n = 2 })
				S.say(model, "SPLAAASH!", c, 0.9)
				S.hit(me, g, 9, 10 * k, { knock = 65, fx = item.fx, bag = rec })
			end },
			{ 2.8, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 3,
				fn = function(me, t)
					return song(me, t, rec)
				end,
			}
		end,
	}
end
