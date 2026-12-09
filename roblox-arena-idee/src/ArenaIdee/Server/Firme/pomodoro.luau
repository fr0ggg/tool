-- POMODORO (stella C): davanti a te spunta dal terreno una piantina di pomodori legata al suo
-- paletto, con tre pomodorini verdi. Sopra compare la barra "MATURAZIONE": i pomodori si gonfiano e
-- diventano rossi ("MATURI!"). Poi la pianta si piega all'indietro come una catapulta e li tira uno
-- alla volta sui nemici (cerchio d'avviso per ognuno): "SPLAT!", chi e' preso diventa rosso e non vede
-- piu' dove va. L'ultimo e' grosso e marcio: scoppia in una nuvola verde puzzolente. Poi la pianta appassisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 35, 30)
	local GREEN = Color3.fromRGB(70, 170, 50)
	local UNRIPE = Color3.fromRGB(140, 200, 70)
	local WOOD = Color3.fromRGB(150, 110, 60)
	local ROTTEN = Color3.fromRGB(120, 90, 40)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local red = G.fxColor(item.fx, item.colors[1] or RED)
			local leaf = item.colors[2] or GREEN
			dir = dir or S.dir(u)
			local base = S.ground(G.pos(u) + dir * 4)
			local sz = math.clamp(item.size or 1, 0.7, 2)
			local H = 5 * sz

			-- la piantina: paletto, fusto, due foglie, tre pomodori
			local stake = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.35, 0.35), color = WOOD, mat = "Wood", life = 8 })
			local stem = S.part({ shape = "Cylinder", size = Vector3.new(H * 0.9, 0.25, 0.25), color = leaf, life = 8 })
			local leaves = {}
			for i = 1, 2 do
				leaves[i] = S.part({ size = Vector3.new(1.6 * sz, 0.12, 0.8 * sz), color = leaf, life = 8 })
			end
			local toms = {}
			local slots = { Vector3.new(0.8, 0.75, 0), Vector3.new(-0.8, 0.55, 0), Vector3.new(0, 0.9, 0.5) }
			for i = 1, 3 do
				toms[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = UNRIPE, mat = "Glass", life = 8 }), on = true, slot = slots[i] }
			end
			local grow, ripe, tilt = 0, 0, 0
			local alive = true
			S.loop(function(dt, t)
				if not (alive and S.alive(rec) and stake.Parent) then
					return false
				end
				local h = H * grow
				local pivot = S.face(base, dir) * CFrame.Angles(tilt + math.sin(t * 3) * 0.04, 0, 0)
				stake.Size = Vector3.new(math.max(0.05, h), 0.35, 0.35)
				stake.CFrame = pivot * CFrame.new(0, h / 2, 0.3) * FLAT
				stem.Size = Vector3.new(math.max(0.05, h * 0.9), 0.25, 0.25)
				stem.CFrame = pivot * CFrame.new(0, h * 0.45, 0) * FLAT
				for i = 1, 2 do
					local side = (i == 1) and 1 or -1
					leaves[i].CFrame = pivot * CFrame.new(side * 0.7 * sz * grow, h * (0.35 + i * 0.15), 0) * CFrame.Angles(0, 0, side * (0.3 + math.sin(t * 4 + i) * 0.15))
				end
				for i = 1, 3 do
					local tm = toms[i]
					if tm.on then
						local d = (0.5 + ripe * ((i == 3) and 1.3 or 0.7)) * sz
						tm.p.Size = Vector3.new(d, d, d)
						tm.p.Color = UNRIPE:Lerp((i == 3) and ROTTEN or red, ripe)
						tm.p.CFrame = pivot * CFrame.new(tm.slot.X * sz, h * tm.slot.Y, tm.slot.Z * sz)
					end
				end
				return true
			end, 8)

			S.anim(0.6, function(a)
				grow = S.ease.back(a)
			end)
			S.show("smoke", base, { c = Color3.fromRGB(120, 85, 50), n = 6, r = 1.5 })
			S.say(base + UP * 3, "CRESCI!", leaf, 0.8)

			local function throw(i)
				local tm = toms[i]
				if not (S.alive(rec) and u.alive and tm.p.Parent) then
					return
				end
				local big = i == 3
				local e = S.enemy(u, 35)
				local land = e and S.ground(G.pos(e)) or S.ground(base + dir * (10 + i * 4))
				local r = big and 5 or 3.2
				S.warn(land, r, 0.75, big and ROTTEN or red)
				-- la pianta si piega indietro e scatta in avanti
				S.anim(0.45, function(a)
					tilt = 0.7 * S.ease.out(a)
				end, function()
					S.anim(0.15, function(a)
						tilt = 0.7 - 1.1 * a
					end, function()
						tm.on = false
						S.fly(tm.p, tm.p.Position, land + UP * 0.6, 0.3, 7, function()
							S.remove(tm.p)
							local splat = S.part({ shape = "Cylinder", size = Vector3.new(0.15, r * 1.6, r * 1.6), color = big and ROTTEN or red, mat = "Glass",
								cf = CFrame.new(land + UP * 0.08) * FLAT, life = 2.5 })
							S.fade(splat, 2.4)
							S.show("label", land + UP * 2, { tx = big and "SPLOTCH!" or "SPLAT!", c = big and ROTTEN or red, size = big and 1.3 or 1 })
							S.show("props", land, { mode = "ball", c = big and ROTTEN or red, n = big and 12 or 7, r = r + 2, size = 0.4 })
							if big then
								S.show("smoke", land, { c = Color3.fromRGB(150, 190, 60), c2 = ROTTEN, n = 12, r = 4 })
								S.show("glyphs", land, { tx = "~", c = Color3.fromRGB(150, 190, 60), n = 8 })
							end
							if not u.alive then
								return
							end
							local _, list = S.hit(u, land + UP * 1.5, r, (big and 9 or 5) * k, { knock = big and 30 or 12, slow = big and 2 or 1, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								local t = list[j].u
								-- accecato: tutto rosso, cammina a caso
								S.status(t, "confuse", big and 1.8 or 1.1, 1, u)
								S.show("tint", t, { c = big and ROTTEN or red, dur = big and 2 or 1.3 })
							end
						end, 2)
						S.anim(0.3, function(a)
							tilt = -0.4 * (1 - a)
						end)
					end)
				end)
			end

			S.seq({
				{ 0.6, function()
					if S.alive(rec) then
						S.show("meter", base + UP * H, { tx = "MATURAZIONE", c = red, c2 = leaf, dur = 1.3 })
						S.anim(1.3, function(a)
							ripe = a
						end)
					end
				end },
				{ 2.0, function()
					if S.alive(rec) and stake.Parent then
						S.say(base + UP * (H + 1), "MATURI!", red, 0.9)
						throw(1)
					end
				end },
				{ 3.0, function()
					throw(2)
				end },
				{ 4.1, function()
					if S.alive(rec) and stake.Parent then
						S.say(base + UP * (H + 1), "QUESTO E' MARCIO...", ROTTEN, 1)
					end
					throw(3)
				end },
				{ 5.6, function()
					-- la pianta appassisce e si accascia
					if not stake.Parent then
						return
					end
					S.anim(0.8, function(a)
						tilt = -1.2 * S.ease.out(a)
						grow = 1 - 0.4 * a
					end, function()
						alive = false
						S.fade(stake, 0.5)
						S.fade(stem, 0.5)
						for i = 1, 2 do
							S.fade(leaves[i], 0.5)
						end
						for i = 1, 3 do
							if toms[i].on and toms[i].p.Parent then
								S.fade(toms[i].p, 0.5)
							end
						end
					end)
				end },
			})
		end,
	}
end
