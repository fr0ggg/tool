-- PESCE (stella D, arma): gli schiaffi di pesce normali restano. Al primo colpo e poi ogni 7 il pesce
-- ti sguscia di mano e nuota nell'aria come in un acquario invisibile, con le bollicine ("BLUB!").
-- Intanto dal cielo scende una lenza con l'amo sopra il nemico piu' vicino (cerchio azzurro: l'avviso).
-- "ABBOCCATO!": l'amo strappa il nemico in alto; il pesce gli plana addosso e lo ributta giu' con uno
-- schiaffo di coda "SPLAF!", poi torna in mano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 200, 255)
	local LINE = Color3.fromRGB(235, 235, 235)

	local function fishing(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local e = S.enemy(u, 30)
		if not e then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local spot = S.ground(G.pos(e))
		local r = 3.5 * math.clamp(item.size or 1, 0.8, 1.5)
		-- il pesce nuota a spirale verso l'alto sopra il bersaglio
		local fish = S.model(item, { height = 2.2 })
		S.remove(fish, 2.6)
		local p0 = G.pos(u) + UP * 2
		local top = spot + UP * 7
		S.say(fish, "BLUB!", c, 0.7)
		S.show("props", p0, { c = c, n = 6, mode = "ball", size = 0.3 })
		S.anim(0.9, function(a)
			if fish.Parent then
				local q = p0:Lerp(top, a) + Vector3.new(math.cos(a * 9) * 2, math.sin(a * 6) * 1.2, math.sin(a * 9) * 2)
				S.place(fish, CFrame.lookAt(q, q + Vector3.new(-math.sin(a * 9), 0.2, math.cos(a * 9))) * CFrame.Angles(0, 0, math.sin(a * 30) * 0.4))
			end
		end)
		-- lenza e amo che scendono (avviso 0,9 s)
		local line = S.part({ size = Vector3.new(0.08, 1, 0.08), color = LINE, neon = true, life = 2 })
		local hook = S.part({ size = Vector3.new(0.3, 1.2, 0.3), color = Color3.fromRGB(160, 160, 170), mat = "Metal", life = 2 })
		S.warn(spot, r, 0.9, c)
		S.say(spot + UP * 3, "ABBOCCA...", c, 0.8)
		local sky = spot + UP * 30
		local function hang(y)
			local tip = spot + UP * y
			if line.Parent then
				line.Size = Vector3.new(0.08, (sky - tip).Magnitude, 0.08)
				line.CFrame = CFrame.new((sky + tip) / 2)
				hook.CFrame = CFrame.new(tip) * CFrame.Angles(0, 0, 0.3)
			end
		end
		S.anim(0.9, function(a)
			hang(26 - 24 * S.ease.out(a))
		end, function()
			if not u.alive then
				return
			end
			-- strappo verso l'alto
			S.show("label", spot + UP * 5, { tx = "ABBOCCATO!", c = c })
			S.hit(u, spot, r, 7 * k, { knock = 5, up = 75, fx = item.fx, bag = w })
			S.anim(0.4, function(a)
				hang(2 + 14 * a)
			end, function()
				S.remove(line)
				S.remove(hook)
			end)
			-- il pesce prende la mira (secondo avviso) e scende di coda
			S.warn(spot, r + 1, 0.6, c)
			S.seq({
				{ 0.6, function()
					if not (u.alive and fish.Parent) then
						return
					end
					local from = S.cf(fish).Position
					S.fly(fish, from, spot + UP * 0.8, 0.2, 0, function()
						S.show("label", spot + UP * 4, { tx = "SPLAF!", c = Color3.new(1, 1, 1) })
						S.fx("geyser", { pos = spot, r = r, c = c })
						S.hit(u, spot, r + 1, 5 * k, { knock = 40, stun = 0.4, fx = item.fx, bag = w })
						if u.alive then
							S.fly(fish, spot + UP, G.pos(u) + UP * 2, 0.4, 4, function()
								S.remove(fish)
							end, 2)
						end
					end, 1)
				end },
			})
		end)
		item.ready = G.now() + 1.8
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 7 ~= 1 then
				return false
			end
			return fishing(ps, item, w)
		end,
	}
end
