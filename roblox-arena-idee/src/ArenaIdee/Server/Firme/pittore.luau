-- PITTORE (stella G, shoot): gli schizzi di vernice normali restano. Al primo colpo e poi ogni tre,
-- "LEZIONE DI COLORI!": tre goccioloni (rosso, blu e giallo) volano ad arco e cadono attorno al nemico
-- in triangolo, ognuno sul suo cerchio. Le tre pozze poi scivolano verso il centro e si MESCOLANO:
-- quando si toccano viene fuori un marrone pasticciato che schizza in alto, "MARRONE!", e appiccica.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 45)
	local DEF = { Color3.fromRGB(230, 40, 40), Color3.fromRGB(40, 90, 230), Color3.fromRGB(250, 215, 40) }

	local function lesson(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local P = S.ground(G.pos(e))
		local base = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-base.Z, 0, base.X)
		local R = 5
		local spots = { P - base * R, P + base * R * 0.5 + side * R * 0.87, P + base * R * 0.5 - side * R * 0.87 }
		local pools = {}
		S.say(u.model, "LEZIONE DI COLORI!", DEF[3], 0.9)
		S.warn(P, 4.5, 1.6, MUD)
		for i = 1, 3 do
			local col = item.colors[i] or DEF[i]
			local B = S.ground(spots[i])
			S.warn(B, 3, 0.6, col)
			local drop = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = col, mat = "Glass", life = 0.9 })
			S.fly(drop, G.pos(u) + UP * 3, B + UP * 0.5, 0.6, 7, function()
				S.remove(drop)
				if not u.alive then
					return
				end
				S.fx("pop", { c = col, pos = B, r = 2.5 })
				S.say(B + UP * 2.5, "SPLOT!", col, 0.4)
				S.hit(u, B, 3, 3 * k, { knock = 10, slow = 1, fx = item.fx, bag = w })
				pools[i] = { from = B, p = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.4, 3.4), color = col, life = 1.5,
					cf = CFrame.new(B + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) }) }
			end)
		end
		S.seq({
			-- le pozze scivolano al centro
			{ 0.85, function()
				S.anim(0.7, function(a)
					for i = 1, 3 do
						local pl = pools[i]
						if pl and pl.p.Parent then
							local s = 3.4 - 1.4 * a
							pl.p.Size = Vector3.new(0.12, s, s)
							pl.p.CFrame = CFrame.new(pl.from:Lerp(P, S.ease.inOut(a)) + UP * (0.07 + i * 0.01)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
				end)
			end },
			-- si mescolano: MARRONE!
			{ 1.6, function()
				for i = 1, 3 do
					if pools[i] then
						S.remove(pools[i].p)
					end
				end
				if not u.alive then
					return
				end
				local mud = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 7, 7), color = MUD, life = 2.2,
					cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
				S.fade(mud, 2.1)
				S.show("label", P + UP * 6, { tx = "MARRONE!", c = MUD, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = MUD, n = 10, size = 0.6 })
				S.fx("geyser", { c = MUD, pos = P, r = 4 })
				S.hit(u, P, 4.5, 8 * k, { knock = 15, up = 30, slow = 2.5, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			lesson(ps, item, w)
		end,
	}
end
