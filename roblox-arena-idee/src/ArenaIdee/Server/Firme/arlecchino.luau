-- ARLECCHINO (stella I, summon): il servitore furbo e saltellante arriva come sempre. Ogni tanto fa la
-- sua ARLECCHINATA: con tre salti acrobatici disegna un triangolo attorno al nemico e dove atterra ("HOP!"
-- "LA'!" "OPLA'!") lascia per terra una toppa a rombo del suo vestito, rossa, verde e gialla. Le toppe si
-- uniscono con righe colorate, lui fa un inchino e batte il batocchio: le toppe saltano su girando come
-- coriandoli giganti e chi sta nel triangolo resta tutto frastornato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WORDS = { "HOP!", "LA'!", "OPLA'!" }

	local function harlequinade(me, t, rec)
		if me.arlBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = { item.colors[1] or Color3.fromRGB(220, 40, 40), item.colors[2] or Color3.fromRGB(40, 170, 70), item.colors[3] or Color3.fromRGB(255, 210, 40) }
		local c = G.fxColor(item.fx, cols[3])
		me.arlBusy = true
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 5.5
		local base = math.atan2(d.Z, d.X) + math.pi
		local spots, tiles = {}, {}
		for i = 1, 3 do
			local a = base + (i - 1) * math.pi * 2 / 3
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
		end
		S.say(me.model, "ECCOMI, PADRONE!", cols[3], 0.8)
		for i = 1, 3 do
			S.seq({ { 0.1 + (i - 1) * 0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local to = spots[i]
				tiles[i] = S.part({ size = Vector3.new(2.8, 0.12, 2.8), color = cols[i], transp = 0.5, life = 3.4,
					cf = CFrame.new(to + UP * 0.07) * CFrame.Angles(0, math.pi / 4 + base, 0) })
				S.warn(to, 2.4, 0.55, cols[i])
				local from = me.pos
				local dest = Vector3.new(to.X, from.Y, to.Z)
				S.anim(0.55, function(a)
					if me.alive then
						me.pos = from:Lerp(dest, a)
						me.hover = 6 * math.sin(math.pi * a)
						me.facing = G.flatDir(me.pos, P)
					end
				end, function()
					me.hover = 0
					if not (me.alive and S.alive(rec)) then
						return
					end
					tiles[i].Transparency = 0
					S.show("label", to + UP * 5, { tx = WORDS[i], c = cols[i], size = 0.9 })
					S.show("sparkle", to + UP, { c = cols[i], n = 5 })
					S.hit(me, to, 2.4, 3 * k, { knock = 12, fx = item.fx, bag = rec })
				end)
			end } })
		end
		S.seq({
			{ 1.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- le righe colorate che uniscono le toppe: il triangolo d'avviso
				for i = 1, 3 do
					local a, b = spots[i], spots[i % 3 + 1]
					S.part({ size = Vector3.new(0.6, 0.1, (b - a).Magnitude), color = cols[i], neon = true, transp = 0.3, life = 0.9,
						cf = CFrame.lookAt((a + b) / 2 + UP * 0.1, b + UP * 0.1) })
				end
				S.warn(P, R - 0.5, 0.75, c)
				S.say(me.model, "UN INCHINO...", cols[1], 0.7)
				me.facing = G.flatDir(me.pos, P)
			end },
			{ 2.5, function()
				me.arlBusy = nil
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "ARLECCHINATA!", c = cols[3], size = 1.3 })
				S.show("label", me.pos + UP * 6, { tx = "CLAC!", c = cols[1], size = 0.9 })
				S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[2], n = 16 })
				local _, list = S.hit(me, P, R - 0.5, 7 * k, { knock = 8, up = 12, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, me)
					S.show("glyphs", list[i].u, { tx = "?", c = cols[(i % 3) + 1], n = 4 })
				end
				for i = 1, 3 do
					local tile = tiles[i]
					if tile and tile.Parent then
						local p0 = tile.Position
						S.anim(0.7, function(a)
							if tile.Parent then
								tile.CFrame = CFrame.new(p0 + UP * (8 * a)) * CFrame.Angles(a * 7, a * 9 + i, 0)
								tile.Transparency = a
							end
						end, function()
							S.remove(tile)
						end)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.arlN = (rec.arlN or 0) + 1
			u.special = {
				every = 7,
				range = 32,
				pause = 2.8,
				next = G.now() + 0.5 + (rec.arlN - 1) * 3.5,
				fn = function(me, t)
					return harlequinade(me, t, rec)
				end,
			}
		end,
	}
end
