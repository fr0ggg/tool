-- NUVOLA TEMPORALESCA (stella C): una nuvola nera con due occhi arrabbiati ti si piazza sopra la testa e
-- ti segue brontolando. Quando un nemico si avvicina, sopra di lui si accende una scintilla e un cerchio
-- giallo ("GRRR!"): mezzo secondo dopo la nuvola gli scarica addosso un fulmine. Alla fine si gonfia,
-- gira su se' stessa ("SFOGO!") e lascia cadere un anello di sei fulmini tutto attorno a te, poi si
-- sfoga in pioggia e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(70, 72, 85)
	local YELLOW = Color3.fromRGB(255, 235, 80)
	local EYE = Color3.fromRGB(255, 255, 255)

	local function run(rec)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, YELLOW)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 16 * sz
		local puffs = {}
		local offs = { Vector3.new(0, 0, 0), Vector3.new(2, -0.3, 0.5), Vector3.new(-2, -0.2, -0.4), Vector3.new(0.6, 0.8, -1.2), Vector3.new(-0.8, 0.5, 1.3) }
		for i = 1, #offs do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3.6, 3, 3.6) * sz, color = DARK, life = 10 })
		end
		local eyes, brows = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = EYE, neon = true, life = 10 })
			brows[i] = S.part({ size = Vector3.new(0.9, 0.2, 0.2), color = Color3.fromRGB(20, 20, 25), life = 10 })
		end
		local swell, spin = 1, 0
		local function cloudPos()
			return G.pos(u) + UP * (9 + math.sin(G.now() * 2) * 0.4)
		end
		S.fx("cloud", { pos = cloudPos(), r = 4, c = DARK, time = 1 })
		S.say(u.model, "TEMPORALE!", c, 0.8)

		local marks = {}
		local nextZap = 1
		local live = true
		S.loop(function(dt, t)
			if not (live and S.alive(rec) and u.alive) then
				for i = 1, #puffs do
					S.remove(puffs[i])
				end
				for i = 1, 2 do
					S.remove(eyes[i])
					S.remove(brows[i])
				end
				return false
			end
			local cp = cloudPos()
			local look = S.dir(u)
			local base = S.face(cp, look) * CFrame.Angles(0, spin, 0)
			for i = 1, #puffs do
				puffs[i].CFrame = base * CFrame.new(offs[i] * sz * swell)
				puffs[i].Size = Vector3.new(3.6, 3, 3.6) * sz * swell
			end
			for i = 1, 2 do
				local s = i == 1 and -1 or 1
				eyes[i].CFrame = base * CFrame.new(s * 0.8, 0.2, -1.9 * sz * swell)
				brows[i].CFrame = base * CFrame.new(s * 0.8, 0.75, -1.95 * sz * swell) * CFrame.Angles(0, 0, s * 0.45)
			end
			-- scintilla e cerchio sopra chi si avvicina, poi il fulmine
			if t >= nextZap and t < 7 then
				local list = G.targets(u.team, G.pos(u), R)
				if #list > 0 then
					nextZap = t + 1.3
					S.say(puffs[1], "GRRR!", c, 0.6)
					for i = 1, math.min(#list, 2) do
						local o = list[i].u
						local at = S.ground(G.pos(o))
						S.warn(at, 2.8, 0.6, c)
						S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), cf = CFrame.new(G.pos(o) + UP * 3.5), color = c, neon = true, life = 0.6 })
						marks[#marks + 1] = { at = at, when = t + 0.6 }
					end
				end
			end
			for i = #marks, 1, -1 do
				local m = marks[i]
				if t >= m.when then
					table.remove(marks, i)
					S.fx("bolt", { from = cp, to = m.at, c = c })
					S.hit(u, m.at, 2.8, 5 * k, { knock = 10, slow = 1, fx = item.fx, bag = rec })
					S.show("label", m.at + UP * 3, { tx = "ZAP!", c = c, dur = 0.6 })
				end
			end
			return true
		end, 9.5)

		-- finale: si gonfia, gira e lascia cadere un anello di fulmini
		S.seq({
			{ 7.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(puffs[1], "SFOGO!", c, 1)
				S.anim(0.9, function(a)
					swell = 1 + 0.4 * a
					spin = a * math.pi * 4
				end)
				local center = S.ground(G.pos(u))
				local ring = {}
				for i = 1, 6 do
					local ang = i * math.pi / 3
					ring[i] = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 8 * sz)
					S.warn(ring[i], 3.5, 0.9, c)
				end
				S.seq({
					{ 0.9, function()
						if not u.alive then
							return
						end
						local cp = cloudPos()
						for i = 1, 6 do
							S.fx("bolt", { from = cp, to = ring[i], c = c, big = i == 1 })
							S.hit(u, ring[i], 3.5, 6 * k, { knock = 35, fx = item.fx, bag = rec })
						end
						S.shake(center, 1.2)
					end },
					{ 1.3, function()
						live = false
						S.fx("cloud", { pos = cloudPos(), r = 5, c = Color3.fromRGB(150, 180, 220), time = 1 })
						S.show("glyphs", cloudPos(), { tx = "''", c = Color3.fromRGB(120, 170, 255), n = 8, mode = "rain", dur = 1 })
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9
			rec.expires = G.now() + 9
			run(rec)
		end,
	}
end
