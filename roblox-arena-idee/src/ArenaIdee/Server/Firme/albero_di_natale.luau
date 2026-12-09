-- ALBERO DI NATALE (stella C): l'albero spunta davanti a te e cresce ("PLIN PLIN!"), le lucine a spirale
-- si accendono e corrono di colore in colore. Tre volte le lucine di un colore lampeggiano, l'albero si
-- scuote e una pallina di quel colore si stacca e vola sul nemico (cerchio a terra): scoppia in vetri
-- elettrici. Alla fine la stella in cima si carica, gira e scaglia un raggio sul nemico; poi le luci
-- si spengono una alla volta e l'albero sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHTS = {
		Color3.fromRGB(255, 60, 60),
		Color3.fromRGB(60, 160, 255),
		Color3.fromRGB(255, 220, 60),
		Color3.fromRGB(200, 80, 255),
	}
	local STAR = Color3.fromRGB(255, 230, 90)
	local NL = 8

	local function run(rec, spot)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 2.5)
		local h = math.clamp(8 * size, 5, 16)
		local base = S.ground(spot)
		local tree = S.model(item, { height = h })
		rec.model = tree
		S.place(tree, CFrame.new(base))
		S.grow(tree, 0.2, 1, 0.6)
		S.fx("spawn", { pos = base, r = 3, c = item.colors[1] })
		S.say(base + UP * (h + 2), "PLIN PLIN!", STAR, 1)
		-- lucine a spirale e stella
		local lights = {}
		for i = 1, NL do
			local f = i / (NL + 1)
			lights[i] = {
				p = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6) * size, color = LIGHTS[(i - 1) % 4 + 1], neon = true, life = 11 }),
				f = f, a = i * 2.2, ci = (i - 1) % 4 + 1,
			}
		end
		local star = S.part({ size = Vector3.new(1.4, 1.4, 0.4) * size, color = STAR, neon = true, life = 11 })
		rec.lights = lights
		rec.star = star
		local flashColor = nil
		local starBig = 1
		local rock = 0
		S.loop(function(dt, t)
			if not (S.alive(rec) and tree.Parent) then
				return false
			end
			local lean = math.sin(t * 30) * rock
			S.place(tree, CFrame.new(base) * CFrame.Angles(lean, 0, lean * 0.6))
			for i = 1, #lights do
				local L = lights[i]
				if L.p.Parent then
					local r = (1 - L.f) * h * 0.32 + 0.3
					L.p.Position = base + Vector3.new(math.cos(L.a) * r, L.f * h * 0.85 + 0.5, math.sin(L.a) * r)
					local step = math.floor(t * 4)
					local col = LIGHTS[(L.ci + step) % 4 + 1]
					if flashColor then
						col = (math.floor(t * 12) % 2 == 0) and flashColor or Color3.new(1, 1, 1)
					end
					L.p.Color = col
				end
			end
			if star.Parent then
				star.CFrame = CFrame.new(base + UP * (h + 0.4)) * CFrame.Angles(0, t * 2, math.rad(45))
				star.Size = Vector3.new(1.4, 1.4, 0.4) * size * starBig
			end
			return true
		end, 11)

		local function ornament(i)
			local t = G.nearestEnemy(u.team, base, 55)
			if not (S.alive(rec) and u.alive and t) then
				return
			end
			local col = LIGHTS[(i - 1) % 4 + 1]
			flashColor = col
			rock = 0.05
			S.say(tree, "DIN DON!", col, 0.7)
			local land = S.ground(G.pos(t))
			local R = 4 * size
			S.warn(land, R, 0.8, col)
			S.seq({ { 0.8, function()
				flashColor = nil
				rock = 0
				if not (S.alive(rec) and u.alive) then
					return
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * size, color = col, mat = "Glass", life = 2 })
				local from = base + UP * h * 0.5
				S.fly(ball, from, land + UP * 0.6, 0.45, 6, function()
					S.remove(ball)
					if not u.alive then
						return
					end
					S.boom(u, land, R, 7 * k, { knock = 35, fx = item.fx or "shock", c = col, bag = rec })
					S.show("props", land + UP, { mode = "wedge", c = col, c2 = Color3.new(1, 1, 1), n = 10, size = 0.4 })
				end)
			end } })
		end

		S.seq({
			{ 1.2, function() ornament(1) end },
			{ 2.8, function() ornament(2) end },
			{ 4.4, function() ornament(3) end },
			-- la stella si carica e scaglia il raggio
			{ 6.0, function()
				local t = G.nearestEnemy(u.team, base, 60)
				if not (S.alive(rec) and u.alive and t and star.Parent) then
					return
				end
				starBig = 2
				S.show("sparkle", star, { c = STAR, n = 14 })
				S.say(star, "STELLA!", STAR, 0.8)
				local tp = S.ground(G.pos(t))
				S.warn(tp, 3.5 * size, 0.7, STAR)
				S.seq({ { 0.7, function()
					starBig = 1
					if not (S.alive(rec) and u.alive and star.Parent) then
						return
					end
					S.fx("bolt", { from = star.Position, to = tp, c = STAR, big = true })
					S.hit(u, tp, 3.5 * size, 9 * k, { stun = 0.8, fx = item.fx, bag = rec })
					S.show("label", tp + UP * 4, { tx = "BUON NATALE!", c = STAR })
				end } })
			end },
			-- le luci si spengono una alla volta
			{ 7.4, function()
				for i = 1, #lights do
					local p = lights[i].p
					G.after(i * 0.12, function()
						if p.Parent then
							S.remove(p)
						end
					end, "lucina")
				end
			end },
			{ 8.6, function()
				if tree.Parent then
					S.fx("poof", { pos = base + UP * 2, r = 4, c = item.colors[1] })
					S.fade(tree, 0.6)
				end
				if star.Parent then
					S.fade(star, 0.6)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9.5
			rec.expires = G.now() + 9.5
			run(rec, spot)
		end,
		onEnd = function(rec)
			if rec.lights then
				for i = 1, #rec.lights do
					S.remove(rec.lights[i].p)
				end
			end
			if rec.star then
				S.remove(rec.star)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
