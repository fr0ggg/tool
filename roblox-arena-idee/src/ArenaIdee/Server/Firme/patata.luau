-- PATATA (stella C, bomba): "PATATA BOLLENTE!". La patata cade davanti a te fumando e comincia a
-- saltare: ogni salto ha il suo cerchio d'avviso sul nemico. Se lo prende gli si piazza sulla testa
-- ("SCOTTA! PASSALA!"), lo brucia un po' e poi salta sul nemico piu' vicino (se c'e' solo lui, torna su
-- di lui). A ogni salto si gonfia e diventa piu' rossa. All'ultimo salto parte il conto alla rovescia
-- sopra la testa di chi la tiene: 3, 2, 1... "BUM!" e chi la tiene vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(200, 150, 80)
	local HOT = Color3.fromRGB(255, 60, 20)
	local STEAM = Color3.fromRGB(240, 240, 245)
	local HOPS = 3

	local function headOf(t)
		return G.pos(t) + UP * 3.4
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local hot = G.fxColor(item.fx, HOT)
			local skin = item.colors[1] or SKIN
			dir = dir or S.dir(u)
			local base = S.ground(spot or (G.pos(u) + dir * 6))
			local potato = S.model(item, { height = 1.6 })
			S.remove(potato, 9)
			-- il bagliore rosso del calore: cresce a ogni salto
			local glow = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = hot, neon = true, transp = 0.85, life = 9 })
			local heat = 0
			local where = base + UP * 0.8
			local onHead = nil
			local flying = false
			S.loop(function(dt, t)
				if not (S.alive(rec) and potato.Parent) then
					S.remove(glow)
					return false
				end
				if onHead then
					if onHead.alive then
						where = headOf(onHead)
					else
						onHead = nil
					end
				end
				-- trema di piu' quando scotta
				local jit = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * (0.05 + heat * 0.12)
				if not flying then
					S.place(potato, CFrame.new(where + jit) * CFrame.Angles(0, t * 2, math.sin(t * 9) * 0.2))
				end
				local g = 2 + heat * 1.6 + math.sin(t * 12) * 0.3
				glow.Size = Vector3.new(g, g, g)
				glow.CFrame = CFrame.new(S.cf(potato).Position)
				glow.Transparency = 0.85 - heat * 0.3
				return true
			end, 9)
			S.fly(potato, base + UP * 14, base + UP * 0.8, 0.4, 0)
			S.say(potato, "PATATA BOLLENTE!", hot, 1.1)
			S.show("smoke", base, { c = STEAM, n = 6, r = 1.5 })

			local function nextTarget(from, last)
				local list = G.targets(u.team, from, 30)
				for i = 1, #list do
					if list[i].u ~= last then
						return list[i].u
					end
				end
				return list[1] and list[1].u
			end

			local function finale()
				if not (S.alive(rec) and potato.Parent) then
					return
				end
				-- conto alla rovescia attaccato alla patata (la segue sulla testa di chi la tiene)
				for n = 3, 1, -1 do
					G.after((3 - n) * 0.6, function()
						if S.alive(rec) and potato.Parent then
							S.say(potato, n .. "...", (n % 2 == 1) and hot or STEAM, 0.55)
							S.warn(S.ground(where), 6, 0.65, hot)
						end
					end, "patata")
				end
				pcall(function()
					S.grow(potato, 1, 1.6, 1.6)
				end)
				G.after(1.85, function()
					if not (S.alive(rec) and potato.Parent) then
						return
					end
					local p = S.ground(where)
					S.boom(u, p + UP, 6, 14 * k, { knock = 75, up = 45, fx = item.fx, bag = rec, c = hot })
					S.show("label", p + UP * 3, { tx = "BUM!", c = hot, size = 1.4 })
					S.show("props", p, { mode = "ball", c = skin, c2 = Color3.fromRGB(255, 240, 200), n = 12, r = 8, size = 0.6 })
					S.show("smoke", p, { c = STEAM, c2 = hot, n = 10, r = 4 })
					S.shake(p, 1.4)
					S.remove(potato)
					S.remove(glow)
				end, "patata")
			end

			local function hop(i, last)
				if not (S.alive(rec) and potato.Parent and u.alive) then
					return
				end
				local t = nextTarget(where, last)
				local land = t and S.ground(G.pos(t)) or S.ground(where + dir * 8)
				S.warn(land, 3.5, 0.65, hot)
				S.show("beamto", land, { from = where, c = hot, size = 0.15, dur = 0.65 })
				onHead = nil
				G.after(0.65, function()
					if not (S.alive(rec) and potato.Parent) then
						return
					end
					local from = S.cf(potato).Position
					flying = true
					S.fly(potato, from, land + UP * 3.4, 0.45, 6, function()
						flying = false
						heat = i / HOPS
						glow.Color = hot:Lerp(Color3.new(1, 1, 1), 0.1 * (HOPS - i))
						local tp = t and G.pos(t)
						local caught = tp and t.alive and Vector3.new(tp.X - land.X, 0, tp.Z - land.Z).Magnitude < 4
						if caught then
							onHead = t
							where = headOf(t)
							S.hitOne(u, t, 4 * k, { knock = 6, burn = 1, fx = item.fx, bag = rec })
							S.say(potato, (i % 2 == 1) and "SCOTTA!" or "AHIA! AHIA!", hot, 0.8)
							S.show("smoke", t, { c = STEAM, n = 5, r = 1.2 })
						else
							where = land + UP * 0.8
							S.fx("pop", { pos = land, r = 2, c = skin })
							S.say(potato, "MANCATA!", STEAM, 0.7)
						end
						if i >= HOPS then
							-- sulla testa di chi la tiene, o per terra se nessuno l'ha presa
							finale()
						else
							G.after(0.75, function()
								hop(i + 1, onHead)
							end, "patata")
						end
					end, 3)
				end, "patata")
			end
			G.after(0.6, function()
				hop(1, nil)
			end, "patata")
		end,
	}
end
