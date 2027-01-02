-- LIBRO (stella E, lancio): il libro vola verso il nemico aprendosi e sfogliandosi ("FRRRT"). Sopra di lui
-- resta sospeso a pagine spalancate e i fogli si staccano uno a uno: girano attorno al cerchio d'avviso come
-- uno sciame di carta e tagliuzzano chi c'e' dentro ("ZIP!"). Poi il libro si richiude di scatto calando
-- dall'alto: "SBAM!" e chi e' sotto resta stordito con le stelline in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 240, 225)
	local INK = Color3.fromRGB(40, 40, 60)

	local function throw(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 200, 60))
		local cover = item.colors[1] or Color3.fromRGB(130, 30, 30)
		local e = G.nearestEnemy(u.team, S.aim(u, rec.ps.aim, 50), 16) or S.enemy(u, 40)
		local at = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
		local R = math.clamp(4 * (item.size or 1), 3.5, 7)
		local W = math.clamp(2.4 * (item.size or 1), 2, 4)
		local face = G.flatDir(G.pos(u), at)
		local hover = at + UP * 7
		local pos = G.pos(u) + UP * 2
		local open = 0.2
		-- due copertine incernierate sul dorso (aperte di "open" radianti)
		local left = S.part({ size = Vector3.new(W, 0.25, W * 1.3), color = cover, life = 3.6 })
		local right = S.part({ size = Vector3.new(W, 0.25, W * 1.3), color = cover, life = 3.6 })
		local function place()
			if not left.Parent then
				return
			end
			local base = S.face(pos, face)
			left.CFrame = base * CFrame.Angles(0, 0, open) * CFrame.new(-W / 2, 0, 0)
			right.CFrame = base * CFrame.Angles(0, 0, -open) * CFrame.new(W / 2, 0, 0)
		end
		place()
		S.say(u.model, "FRRRT", PAPER, 0.6)
		S.warn(at, R, 0.9, c)
		local from = pos
		S.anim(0.6, function(a)
			pos = from:Lerp(hover, a) + UP * (5 * 4 * a * (1 - a))
			open = 0.2 + 1.1 * a
			place()
		end)
		-- i fogli: si staccano e girano attorno al cerchio
		local pages = {}
		S.seq({
			{ 0.6, function()
				for i = 1, 6 do
					pages[i] = S.part({ size = Vector3.new(1.2, 0.05, 1.6), cf = CFrame.new(hover), color = PAPER, life = 2.2 })
				end
				S.show("label", hover + UP * 2, { tx = "FRRRT!", c = PAPER, size = 0.6 })
			end },
		})
		S.loop(function(dt, t)
			if t < 0.6 then
				return true
			end
			if t > 2.2 or not S.alive(rec) then
				for i = 1, #pages do
					S.remove(pages[i])
				end
				return false
			end
			local tt = t - 0.6
			for i = 1, #pages do
				local pg = pages[i]
				if pg.Parent then
					local a = tt * 5 + i * math.pi / 3
					local r = math.min(R, tt * 8)
					pg.CFrame = CFrame.new(at + Vector3.new(math.cos(a) * r, 1.5 + math.sin(tt * 6 + i) * 1.2, math.sin(a) * r)) * CFrame.Angles(a, a * 0.7, 0.4)
				end
			end
			return true
		end, 3)
		-- tre tagli di carta
		for i = 1, 3 do
			S.seq({ { 1.0 + i * 0.3, function()
				if u.alive and S.alive(rec) then
					local n = S.hit(u, at, R, 2 * k, { knock = 2, fx = item.fx, bag = rec })
					if n > 0 then
						S.show("label", at + UP * (3 + i), { tx = "ZIP!", c = INK, size = 0.5 })
					end
				end
			end } })
		end
		-- SBAM: il libro cala e si richiude sulla testa
		S.seq({
			{ 1.9, function()
				S.warn(at, R * 0.7, 0.6, c)
				S.say(hover + UP * 3, "...", INK, 0.6)
			end },
			{ 2.3, function()
				S.anim(0.2, function(a)
					pos = hover:Lerp(at + UP * 4, a)
					open = 1.3 * (1 - a)
					place()
				end)
			end },
			{ 2.5, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("label", at + UP * 6, { tx = "SBAM!", c = cover })
				S.shake(at, 0.8)
				S.fx("pop", { pos = at + UP * 4, r = 3, c = PAPER })
				local _, list = S.hit(u, at, R * 0.7, 10 * k, { knock = 6, stun = 1.2, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "*", c = Color3.fromRGB(255, 230, 80), mode = "spin", n = 4, dur = 1.2 })
				end
				S.fade(left, 0.8)
				S.fade(right, 0.8)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			S.seq({ { 0.2, function()
				throw(rec)
			end } })
		end,
	}
end
