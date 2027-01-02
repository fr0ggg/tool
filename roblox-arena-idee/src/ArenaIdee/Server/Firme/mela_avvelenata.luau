-- MELA AVVELENATA (stella E, arma da lancio): i lanci normali restano. Al primo lancio e poi ogni quarto
-- la mela diventa lucidissima: brilla di verde ("CHE BELLA MELA..."), sotto il nemico si accende un cerchio
-- verde (l'avviso) e lei vola a parabola lasciando scintille. Chi la prende fa "GNAM!" e crolla
-- addormentato con le Z che girano; la mela col morso rimbalza via ridacchiando "IH IH IH!" e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 20, 35)
	local GREEN = Color3.fromRGB(110, 255, 90)
	local LEAF = Color3.fromRGB(60, 150, 50)

	local function apple(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or RED
		local glow = G.fxColor(item.fx, GREEN)
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 40)
		local land = S.ground(foe and G.pos(foe) or S.front(u, 18, ps.aim))
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		S.say(u.model, "CHE BELLA MELA...", glow, 0.8)
		-- la mela: corpo lucido, foglia e alone verde
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, mat = "Glass", life = 3.5 })
		local leaf = S.part({ size = Vector3.new(0.5, 0.08, 0.3), color = LEAF, life = 3.5 })
		local halo = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = glow, neon = true, transp = 0.75, life = 3.5 })
		local function put(p, a)
			local cf = CFrame.new(p) * CFrame.Angles(a, a * 0.6, 0)
			body.CFrame = cf
			leaf.CFrame = cf * CFrame.new(0.2, 0.75, 0) * CFrame.Angles(0, 0, 0.5)
			halo.CFrame = CFrame.new(p)
		end
		local from = u.root.Position + UP * 2
		put(from, 0)
		S.show("sparkle", from, { c = glow, n = 6 })
		S.warn(land, 3, 0.75, glow)
		S.seq({
			{ 0.15, function()
				S.anim(0.6, function(a)
					if body.Parent then
						local p = from:Lerp(land + UP, a) + UP * (9 * 4 * a * (1 - a))
						put(p, a * 8)
						halo.Size = Vector3.new(2, 2, 2) * (1 + math.sin(a * 20) * 0.15)
					end
				end)
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				local n, list = S.hit(u, land, 3, 8 * k, { knock = 8, fx = item.fx, bag = w })
				S.fx("poof", { pos = land + UP, r = 3, c = glow })
				for i = 1, math.min(#list, 3) do
					local t = list[i].u
					S.show("label", G.pos(t) + UP * 4, { tx = "GNAM!", c = c })
					S.status(t, "sleep", 2, 1, u)
					S.show("glyphs", t, { tx = "Z", c = glow, n = 4, mode = "orbit", dur = 2 })
				end
				-- il morso: un tondo chiaro sul fianco della mela
				local bite = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(245, 235, 200), life = 2 })
				-- rotola via ridacchiando, a balzi sempre piu' bassi
				local away = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
				if away.Magnitude < 0.05 then
					away = Vector3.new(1, 0, 0)
				end
				local goal = S.ground(land + away.Unit * 10)
				S.say(body, "IH IH IH!", glow, 1.2)
				S.anim(1.2, function(a)
					if body.Parent then
						local hop = math.abs(math.sin(a * math.pi * 3)) * 2.5 * (1 - a)
						local p = land:Lerp(goal, a) + UP * (0.7 + hop)
						put(p, a * 14)
						if bite.Parent then
							bite.CFrame = body.CFrame * CFrame.new(0.5, 0.2, 0)
						end
					end
				end, function()
					S.fx("poof", { pos = goal + UP, r = 2, c = glow })
					S.remove(body)
					S.remove(leaf)
					S.remove(halo)
					S.remove(bite)
				end)
				if n == 0 then
					S.show("label", land + UP * 3, { tx = "MANCATO...", c = glow, size = 0.8 })
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return apple(ps, item, w)
		end,
	}
end
