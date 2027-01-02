-- BOBINA DI TESLA (stella H, build): la torretta che spara fulmini resta. In piu' la bobina CANTA: attorno
-- alla cima girano tre scintille, lei ronza "BZZ-BZ-BZZZ!" e suona una melodia di scariche. Ogni nota
-- ("DO!", "MI!", "SOL!") e' un fulmine che cade su un cerchio acceso per terra, sempre piu' vicino al
-- nemico; l'ultima e' un ACCORDO: tre fulmini insieme attorno a lui, che resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ELEC = Color3.fromRGB(140, 200, 255)
	local COPPER = Color3.fromRGB(205, 120, 60)
	local NOTES = { "DO!", "MI!", "SOL!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, ELEC)
			local B = S.ground(spot)
			local TOP = B + UP * (3.6 * math.clamp(item.size or 1, 0.8, 1.6))
			-- tre scintille che girano attorno alla cima
			local sparks = {}
			for i = 1, 3 do
				sparks[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = (i == 2) and (item.colors[1] or COPPER) or c, neon = true, life = 3.2 })
			end
			S.loop(function(dt, t)
				if not (S.alive(rec) and sparks[1].Parent) then
					return false
				end
				for i = 1, 3 do
					local a = t * (6 + t * 2) + i * 2.09
					sparks[i].CFrame = CFrame.new(TOP + Vector3.new(math.cos(a) * 1.6, math.sin(t * 9 + i) * 0.4, math.sin(a) * 1.6))
				end
				return t < 3.1
			end, 3.2)
			S.say(TOP + UP * 1.5, "BZZ-BZ-BZZZ!", c, 0.9)
			S.show("glyphs", TOP, { tx = "♪♫", c = c, n = 6, mode = "rise", dur = 1.4 })
			local P
			local spots = {}
			local function zap(to, r, dmg, word, opts)
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fx("bolt", { c = c, from = TOP, to = to + UP * 0.5 })
				S.show("ring", TOP, { c = c, r = 2, dur = 0.3 })
				if word then
					S.show("label", to + UP * 4, { tx = word, c = c, size = 0.9 })
				end
				S.hit(u, to, r, dmg, opts)
			end
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 50)
					P = e and S.ground(G.pos(e)) or S.ground(B + dir * 18)
					local d = G.flatDir(B, P)
					local side = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 3 do
						spots[i] = S.ground(B:Lerp(P, 0.25 + i * 0.2) + side * ((i % 2 == 0) and 2.5 or -2.5))
					end
					S.warn(spots[1], 3, 0.6, c)
				end },
				{ 0.55, function()
					if spots[2] then
						S.warn(spots[2], 3, 0.6, c)
					end
				end },
				{ 0.85, function()
					if spots[1] then
						zap(spots[1], 3, 3 * k, NOTES[1], { knock = 10, fx = item.fx, bag = rec })
					end
					if spots[3] then
						S.warn(spots[3], 3, 0.6, c)
					end
				end },
				{ 1.15, function()
					if spots[2] then
						zap(spots[2], 3, 3 * k, NOTES[2], { knock = 10, fx = item.fx, bag = rec })
					end
					-- avviso dell'accordo: tre cerchi attorno al nemico
					if P then
						S.warn(P, 5, 0.9, c)
					end
				end },
				{ 1.45, function()
					if spots[3] then
						zap(spots[3], 3, 3 * k, NOTES[3], { knock = 10, fx = item.fx, bag = rec })
					end
				end },
				{ 2.1, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 3 do
						local a = i * 2.09
						S.fx("bolt", { big = true, c = c, from = TOP, to = P + Vector3.new(math.cos(a) * 2.5, 0.5, math.sin(a) * 2.5) })
					end
					S.show("label", P + UP * 6, { tx = "ACCORDO!", c = c, size = 1.3 })
					S.flash(P, c, 8)
					zap(P, 5, 8 * k, nil, { knock = 25, up = 12, stun = 0.6, fx = item.fx, bag = rec })
				end },
				{ 3.1, function()
					for i = 1, 3 do
						S.fade(sparks[i], 0.3)
					end
				end },
			})
		end,
	}
end
