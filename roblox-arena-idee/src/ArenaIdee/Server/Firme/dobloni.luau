-- DOBLONI (stella F, arma): le monete normali restano. Al primo lancio e poi ogni sei le monete non
-- cadono: volano accanto al nemico e si impilano una sull'altra, "CLINK! CLINK! CLINK!", in una torre
-- d'oro alta il doppio di lui che traballa sempre di piu' (a terra si accende il cerchio dove cadra').
-- Poi la torre si piega e crolla tutta addosso al nemico: "CROLLO!", e le monete schizzano ovunque.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local N, TH = 10, 0.8

	local function tower(ps, item, w)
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
		local bronze = item.colors[2] or Color3.fromRGB(190, 120, 60)
		local fxc = G.fxColor(item.fx, gold)
		local spot = S.ground(G.pos(foe))
		local toFoe = G.flatDir(G.pos(u), spot)
		local side = Vector3.new(-toFoe.Z, 0, toFoe.X)
		local base = spot + side * 5
		local fall = -side
		local axis = UP:Cross(fall)
		local coins, tilt, wob = {}, 0, 0
		local function coinCf(i)
			local lean = CFrame.new(base) * CFrame.fromAxisAngle(axis, tilt + math.sin(wob) * 0.06 * (i / N))
			return lean * CFrame.new(0, TH / 2 + (i - 1) * TH, 0) * CFrame.Angles(0, 0, math.pi / 2)
		end
		-- le monete arrivano e si impilano
		local from = G.pos(u) + toFoe * 2 + UP * 1.5
		for i = 1, N do
			S.seq({ { (i - 1) * 0.07, function()
				local cn = S.part({ shape = "Cylinder", size = Vector3.new(TH, 3, 3), color = (i % 3 == 0) and bronze or gold, mat = "Metal", life = 3.5 })
				S.fly(cn, from, coinCf(i).Position, 0.3, 4, function()
					coins[i] = cn
					if i % 3 == 1 then
						S.say(cn, "CLINK!", gold, 0.3)
					end
				end, 3)
			end } })
		end
		S.loop(function(dt, t)
			if t > 3.2 then
				return false
			end
			wob = wob + dt * (6 + t * 10)
			for i = 1, N do
				local cn = coins[i]
				if cn and cn.Parent then
					cn.CFrame = coinCf(i)
				end
			end
			return true
		end, 3.5)
		-- cerchio dove cadra' la torre (mira bloccata qui)
		local land = base + fall * 5
		S.seq({
			{ 0.8, function()
				S.warn(land, 4, 0.8, fxc)
				S.say(base + UP * (N * TH + 2), "TRABALLA...", gold, 0.7)
			end },
			{ 1.6, function()
				S.anim(0.35, function(a)
					tilt = math.rad(88) * a * a
				end, function()
					if not (u.alive and w) then
						return
					end
					S.show("label", land + UP * 5, { tx = "CROLLO!", c = gold, size = 1.3 })
					S.fx("thud", { pos = land, r = 4 })
					S.fx("coins", { pos = land })
					S.shake(land, 0.6)
					S.hit(u, land, 4, 10 * k, { knock = 30, stun = 0.5, fx = item.fx, bag = w })
					-- le monete schizzano ovunque
					for i = 1, N do
						local cn = coins[i]
						coins[i] = nil
						if cn and cn.Parent then
							local ang = i * math.pi * 2 / N
							S.fly(cn, cn.Position, S.ground(land + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (3 + i % 3 * 2)), 0.5, 3, function()
								S.fade(cn, 0.4)
							end, 2)
						end
					end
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
			tower(ps, item, w)
		end,
	}
end
