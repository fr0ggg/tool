-- PONTE (stella C): un ponticello ad arco si costruisce asse dopo asse davanti a te ("TOC TOC TOC"),
-- con i pilastri di pietra ai lati: ci puoi correre sopra. Ma e' un ponte-trappola: appena un nemico
-- ci mette piede le assi scricchiolano e tremano ("CRAC...", cerchi lungo tutto il ponte), poi il
-- ponte crolla a pezzi e sotto si apre un fossato d'acqua: "SPLASH!", chi c'era sopra finisce a mollo
-- (danno e rallentato) e le assi galleggiano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 140, 220)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.8, 1.6)
		local stone = item.colors[1] or Color3.fromRGB(150, 150, 150)
		local wood = item.colors[2] or Color3.fromRGB(140, 95, 55)
		local L = 26 * size
		local W = 7 * size
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local a = S.ground(spot)
		local b = S.ground(spot + dir * L)
		local center = (a + b) / 2
		local function deck(f)
			-- altezza dell'arco del ponte (0..1 lungo il ponte)
			return a:Lerp(b, f) + UP * (0.6 + 3 * math.sin(math.pi * f))
		end

		-- 1) assi che salgono una dopo l'altra, poi pilastri e corrimano
		local planks = {}
		local n = 9
		for i = 1, n do
			local f = (i - 0.5) / n
			local p = deck(f)
			local slope = math.atan(3 * math.pi * math.cos(math.pi * f) / L)
			local cf = S.face(p, dir) * CFrame.Angles(slope, 0, 0)
			local pl = S.part({ size = Vector3.new(W, 0.6, L / n + 0.15), cf = cf - UP * 8, color = wood, mat = "WoodPlanks", solid = true, life = 12 })
			planks[i] = { part = pl, cf = cf }
			G.after(i * 0.09, function()
				if pl.Parent then
					S.anim(0.25, function(t)
						if pl.Parent then
							pl.CFrame = cf - UP * 8 * (1 - S.ease.back(t))
						end
					end)
					if i % 3 == 0 then
						S.say(p, "TOC!", wood, 0.5)
					end
				end
			end, "ponte")
		end
		local extra = {}
		for i = 0, 1 do
			for j = -1, 1, 2 do
				local g = S.ground((i == 0 and a or b) + side * (W / 2 + 0.6) * j)
				extra[#extra + 1] = S.part({ size = Vector3.new(1.4, 4, 1.4), cf = CFrame.new(g + UP * 2), color = stone, mat = "Slate", life = 12 })
			end
		end
		S.seq({ { 1.0, function()
			S.fx("build", { pos = center, r = L / 2, c = stone })
			S.say(center + UP * 4, "PONTE PRONTO!", stone, 1)
		end } })

		-- 2) aspetta un nemico sopra il ponte (o crolla da solo dopo un po')
		local function onBridge()
			local list = G.targets(u.team, center, L / 2 + W)
			for i = 1, #list do
				local rel = G.pos(list[i].u) - a
				local along = rel:Dot(dir)
				if along > -1 and along < L + 1 and math.abs(rel:Dot(side)) < W / 2 + 1.5 then
					return true
				end
			end
			return false
		end
		local fallen = false
		local function collapse()
			fallen = true
			S.say(center + UP * 5, "CRAC...", Color3.fromRGB(255, 220, 120), 1)
			for i = 0, 2 do
				S.warn(S.ground(a:Lerp(b, (i + 0.5) / 3)), W * 0.8, 0.8, WATER)
			end
			-- le assi tremano
			S.anim(0.8, function(t)
				for i = 1, n do
					local pl = planks[i].part
					if pl.Parent then
						local j = math.sin(t * 60 + i) * 0.25 * t
						pl.CFrame = planks[i].cf * CFrame.Angles(j * 0.3, 0, j * 0.4) + UP * j
					end
				end
			end, function()
				if not S.alive(rec) then
					return
				end
				local water = S.part({ size = Vector3.new(W + 3, 0.4, L + 2), cf = S.face(center + UP * 0.25, dir), color = WATER, mat = "Glass", transp = 0.35, life = 3.2 })
				S.fade(water, 3)
				S.fx("pit", { pos = center, r = L / 2 })
				S.fx("geyser", { pos = center, r = W, c = WATER })
				S.show("label", center + UP * 5, { tx = "SPLASH!", c = WATER })
				S.show("props", center, { c = wood, n = 10, mode = "cube" })
				S.shake(center, 1.5)
				S.line(u, a, b, W / 2 + 0.5, 12 * k, { fx = item.fx, slow = 2.5, knock = 15, bag = rec })
				for i = 1, n do
					local pl = planks[i].part
					if pl.Parent then
						pl.CanCollide = false
						local from = pl.Position
						local to = S.ground(from + side * (math.random() * 2 - 1) * W) + UP * 0.3
						S.fly(pl, from, to, 0.5 + i * 0.03, 2, function()
							S.fade(pl, 1.5)
						end, 0.5)
					end
				end
				for i = 1, #extra do
					S.fade(extra[i], 1)
				end
			end)
		end
		S.loop(function(dt, t)
			if not S.alive(rec) or fallen then
				return false
			end
			if t > 1.3 and (onBridge() or t > 6.5) then
				collapse()
				return false
			end
			return true
		end, 8)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 10
			rec.expires = G.now() + 10
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 6), dir)
		end,
	}
end
