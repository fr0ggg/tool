-- KEBAB (stella G, arma da mischia): le infilzate normali restano. Al primo colpo e poi ogni quarto,
-- "GIRARROSTO!": sotto il nemico si accende un cerchio di brace e ai suoi lati spuntano due forcelle di
-- ferro. Uno spiedo gigante con carne, peperone e pomodoro lo attraversa di lato e lo solleva un poco,
-- poi gira sulle braci "GIRA... GIRA..." scottandolo. Alla fine "BEN COTTO!": lo spiedo lo sputa via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(90, 90, 100)
	local EMBER = Color3.fromRGB(255, 110, 30)
	local MEAT = Color3.fromRGB(130, 70, 40)
	local PEPPER = Color3.fromRGB(70, 170, 60)
	local TOMATO = Color3.fromRGB(220, 50, 40)

	local function roast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local food = { item.colors[1] or MEAT, item.colors[2] or PEPPER, item.colors[3] or TOMATO }
		local ec = G.fxColor(item.fx, EMBER)
		local e = S.enemy(u, 35)
		if not e then
			return false
		end
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		local P = S.ground(G.pos(e))
		local side = G.flatDir(G.pos(u), P)
		side = Vector3.new(-side.Z, 0, side.X)
		local L = 9
		S.say(u.model, "GIRARROSTO!", ec, 0.7)
		S.warn(P, 3.2, 0.7, ec)
		local coals = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), color = ec, neon = true, transp = 0.4, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), life = 2.8 })
		local forks = {}
		for i = 1, 2 do
			local fp = P + side * ((i == 1) and -L / 2 or L / 2)
			forks[i] = S.part({ size = Vector3.new(0.4, 4, 0.4), color = IRON, mat = "Metal", cf = CFrame.new(fp - UP * 2), life = 2.8 })
			local f = forks[i]
			S.anim(0.3, function(a)
				if f.Parent then
					f.CFrame = CFrame.new(fp + UP * (-2 + 4 * a))
				end
			end)
		end
		-- lo spiedo: asta + tre pezzi, entra di lato e poi gira
		local rodY, slide, spinA, gone = 3.2, 0, 0, false
		local rod = S.part({ shape = "Cylinder", size = Vector3.new(L + 3, 0.35, 0.35), color = IRON, mat = "Metal", transp = 1, life = 2.8 })
		local chunks = {}
		for i = 1, 3 do
			chunks[i] = S.part({ size = Vector3.new(1.3, 1.3, 1.3), color = food[i], mat = (i == 1) and "Slate" or "SmoothPlastic", transp = 1, life = 2.8 })
		end
		S.loop(function(dt, t)
			if gone or not rod.Parent then
				return false
			end
			local c = P + UP * rodY - side * (1 - slide) * (L + 4)
			local cf = CFrame.lookAt(c, c + side) * CFrame.Angles(0, 0, spinA)
			rod.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 3 do
				chunks[i].CFrame = cf * CFrame.new(0, 0, -(i - 2) * 2.6) * CFrame.Angles(0, 0, i)
			end
			return t < 2.8
		end, 2.9)
		local caught = {}
		G.after(0.7, function()
			rod.Transparency = 0
			for i = 1, 3 do
				chunks[i].Transparency = 0
			end
			S.anim(0.2, function(a)
				slide = a
			end)
		end, "kebab")
		G.after(0.85, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 6, { tx = "INFILZATO!", c = food[3], size = 1 })
			local _, list = S.hit(u, P, 3.2, 7 * k, { knock = 0, up = 12, fx = item.fx, bag = w })
			for i = 1, #list do
				caught[#caught + 1] = list[i].u
				S.status(list[i].u, "glue", 1.1, 1, u)
			end
			S.say(P + UP * 7, "GIRA... GIRA...", ec, 0.8)
			S.anim(1, function(a)
				spinA = a * math.pi * 6
			end)
			S.show("sparkle", P + UP, { c = ec, n = 10 })
		end, "kebab")
		G.after(1.35, function()
			if not u.alive then
				return
			end
			for i = 1, #caught do
				if caught[i].alive then
					S.hitOne(u, caught[i], 3 * k, { knock = 0, burn = 1.5, fx = item.fx, bag = w })
				end
			end
		end, "kebab")
		G.after(1.9, function()
			gone = true
			S.fade(coals, 0.4)
			for i = 1, 2 do
				S.fade(forks[i], 0.4)
			end
			S.fly(rod, rod.Position, rod.Position + side * 14 + UP * 4, 0.4, 2)
			for i = 1, 3 do
				S.fly(chunks[i], chunks[i].Position, chunks[i].Position + side * 14 + UP * 4, 0.4, 2)
			end
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = "BEN COTTO!", c = food[1], size = 1.2 })
			S.show("smoke", P + UP * 2, { c = Color3.fromRGB(90, 80, 70), n = 6 })
			for i = 1, #caught do
				if caught[i].alive then
					S.hitOne(u, caught[i], 5 * k, { knock = 55, up = 20, fx = item.fx, bag = w })
				end
			end
		end, "kebab")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return roast(ps, item, w)
		end,
	}
end
