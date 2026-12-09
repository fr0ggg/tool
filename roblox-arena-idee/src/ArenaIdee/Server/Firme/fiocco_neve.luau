-- FIOCCO DI NEVE (stella E, arma): le stelline normali restano. A ogni colpo parte anche un fiocco a sei punte
-- che gira come una trottola e, se arriva sul nemico, gli resta attaccato addosso ("TIC!"). Al terzo fiocco
-- attaccato i tre si sciolgono ai suoi piedi: "CRIC..." e un cerchio azzurro, poi "CRAC!": un blocco di
-- ghiaccio a forma di fiocco gli congela i piedi per un attimo. Poi il ghiaccio si scioglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local SNOW = Color3.fromRGB(245, 250, 255)

	local function flake(c, life)
		local bars = {}
		for i = 1, 3 do
			bars[i] = S.part({ size = Vector3.new(0.14, 0.14, 1.6), color = c, neon = true, life = life })
		end
		return bars
	end

	local function put(bars, cf)
		for i = 1, #bars do
			if bars[i].Parent then
				bars[i].CFrame = cf * CFrame.Angles(0, i * math.pi / 3, 0)
			end
		end
	end

	local function clear(bars)
		for i = 1, #bars do
			S.remove(bars[i])
		end
	end

	local function freeze(ps, item, w, t, stuck)
		local u = ps.unit
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or ICE)
		local lock = S.ground(G.pos(t))
		S.warn(lock, 3, 0.6, c)
		S.show("label", t, { tx = "CRIC...", c = c, size = 0.8 })
		G.after(0.6, function()
			for i = 1, #stuck do
				clear(stuck[i])
			end
			w.ff[t] = nil
			if not (u and u.alive) then
				return
			end
			-- il blocco a forma di fiocco: un disco e sei punte di ghiaccio
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 3.2, 3.2), color = c, mat = "Glass", transp = 0.3, life = 2,
				cf = CFrame.new(lock + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
			S.fade(disc, 2)
			for i = 1, 6 do
				local spoke = S.part({ size = Vector3.new(0.5, 0.9, 2.2), color = SNOW, mat = "Ice", transp = 0.2, life = 2,
					cf = CFrame.new(lock + UP * 0.45) * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0, -2.4) })
				S.fade(spoke, 2)
			end
			S.show("label", lock + UP * 4, { tx = "CRAC!", c = SNOW })
			S.hit(u, lock, 3, 8 * k, { knock = 0, freeze = 1.6, fx = item.fx, bag = w })
		end, "firma")
	end

	local function shot(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.ff = w.ff or {}
		local c = item.colors[1] or SNOW
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 12)
		local from = G.muzzle(u)
		local to = foe and (G.pos(foe) + UP * 0.5) or aim
		local bars = flake(c, 4)
		local spinA = 0
		S.anim(0.35, function(a, dt)
			spinA = spinA + dt * 25
			put(bars, CFrame.new(from + (to - from) * a) * CFrame.Angles(0, spinA, 0))
		end, function()
			if not (foe and foe.alive and u.alive and (G.pos(foe) - to).Magnitude < 4.5) then
				S.show("sparkle", to, { c = c, n = 4 })
				clear(bars)
				return
			end
			local old = w.ff[foe] or {}
			if old.frozen then
				clear(bars)
				return
			end
			-- tiene solo i fiocchi ancora attaccati
			local stuck = {}
			for i = 1, #old do
				if old[i][1].Parent then
					stuck[#stuck + 1] = old[i]
				end
			end
			w.ff[foe] = stuck
			stuck[#stuck + 1] = bars
			local idx = #stuck
			S.say(G.pos(foe) + UP * 3, "TIC!", c, 0.4)
			-- resta attaccato addosso e gira piano
			S.loop(function(dt, tt)
				if not (foe.alive and bars[1].Parent) or tt > 3.6 then
					clear(bars)
					return false
				end
				local a = idx * 2.1 + tt * 2
				put(bars, CFrame.new(G.pos(foe) + Vector3.new(math.cos(a) * 1.1, 0.2 + idx * 0.5, math.sin(a) * 1.1)) * CFrame.Angles(math.rad(70), tt * 3, 0))
				return true
			end, 4)
			if idx >= 3 then
				stuck.frozen = true
				freeze(ps, item, w, foe, stuck)
			end
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w then
				shot(ps, item, w)
			end
		end,
	}
end
