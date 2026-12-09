-- DOBLONI (stella F, arma): le monete normali restano. Al primo lancio e poi ogni sei un DOBLONE GIGANTE si
-- pianta in piedi accanto al nemico: "ORO VERO?". La stagnola dorata si spella, "CRICK... CRACK...", e sotto...
-- "E' CIOCCOLATO!". Al sole si ammorbidisce e cola in una pozza appiccicosa attorno ai piedi del nemico (il
-- cerchio e' l'avviso). Poi uno sbuffo freddo, "BRRR!", la pozza si indurisce e si spacca in scaglie: "CROCK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local CHOC = Color3.fromRGB(110, 60, 30)
	local DARKC = Color3.fromRGB(70, 38, 20)
	local ICE = Color3.fromRGB(210, 240, 255)

	local function choco(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 40)
		if not foe then
			return
		end
		local k = S.mul(item)
		local gold = item.colors[1] or GOLD
		local fxc = G.fxColor(item.fx, gold)
		local spot = S.ground(G.pos(foe))
		local toFoe = G.flatDir(G.pos(u), spot)
		if toFoe.Magnitude < 0.1 then
			toFoe = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-toFoe.Z, 0, toFoe.X)
		local stand = spot + side * 4 + UP * 2.6
		local L = 3.2
		local upright = S.face(stand, toFoe) * CFrame.Angles(0, math.pi / 2, 0)
		local choc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 5, 5), color = CHOC, life = L })
		local foil = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 5.2, 5.2), color = gold, mat = "Metal", life = L })
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.5, 0.5), color = CHOC, transp = 1, life = L })
		local function setPuddle(r, col)
			puddle.Size = Vector3.new(0.15, r * 2, r * 2)
			puddle.CFrame = CFrame.new(spot + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			if col then
				puddle.Color = col
			end
		end
		-- il doblone vola e si pianta in piedi
		S.fly(choc, G.pos(u) + UP * 3, stand, 0.35, 4)
		S.fly(foil, G.pos(u) + UP * 3, stand, 0.35, 4, function()
			S.place(choc, upright)
			S.place(foil, upright)
			S.fx("thud", { pos = stand - UP * 2.6, r = 2 })
			S.say(stand + UP * 3.5, "ORO VERO?", fxc, 0.6)
		end)
		S.seq({
			{ 0.55, function()
				-- la stagnola si spella a strisce
				S.show("label", stand + UP * 4, { tx = "CRICK... CRACK...", c = gold, size = 0.8 })
				S.fade(foil, 0.4)
				for i = 1, 3 do
					local strip = S.part({ size = Vector3.new(0.1, 0.6, 3), color = gold, mat = "Metal", cf = upright, life = 1 })
					local to = stand + side * (2 + i) + UP * (1 + i) - toFoe * i
					S.fly(strip, stand, to, 0.6, 2, function()
						S.fade(strip, 0.2)
					end, 1.5)
				end
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.say(stand + UP * 3.5, "E' CIOCCOLATO!", CHOC, 0.8)
				S.warn(spot, 4, 0.7, fxc)
				puddle.Transparency = 0
				-- si ammorbidisce: si accascia e cola verso il nemico
				S.anim(0.65, function(a)
					if choc.Parent then
						choc.CFrame = upright - UP * (2.4 * a)
						choc.Size = Vector3.new(0.5 + a * 0.6, 5 * (1 - a * 0.7), 5 * (1 - a * 0.3))
					end
					setPuddle(0.3 + 3.7 * a)
				end, function()
					S.fade(choc, 0.2)
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", spot + UP * 4, { tx = "APPICCICA!", c = CHOC, size = 0.9 })
				local _, list = S.hit(u, spot, 4, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "glue", 1.2, 1, u)
				end
			end },
			{ 2.0, function()
				S.show("label", spot + UP * 5, { tx = "BRRR!", c = ICE, size = 1 })
				S.fx("poof", { c = ICE, pos = spot + UP, r = 4 })
				S.warn(spot, 4, 0.6, ICE)
				setPuddle(4, DARKC)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", spot + UP * 5, { tx = "CROCK!", c = fxc, size = 1.3 })
				S.remove(puddle)
				for i = 1, 6 do
					local ang = i * math.pi / 3
					local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
					local chip = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 1.6), color = DARKC, life = 1 })
					S.fly(chip, spot + out * 1.5 + UP * 0.3, S.ground(spot + out * 7) + UP * 0.3, 0.5, 3, function()
						S.fade(chip, 0.2)
					end, 1)
				end
				S.hit(u, spot, 4.2, 9 * k, { knock = 26, up = 10, stun = 0.4, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			choco(ps, item, w)
		end,
	}
end
