-- BALLARE (stella E, forza): il vortice di musica resta. In piu', al primo uso e poi ogni quattro, sotto il
-- nemico si accende una pista di quattro mattonelle colorate e parte il ritmo "UN, DUE, TRE...".
-- A ogni battito la mattonella successiva lampeggia e chi e' sulla pista viene sballottato a tempo verso
-- di lei (un passo di danza forzato); al quarto battito la pista intera s'illumina: "TUTTI IN ARIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TILE = { Color3.fromRGB(255, 80, 180), Color3.fromRGB(80, 200, 255), Color3.fromRGB(255, 220, 60), Color3.fromRGB(120, 255, 120) }
	local WORDS = { "UN!", "DUE!", "TRE!" }

	local function dance(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.busy = true
		local k = S.mul(item)
		local pink = G.fxColor(item.fx, item.colors[2] or TILE[1])
		local e = S.enemy(u, 24)
		local center = e and S.ground(G.pos(e)) or S.front(u, 9, ps.aim)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		-- le quattro mattonelle in giro (orario); quella accesa e' la prossima meta del passo
		local offs = { -d - side, -d + side, d + side, d - side }
		local tiles = {}
		for i = 1, 4 do
			local p = center + offs[i] * 2.6
			tiles[i] = { pos = p, part = S.part({ size = Vector3.new(4.8, 0.3, 4.8), cf = CFrame.lookAt(p + UP * 0.15, p + UP * 0.15 + d), color = TILE[i], neon = true, transp = (i == 2) and 0 or 0.55, life = 3.4 }) }
		end
		S.say(u.model, "MUSICA!", pink, 0.8)
		S.show("glyphs", center + UP * 3, { tx = "♪♫", c = pink, n = 8, mode = "swirl", dur = 2.4 })
		S.warn(center, 6, 0.6, pink)
		local function beat(i)
			if not (u.alive and tiles[1].part.Parent) then
				return
			end
			local nx = tiles[(i % 4) + 1]
			for j = 1, 4 do
				tiles[j].part.Transparency = (j == ((i + 1) % 4) + 1) and 0 or 0.55
			end
			S.show("label", center + UP * 5, { tx = WORDS[i], c = TILE[i] })
			local list = S.targets(u.team, center, 6)
			for j = 1, #list do
				local v = list[j].u
				local to = G.flatDir(G.pos(v), nx.pos)
				S.hitOne(u, v, 2 * k, { knock = 0, fx = item.fx, bag = w })
				if v.alive then
					G.knock(v, to * 30 + UP * 14)
				end
			end
			if i == 3 then
				-- avviso del gran finale: tutta la pista lampeggia
				S.warn(center, 6.5, 0.55, pink)
			end
		end
		S.seq({
			{ 0.6, function() beat(1) end },
			{ 1.1, function() beat(2) end },
			{ 1.6, function() beat(3) end },
			{ 2.15, function()
				w.busy = false
				if not u.alive then
					return
				end
				for j = 1, 4 do
					if tiles[j].part.Parent then
						tiles[j].part.Transparency = 0
						S.fade(tiles[j].part, 0.8)
					end
				end
				S.show("label", center + UP * 5, { tx = "TUTTI IN ARIA!", c = pink })
				S.show("confetti", center + UP * 2, { c = pink, n = 20 })
				S.hit(u, center, 6.5, 5 * k, { knock = 10, up = 60, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		onUse = function(ps, item, w)
			if not (w and ps and ps.unit) then
				return
			end
			if (w.n or 0) % 4 == 1 and not w.busy then
				dance(ps, item, w)
			end
		end,
	}
end
