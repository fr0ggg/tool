-- PIANETA TERRA (stella D): invece di cadere dal cielo, una piccola Terra con la sua nuvola ti gira
-- attorno come una luna. Ogni due secondi sceglie un nemico vicino: sopra di lui "!" e un cerchio azzurro,
-- poi la Terra si stacca dall'orbita e lo tocca: da un lato arriva un'ondata d'acqua, dall'altro una
-- tempesta di sabbia, che si scontrano su di lui ("SPLASH!" e sabbia). Torna in orbita. Finale: cresce,
-- sale sopra di te e piomba sull'ultimo nemico con un terremoto (cerchio grande).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 140, 255)
	local SAND = Color3.fromRGB(230, 195, 120)

	local function wave(color, from, to, mat)
		local p = S.part({ size = Vector3.new(1.4, 3.2, 5), color = color, mat = mat, transp = 0.3, life = 0.9 })
		S.anim(0.3, function(a)
			if p.Parent then
				local q = from:Lerp(to, a)
				p.CFrame = CFrame.lookAt(q, to + (to - from) * 0.1)
			end
		end, function()
			S.fade(p, 0.4)
		end)
	end

	local function orbit(rec)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local earth = S.model(item, { height = 2.4 })
		S.remove(earth, 9.5)
		local cloud = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = Color3.new(1, 1, 1), transp = 0.75, life = 9 })
		local state, sFrom, sTo, sT0 = "orbit", nil, nil, 0
		local nextAtk, hits, lastAt = 1.2, 0, nil
		local function orbitPos(t)
			local a = t * 2.2
			return G.pos(u) + UP * 2.5 + Vector3.new(math.cos(a), 0, math.sin(a)) * 6
		end
		local function strike(at)
			local side = Vector3.new(-S.dir(u).Z, 0, S.dir(u).X)
			wave(WATER, at + side * 7 + UP * 1.6, at + UP * 1.6, "Glass")
			wave(SAND, at - side * 7 + UP * 1.6, at + UP * 1.6, "Sand")
			G.after(0.3, function()
				if u.alive and S.alive(rec) then
					S.fx("geyser", { pos = at, r = 4, c = WATER })
					S.show("smoke", at + UP, { c = SAND, n = 8 })
					S.show("label", at + UP * 4, { tx = "SPLASH!", c = WATER })
					S.hit(u, at, 4.5, 7 * k, { knock = 25, fx = item.fx, bag = rec })
				end
			end, "terra colpisce")
		end
		S.loop(function(dt, t)
			if not (earth.Parent and u.alive and S.alive(rec)) then
				S.remove(earth)
				S.remove(cloud)
				return false
			end
			local p
			if state == "orbit" then
				p = orbitPos(t)
				if t >= nextAtk and hits < 3 then
					local e = G.nearestEnemy(u.team, G.pos(u), 24)
					nextAtk = t + 2.2
					if e then
						hits = hits + 1
						lastAt = S.ground(G.pos(e))
						S.warn(lastAt, 4.5, 0.7, WATER)
						S.say(lastAt + UP * 4, "!", Color3.fromRGB(255, 240, 80), 0.7)
						state, sFrom, sTo, sT0 = "aim", p, lastAt, t
					end
				end
			elseif state == "aim" then
				-- vibra in orbita per 0,4 s, poi si lancia (arriva a 0,7 s: fine dell'avviso)
				p = orbitPos(t) + Vector3.new(0, math.sin(t * 60) * 0.2, 0)
				if t - sT0 >= 0.4 then
					state, sFrom, sT0 = "go", p, t
				end
			elseif state == "go" then
				local a = math.min(1, (t - sT0) / 0.3)
				p = sFrom:Lerp(sTo + UP * 2, a)
				if a >= 1 then
					strike(sTo)
					state, sT0 = "back", t
				end
			elseif state == "back" then
				local a = math.min(1, (t - sT0) / 0.4)
				p = (sTo + UP * 2):Lerp(orbitPos(t), a)
				if a >= 1 then
					state = "orbit"
				end
			end
			if t > 7 then
				return false
			end
			S.place(earth, CFrame.new(p) * CFrame.Angles(0.4, t * 3, 0))
			cloud.CFrame = CFrame.new(p + UP * 1.2) * CFrame.Angles(0, -t * 2, 0)
			return true
		end, 8)
		-- finale: cresce, sale e piomba sull'ultimo bersaglio
		G.after(7.1, function()
			if not (earth.Parent and u.alive and S.alive(rec)) then
				S.remove(earth)
				S.remove(cloud)
				return
			end
			local at = lastAt or S.front(u, 10)
			local e = G.nearestEnemy(u.team, at, 12)
			if e then
				at = S.ground(G.pos(e))
			end
			S.remove(cloud)
			S.say(earth, "TUTTO IL MONDO!", WATER, 1)
			S.grow(earth, 1, 2.2, 0.5)
			S.warn(at, 7, 1.0, WATER)
			S.fly(earth, S.cf(earth).Position, at, 1.0, 14, function()
				if u.alive and S.alive(rec) then
					S.fx("quake", { pos = at, r = 9, big = true })
					S.fx("geyser", { pos = at, r = 6, c = WATER })
					S.hit(u, at, 7, 10 * k, { knock = 45, stun = 0.6, fx = item.fx, bag = rec })
				end
				S.fade(earth, 0.5)
			end)
		end, "terra finale")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9
			rec.expires = G.now() + 9
			orbit(rec)
		end,
	}
end
