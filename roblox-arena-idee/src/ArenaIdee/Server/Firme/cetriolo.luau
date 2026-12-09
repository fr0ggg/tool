-- CETRIOLO (stella F, arma): le fette normali restano. Al primo colpo e poi ogni sei arriva la
-- MASCHERA DI BELLEZZA: due fette giganti girano attorno alla testa del nemico (cerchio verde d'avviso)
-- e gli si piazzano sugli occhi, "RELAAAX...": si addormenta un attimo tra le "zzz". Poi sopra di lui
-- compare un secchio d'acqua gelata (secondo cerchio), si rovescia: "SVEGLIA!", SPLASH, e resta rallentato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 110, 40)
	local LIGHT = Color3.fromRGB(190, 235, 150)
	local WATER = Color3.fromRGB(120, 200, 255)

	local function slice(c1, c2)
		return {
			S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.8, 1.8), color = c1, life = 2.6 }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.24, 1.45, 1.45), color = c2, life = 2.6 }),
		}
	end

	local function spa(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 40)
		if not foe then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or DARK
		local c2 = item.colors[2] or LIGHT
		local fxc = G.fxColor(item.fx, c2)
		local spot = S.ground(G.pos(foe))
		local dir = G.flatDir(G.pos(u), spot)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local sl = { slice(c1, c2), slice(c1, c2) }
		local onEyes = false
		S.warn(spot, 3, 0.7, fxc)
		S.say(spot + UP * 6, "MASCHERA!", c2, 0.7)
		S.loop(function(dt, t)
			if t > 2.4 or not foe.alive then
				for i = 1, 2 do
					S.fade(sl[i][1], 0.3)
					S.fade(sl[i][2], 0.3)
				end
				return false
			end
			local head = G.pos(foe) + UP * 1.6
			for i = 1, 2 do
				local cf
				if onEyes then
					-- sugli occhi, girate verso chi ha sparato
					cf = CFrame.lookAt(head - dir * 0.9 + side * (i == 1 and 0.5 or -0.5), head - dir * 2) * CFrame.Angles(0, math.pi / 2, 0)
				else
					local ang = t * 9 + i * math.pi
					local p = head + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2
					cf = CFrame.new(p) * CFrame.Angles(0, ang, 0)
				end
				sl[i][1].CFrame = cf
				sl[i][2].CFrame = cf
			end
			return true
		end, 3)
		S.seq({
			{ 0.7, function()
				if not (foe.alive and u.alive) then
					return
				end
				local q = G.pos(foe)
				if Vector3.new(q.X - spot.X, 0, q.Z - spot.Z).Magnitude > 4.5 then
					return
				end
				onEyes = true
				S.hitOne(u, foe, 4 * k, { knock = 0, fx = item.fx, bag = w })
				S.status(foe, "sleep", 1.3, 1, u)
				S.show("label", q + UP * 4, { tx = "RELAAAX...", c = c2, size = 0.8 })
				S.show("glyphs", foe, { tx = "zzz", c = Color3.new(1, 1, 1), n = 4, mode = "rise", dur = 1.2 })
			end },
			{ 1.2, function()
				if not (foe.alive and u.alive) then
					return
				end
				-- il secchio d'acqua gelata (mira bloccata qui)
				local at = S.ground(G.pos(foe))
				local pail = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.6, 1.6), color = Color3.fromRGB(160, 165, 175), mat = "Metal", life = 1.5 })
				local top = at + UP * 8
				pail.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
				S.warn(at, 3.2, 0.7, WATER)
				S.anim(0.7, function(a)
					if pail.Parent then
						local tip = a > 0.6 and (a - 0.6) / 0.4 * math.pi * 0.9 or math.sin(a * 30) * 0.08
						pail.CFrame = CFrame.new(top) * CFrame.Angles(tip, 0, math.pi / 2)
					end
				end, function()
					S.fade(pail, 0.4)
					if not u.alive then
						return
					end
					onEyes = false
					S.fx("blast", { c = WATER, pos = at + UP, r = 3 })
					S.fx("geyser", { c = WATER, pos = at, r = 2 })
					S.show("label", at + UP * 5, { tx = "SVEGLIA!", c = WATER, size = 1.2 })
					S.hit(u, at, 3.2, 7 * k, { knock = 12, slow = 2, fx = item.fx, bag = w })
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			spa(ps, item, w)
		end,
	}
end
