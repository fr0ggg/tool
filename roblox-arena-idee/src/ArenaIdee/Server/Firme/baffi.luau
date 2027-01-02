-- BAFFI (stella F, arma): le girandole normali restano. Al primo colpo e poi ogni 3 ti arricci le punte
-- dei baffoni ("TWIRL TWIRL!"): diventano due spirali strette che girano e si caricano come molle (due
-- archi d'avviso verso il nemico). Poi "BOING!": le punte si srotolano di colpo come trombette delle
-- feste giganti, una da destra e una da sinistra, e lo pizzicano come una tenaglia. Poi si riarrotolano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 7

	local function curl(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 18)
		local t = G.nearestEnemy(u.team, aim, 8)
		if not t or (G.pos(t) - G.pos(u)).Magnitude > 18 then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(30, 25, 25))
		local dir = G.flatDir(G.pos(u), G.pos(t))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local goal = G.pos(t) + UP * 0.5
		local spot = S.ground(goal)
		local bow = math.clamp((goal - G.pos(u)).Magnitude * 0.3, 2, 5)
		-- due punte da 7 palline ciascuna
		local tips = { {}, {} }
		for s = 1, 2 do
			for j = 1, N do
				tips[s][j] = S.part({ shape = "Ball", size = Vector3.new(0.9 - j * 0.07, 0.9 - j * 0.07, 0.9 - j * 0.07), color = c, life = 1.8 })
			end
		end
		-- a = 0 arrotolata, a = 1 srotolata fino al nemico; spin fa girare le spirali
		local function draw(a, spin)
			if not (u.alive and u.root) then
				return
			end
			local face = u.root.Position + UP * 1.4 + dir * 1
			for s = 1, 2 do
				local sg = (s == 1) and 1 or -1
				local origin = face + side * sg * 0.9
				for j = 1, N do
					local f = j / N
					local ang = spin * sg + j * 0.95
					local r = 0.25 + f * 0.9
					local curled = origin + side * sg * 1.1 + (side * sg * math.cos(ang) + UP * math.sin(ang)) * r
					local open = origin:Lerp(goal, f) + side * sg * bow * math.sin(math.pi * f)
					local b = math.clamp(a * 1.7 - f * 0.7, 0, 1)
					if tips[s][j].Parent then
						tips[s][j].CFrame = CFrame.new(curled:Lerp(open, b))
					end
				end
			end
		end
		S.say(u.model, "TWIRL TWIRL!", c, 0.6)
		for s = -1, 1, 2 do
			S.warn(S.ground(G.pos(u):Lerp(goal, 0.5) + side * s * bow), 1.6, 0.6, c)
		end
		S.warn(spot, 2.8, 0.65, c)
		-- 1) carica: le spirali girano sempre piu' svelte
		S.anim(0.6, function(a)
			draw(0, a * a * 12)
		end, function()
			-- 2) BOING: si srotolano e pizzicano
			S.anim(0.18, function(a)
				draw(a, 12)
			end, function()
				S.show("label", spot + UP * 4, { tx = "BOING!", c = c })
				if u.alive then
					S.hit(u, spot, 2.8, 10 * k, { knock = 10, up = 20, stun = 0.6, fx = item.fx, bag = w })
				end
				-- 3) si riarrotolano
				S.anim(0.4, function(a)
					draw(1 - a, 12 - a * 6)
				end, function()
					for s = 1, 2 do
						for j = 1, N do
							S.remove(tips[s][j])
						end
					end
				end)
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return curl(ps, item, w)
		end,
	}
end
