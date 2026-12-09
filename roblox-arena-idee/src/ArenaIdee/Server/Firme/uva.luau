-- UVA (stella E, arma): la mitraglietta di acini normale resta. Al primo colpo e poi ogni 15, "GRAPPOLO!":
-- sopra la tua mano compare un grappolo vero e gli acini partono uno dopo l'altro verso il cerchio viola
-- (l'avviso), e il grappolo si svuota a vista. L'ultimo acino e' un'uvetta rugosa che rimbalza tre volte
-- "BOING!" piu' in la' (tre cerchi). Alla fine lanci il raspo vuoto: "SPLASH!" uno schizzo di succo viola
-- che macchia il prato e rallenta chi ci sta dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRAPE = Color3.fromRGB(120, 40, 150)
	local STEM = Color3.fromRGB(110, 140, 50)
	local RAISIN = Color3.fromRGB(90, 55, 35)

	local function bunch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GRAPE)
		local col = item.colors[1] or GRAPE
		local dir = S.dir(u, ps.aim)
		local aimP = S.aim(u, ps.aim, 40)
		local at = S.ground(G.pos(u) + dir * math.clamp((aimP - G.pos(u)).Magnitude, 8, 30))
		local hand = G.pos(u) + dir * 2 + UP * 3
		item.ready = math.max(item.ready or 0, G.now() + 2.8)
		S.say(u.model, "GRAPPOLO!", GRAPE, 0.8)
		S.warn(at, 3, 0.6, c)
		-- il grappolo: un raspo e otto acini a piramide rovesciata
		local stem = S.part({ size = Vector3.new(0.25, 1.6, 0.25), cf = CFrame.new(hand + UP * 1.4), color = STEM, life = 3.2 })
		local grapes = {}
		for i = 1, 8 do
			local row = (i <= 3) and 0 or ((i <= 6) and 1 or 2)
			local a = i * 2.1
			local rad = (row == 2) and 0.2 or (0.55 - row * 0.15)
			grapes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), cf = CFrame.new(hand + Vector3.new(math.cos(a) * rad, 0.4 - row * 0.5, math.sin(a) * rad)), color = col, life = 3 })
		end
		-- gli acini partono uno alla volta (dal fondo del grappolo)
		for i = 1, 7 do
			local g = grapes[9 - i]
			S.seq({
				{ 0.1 + i * 0.07, function()
					if not (g.Parent and u.alive) then
						return
					end
					local land = at + Vector3.new(math.random(-10, 10) / 10, 0.3, math.random(-10, 10) / 10)
					S.fly(g, g.Position, land, 0.45, 1.5, function()
						S.remove(g)
						if u.alive then
							S.hit(u, at, 3, 2 * k, { knock = 3, fx = item.fx, bag = w })
							S.fx("pop", { pos = land, r = 1.2, c = GRAPE })
						end
					end)
				end },
			})
		end
		-- l'uvetta che rimbalza tre volte piu' in la'
		local raisin = grapes[1]
		local hops = { at, at + dir * 4, at + dir * 8, at + dir * 11 }
		S.seq({
			{ 0.7, function()
				if not (raisin.Parent and u.alive) then
					return
				end
				raisin.Color = RAISIN
				raisin.Material = Enum.Material.Slate
				raisin.Size = Vector3.new(0.75, 0.75, 0.75)
				for i = 2, 4 do
					S.warn(S.ground(hops[i]), 2.6, 0.6 + (i - 2) * 0.3, RAISIN)
				end
				S.fly(raisin, raisin.Position, hops[1] + UP * 0.4, 0.35, 2)
			end },
		})
		for i = 2, 4 do
			S.seq({
				{ 1.05 + (i - 2) * 0.3, function()
					if not (raisin.Parent and u.alive) then
						return
					end
					S.fly(raisin, hops[i - 1] + UP * 0.4, hops[i] + UP * 0.4, 0.28, 3 - i * 0.5, function()
						if u.alive then
							S.hit(u, S.ground(hops[i]), 2.6, 3 * k, { knock = 8, up = 6, fx = item.fx, bag = w })
							S.show("label", hops[i] + UP * 3, { tx = "BOING!", c = RAISIN, size = 0.6 })
						end
					end)
				end },
			})
		end
		-- il raspo vuoto lanciato: schizzo di succo che rallenta
		S.seq({
			{ 1.6, function()
				if not (stem.Parent and u.alive) then
					return
				end
				S.warn(at, 4.5, 0.6, c)
				S.fly(stem, stem.Position, at + UP * 0.5, 0.6, 5, nil, 2)
			end },
			{ 2.2, function()
				S.remove(stem)
				if not u.alive then
					return
				end
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 9, 9), cf = CFrame.new(at + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = GRAPE, transp = 0.35, mat = "Glass", life = 3 })
				S.show("label", at + UP * 4, { tx = "SPLASH!", c = GRAPE })
				S.show("props", at + UP, { c = GRAPE, n = 10, mode = "ball" })
				S.hit(u, at, 4.5, 4 * k, { knock = 5, slow = 2.5, fx = item.fx, bag = w })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 15 ~= 1 then
				return false
			end
			return bunch(ps, item, w)
		end,
	}
end
