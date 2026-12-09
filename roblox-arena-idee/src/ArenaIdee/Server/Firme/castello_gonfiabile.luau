-- CASTELLO GONFIABILE (stella D, cosa dal cielo): cade e respinge come sempre. Appena atterra, sotto
-- il nemico piu' vicino si accende un cerchio rosa: li' si gonfia di colpo un materassone con quattro
-- torrette. Chi ci sta sopra rimbalza tre volte sempre piu' in alto ("BOING!"), poi il gonfiabile si
-- sgonfia con un lungo "PFFFFF..." e chi era in aria ricade di sedere ("SBAM!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 200)

	local function bounce(rec, unit)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or Color3.fromRGB(255, 230, 80)
		local c3 = item.colors[3] or Color3.fromRGB(110, 200, 255)
		local src = unit or u
		local t = G.nearestEnemy(u.team, G.pos(src), 40)
		if not t then
			return
		end
		local pos = S.ground(G.pos(t))
		local W = 12
		S.warn(pos, W * 0.6, 0.8, c1)
		S.say(pos + UP * 3, "SI GONFIA!", c1, 0.8)
		local mat = S.part({ size = Vector3.new(W, 0.2, W), cf = CFrame.new(pos), color = c1, mat = "Fabric", life = 4.4 })
		local towers = {}
		for i = 1, 4 do
			local a = (i / 4) * math.pi * 2 + math.pi / 4
			local off = Vector3.new(math.cos(a), 0, math.sin(a)) * (W * 0.62)
			towers[i] = { part = S.part({ shape = "Ball", size = Vector3.new(2.6, 0.2, 2.6), cf = CFrame.new(pos + off), color = (i % 2 == 0) and c2 or c3, mat = "Fabric", life = 4.4 }), off = off }
		end
		local height = 0
		local function shape(h, wob)
			if mat.Parent then
				mat.Size = Vector3.new(W + wob, math.max(0.2, h), W - wob)
				mat.CFrame = CFrame.new(pos + UP * (h / 2))
			end
			for i = 1, #towers do
				local tw = towers[i]
				if tw.part.Parent then
					tw.part.Size = Vector3.new(2.6, math.max(0.2, h * 2.2), 2.6)
					tw.part.CFrame = CFrame.new(pos + tw.off + UP * h * 1.1)
				end
			end
		end
		-- si gonfia
		S.seq({
			{ 0.6, function()
				S.anim(0.35, function(a)
					height = 2.5 * S.ease.back(a)
					shape(height, 0)
				end)
			end },
		})
		for j = 1, 3 do
			S.seq({
				{ 0.8 + (j - 1) * 0.8, function()
					if not (u.alive and S.alive(rec)) then
						return
					end
					S.anim(0.3, function(a)
						shape(height, math.sin(a * math.pi) * 1.5)
					end)
					local n, list = S.hit(u, pos, W * 0.6, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						G.knock(list[i].u, UP * (45 + j * 15) + Vector3.new(math.random(-8, 8), 0, math.random(-8, 8)))
					end
					S.show("label", pos + UP * (5 + j), { tx = "BOING!", c = (j == 2) and c2 or c1, size = 0.5 + j * 0.15 })
				end },
			})
		end
		-- si sgonfia e chi era sopra ricade
		S.seq({
			{ 3.1, function()
				S.say(pos + UP * 4, "PFFFFF...", c1, 1)
				S.show("smoke", pos + UP * 2, { c = Color3.new(1, 1, 1), n = 5 })
				S.warn(pos, W * 0.6, 0.6, c1)
				S.anim(0.6, function(a)
					shape(height * (1 - a), math.sin(a * 30) * 1.2 * (1 - a))
				end)
			end },
			{ 3.7, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				local n = S.hit(u, pos, W * 0.6, 7 * k, { knock = 20, slow = 1, fx = item.fx, bag = rec })
				if n > 0 then
					S.show("label", pos + UP * 4, { tx = "SBAM!", c = c3 })
				end
				if mat.Parent then
					S.fade(mat, 0.5)
				end
				for i = 1, #towers do
					if towers[i].part.Parent then
						S.fade(towers[i].part, 0.5)
					end
				end
			end },
		})
	end

	return {
		onLand = function(rec, unit)
			S.seq({
				{ 0.3, function()
					bounce(rec, unit)
				end },
			})
		end,
	}
end
