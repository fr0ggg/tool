-- TORRE (stella C, custom): la terra trema sotto i tuoi piedi e la torre sale dal terreno portandoti
-- in cima ("SU, SU, SU!"). Sulla cima si apre una botola: ne salta fuori un masso, il punto d'arrivo si
-- accende a terra sotto il nemico (l'avviso) e il masso vola giu' ad arco ("MASSO!"). Tre massi, uno
-- dopo l'altro; poi la torre ridiscende piano nel terreno e ti rimette giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(125, 120, 112)
	local DUST = Color3.fromRGB(170, 155, 130)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local stone = item.colors[1] or ROCK
			local cw = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
			if not (u and u.alive and u.root) then
				return
			end
			dir = dir or S.dir(u)
			local h = 13 * math.clamp(item.size or 1, 0.8, 1.4)
			local shots = math.clamp(2 + (item.count or 1), 3, 4)
			local life = 2.2 + shots * 1.2 + 1.4
			rec.life = life
			rec.expires = G.now() + life

			local at = S.ground(G.pos(u))
			local base = S.face(at, dir)
			local tower = S.model(item, { height = h })
			S.remove(tower, life + 1)
			S.place(tower, base - UP * h)
			local deck = S.part({ size = Vector3.new(4, 0.4, 4), color = item.colors[2] or stone, mat = "Slate", life = life + 1 })
			local door = S.lid(tower, { size = Vector3.new(2.2, 0.3, 2.2), pos = Vector3.new(0, h + 0.3, -2.4), color = Color3.fromRGB(110, 75, 45), mat = "Wood" })
			local rise = 0
			-- la piattaforma segue la cima della torre (ci stai sopra)
			S.loop(function()
				if not (S.alive(rec) and tower.Parent and deck.Parent) then
					S.remove(deck)
					S.remove(tower)
					return false
				end
				deck.CFrame = S.cf(tower) * CFrame.new(0, h + 0.2, 0)
				return true
			end, life + 0.5)

			-- 1) sale dal terreno portandoti su
			S.warn(at, 4, 0.5, stone)
			S.say(u.model, "SU, SU, SU!", Color3.new(1, 1, 1), 1)
			S.fx("quake", { pos = at, r = 8 })
			S.show("smoke", at, { c = DUST, n = 10 })
			S.ride(u, deck, life - 0.6)
			S.anim(1.2, function(a)
				rise = S.ease.out(a)
				if tower.Parent then
					S.place(tower, base - UP * h * (1 - rise) + UP * math.sin(a * 40) * 0.1 * (1 - a))
				end
			end, function()
				S.fx("thud", { pos = at, r = 5 })
				S.show("label", at + UP * (h + 6), { tx = "TORRE!", c = stone })
			end)

			-- 2) i massi dalla botola
			local function throw(i)
				if not (S.alive(rec) and u.alive and tower.Parent) then
					return
				end
				local top = S.cf(tower) * CFrame.new(0, h + 0.5, -2.4)
				local e = S.enemy(u, 70)
				local land = S.ground(at + dir * (14 + i * 5))
				if e then
					-- il masso cade dove sta il nemico: a terra, o sopra il tetto/la piattaforma su cui e' salito
					local feet = G.pos(e) - UP * 2.5
					land = S.ground(feet)
					if feet.Y - land.Y > 3 then
						land = feet
					end
				end
				door:open(0.25, 120)
				local rock = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), cf = top, color = ROCK, mat = "Slate", life = 3 })
				S.fly(rock, top.Position, top.Position + UP * 2.5, 0.3, 0)
				S.warn(land, 4.5, 1.0, cw)
				S.show("spot", land, { c = cw, r = 2, dur = 1 })
				S.say(u.model, i == shots and "ULTIMO MASSO!" or "MASSO!", stone, 0.8)
				S.seq({
					{ 0.35, function()
						door:close(0.2)
						if rock.Parent then
							S.fly(rock, top.Position + UP * 2.5, land + UP * 1.2, 0.65, 8, nil, 2)
						end
					end },
					{ 1.0, function()
						S.remove(rock)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("crater", { pos = land, r = 3.5 })
						S.shake(land, 1.5)
						S.show("props", land + UP, { mode = "ball", c = ROCK, n = 8, size = 0.6 })
						S.hit(u, land, 4.5, 9 * k, { knock = 45, fx = item.fx, bag = rec })
					end },
				})
			end
			for i = 1, shots do
				S.seq({
					{ 1.3 + (i - 1) * 1.2, function()
						throw(i)
					end },
				})
			end

			-- 3) ridiscende e ti rimette giu'
			S.seq({
				{ life - 1.6, function()
					if not tower.Parent then
						return
					end
					S.say(tower, "SI SCENDE!", Color3.new(1, 1, 1), 0.8)
					S.show("smoke", at, { c = DUST, n = 8 })
					S.anim(1.1, function(a)
						if tower.Parent then
							S.place(tower, base - UP * h * S.ease.inOut(a))
						end
					end)
				end },
				{ life - 0.4, function()
					S.unride(u)
					S.remove(tower)
					S.remove(deck)
				end },
			})
		end,
	}
end
