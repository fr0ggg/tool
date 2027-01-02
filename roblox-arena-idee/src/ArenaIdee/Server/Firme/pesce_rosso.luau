-- PESCE ROSSO (stella G, sparo): le bolle normali restano. Al primo colpo e poi ogni 5 sopra la tua testa
-- compare il pesciolino, gira su se stesso "DOVE ERO?" e sputa sei bolle a raggiera... che si fermano a
-- mezz'aria: se ne sono gia' dimenticate! Sul nemico si accende il cerchio, "AH, SI'!": tutte le bolle
-- gli piombano addosso insieme e scoppiano in un gran "BLOB!" che lo spinge via in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local N = 6

	local function forget(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local orange = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 4.5 * sz
		local fish = S.model(item, { height = 1.6 * sz })
		S.remove(fish, 2.6)
		local spinning = true
		S.loop(function(dt, t)
			if not (fish.Parent and u.alive and u.root) then
				return false
			end
			local turn = spinning and t * 10 or 0
			S.place(fish, CFrame.new(G.pos(u) + UP * (5 + math.sin(t * 6) * 0.3)) * CFrame.Angles(0, turn, 0))
			return t < 2.5
		end, 2.6)
		S.say(fish, "DOVE ERO?", orange, 0.9)
		S.show("glyphs", u, { tx = "?", c = orange, n = 3, mode = "orbit", dur = 1.2 })
		local bubbles, stops = {}, {}
		local at
		S.seq({
			{ 0.4, function()
				-- sei bolle a raggiera che si fermano a meta' strada
				local center = G.pos(u) + UP * 5
				for i = 1, N do
					local ang = i / N * math.pi * 2
					local b = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = c, mat = "Glass", transp = 0.35, life = 2.4 })
					bubbles[i] = b
					stops[i] = center + Vector3.new(math.cos(ang) * 7, (i % 2) * 1.5 - 1, math.sin(ang) * 7)
					S.fly(b, center, stops[i], 0.3 + i * 0.04, 0)
				end
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				spinning = false
				local e = S.enemy(u, 50)
				at = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 40))
				S.warn(at, R, 0.75, c)
				for i = 1, N do
					if bubbles[i].Parent then
						S.show("glyphs", bubbles[i], { tx = "?", c = orange, n = 1, mode = "rise", dur = 0.5 })
					end
				end
			end },
			{ 1.4, function()
				if not (u.alive and at) then
					return
				end
				S.say(fish, "AH, SI'!", orange, 0.8)
				for i = 1, N do
					local b = bubbles[i]
					if b.Parent then
						S.fly(b, b.Position, at + UP * 2, 0.25, 2)
					end
				end
			end },
			{ 1.7, function()
				if not (u.alive and at) then
					return
				end
				for i = 1, N do
					S.remove(bubbles[i])
				end
				S.show("label", at + UP * 5, { tx = "BLOB!", c = c, size = 1.2 })
				S.fx("pop", { pos = at + UP * 2, r = R, c = c })
				S.show("props", at, { c = c, n = 8, mode = "ball" })
				S.hit(u, at, R, 9 * k, { knock = 45, up = 18, fx = item.fx, bag = w })
				S.fade(fish, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 5 == 1 then
				forget(ps, item, w)
			end
		end,
	}
end
