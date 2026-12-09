-- AUTUNNO (stella J, forza): la raffica di foglie secche resta. Al primo colpo e poi ogni tre e' tempo di
-- VENDEMMIA: attorno al nemico piomba una tinozza di legno piena di grappoli (cerchio d'avviso) e lui ci
-- resta dentro coi piedi appiccicati. Due piedoni giganti si alzano a turno sopra di lui e pestano l'uva,
-- "PIGIA!" "PIGIA!", e alla fine la tinozza scoppia in doghe e schizzi viola: "SPLASH! SUCCO D'UVA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local GRAPE = Color3.fromRGB(110, 40, 130)
	local FOOT = Color3.fromRGB(235, 190, 160)
	local STAVES = 8

	local function vendemmia(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(230, 120, 30))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local sd = Vector3.new(-d.Z, 0, d.X)
		local R = 3.6
		local staves, grapes, feet = {}, {}, {}
		local st = { y = 16 }
		local function putTub()
			for i = 1, STAVES do
				local a = i * math.pi * 2 / STAVES
				local p = P + Vector3.new(math.cos(a) * R, 1.2 + st.y, math.sin(a) * R)
				if staves[i].Parent then
					staves[i].CFrame = CFrame.lookAt(p, P + UP * (1.2 + st.y))
				end
			end
			for i = 1, #grapes do
				local a = i * 1.9
				if grapes[i].Parent then
					grapes[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a) * 2, 0.7 + st.y + (i % 2) * 0.5, math.sin(a) * 2))
				end
			end
		end
		for i = 1, STAVES do
			staves[i] = S.part({ size = Vector3.new(2.9, 2.6, 0.4), color = item.colors[3] or WOOD, mat = "Wood", life = 3.6 })
		end
		for i = 1, 6 do
			grapes[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = item.colors[2] or GRAPE, life = 3.6 })
		end
		putTub()
		S.say(P + UP * 9, "VENDEMMIA!", c, 0.8)
		S.warn(P, R + 0.5, 0.6, c)
		S.anim(0.6, function(a)
			st.y = 16 * (1 - a * a)
			putTub()
		end, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "TONF!", c = WOOD })
			S.fx("thud", { pos = P, r = R })
			local n, list = S.hit(u, P, R + 0.5, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.6)
			end
		end)
		-- un piedone: si alza (0,55 s, e' l'avviso) e pesta
		local function pesta(i)
			if not (u.alive and staves[1].Parent) then
				return
			end
			local side = (i == 1) and -1 or 1
			local spot = P + sd * side * 0.9
			local foot = S.part({ size = Vector3.new(2.2, 1.4, 3.6), color = FOOT, life = 1.4 })
			feet[i] = foot
			S.warn(spot, 2.6, 0.55, GRAPE)
			S.anim(0.55, function(a)
				if foot.Parent then
					foot.CFrame = S.face(spot + UP * (14 - 5 * S.ease.out(a)), d)
				end
			end, function()
				S.anim(0.1, function(a)
					if foot.Parent then
						foot.CFrame = S.face(spot + UP * (9 - 7.5 * a), d)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (5 + i), { tx = "PIGIA!", c = GRAPE, size = 0.9 })
					S.fx("drop", { pos = spot, c = GRAPE })
					S.hit(u, P, R, 3 * k, { knock = 0, fx = item.fx, bag = w })
					S.fade(foot, 0.5)
				end)
			end)
		end
		S.seq({
			{ 0.65, function() pesta(1) end },
			{ 1.3, function() pesta(2) end },
			{ 1.95, function()
				if staves[1].Parent then
					S.warn(P, R + 1.5, 0.6, GRAPE)
					S.say(P + UP * 7, "TROPPO PIENA...", GRAPE, 0.6)
				end
			end },
			{ 2.55, function()
				if not (u.alive and staves[1].Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPLASH! SUCCO D'UVA!", c = GRAPE, size = 1.2 })
				S.fx("geyser", { pos = P, r = 3, c = GRAPE })
				S.show("props", P + UP * 2, { mode = "ball", c = GRAPE, n = 12, size = 0.5 })
				S.hit(u, P, R + 1.5, 7 * k, { knock = 30, up = 16, fx = item.fx, bag = w })
				for i = 1, STAVES do
					local a = i * math.pi * 2 / STAVES
					local s = staves[i]
					if s.Parent then
						S.fly(s, s.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 9) + UP * 0.5, 0.6, 4, function()
							S.fade(s, 0.4)
						end, 1)
					end
				end
				for i = 1, #grapes do
					S.fade(grapes[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			vendemmia(ps, item, w)
		end,
	}
end
