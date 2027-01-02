-- MINIGUN (stella B, arma): al primo colpo e poi ogni 30 colpi, la raffica lunga. Le canne cominciano a
-- girare con un ronzio che sale ("vrrr... VRRRRR!") mentre a terra si accende il ventaglio dove spazzera'
-- (0,7 s, l'avviso). Poi parte la pioggia di colpi: le scie corrono da un lato all'altro del ventaglio,
-- il rinculo ti fa arretrare piano piano e i bossoli d'ottone si ammucchiano in una montagnola ai tuoi piedi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRACER = Color3.fromRGB(255, 230, 120)
	local BRASS = Color3.fromRGB(215, 175, 70)
	local WHINE = Color3.fromRGB(200, 220, 255)
	local STEEL = Color3.fromRGB(90, 90, 95)

	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	local function burst(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, TRACER)
		local aim = S.aim(u, ps.aim, 60)
		local dir = S.dir(u, ps.aim)
		local range = 30
		local half = math.rad(18)
		-- 1) le canne girano: un tamburo di 6 canne davanti alla mano, sempre piu' veloce
		local barrels = {}
		for i = 1, 6 do
			barrels[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.2, 0.2), color = STEEL, mat = "Metal", life = 2.4 })
		end
		local spin = { a = 0, rate = 2, on = true }
		S.loop(function(dt)
			if not (spin.on and u.alive and u.root) then
				for i = 1, 6 do
					S.remove(barrels[i])
				end
				return false
			end
			spin.a = spin.a + dt * spin.rate
			local m = muzzleOf(u)
			local d = S.dir(u, ps.aim)
			local cf = CFrame.lookAt(m, m + d)
			for i = 1, 6 do
				local ang = spin.a + (i - 1) * math.pi / 3
				if barrels[i].Parent then
					barrels[i].CFrame = cf * CFrame.new(math.cos(ang) * 0.3, math.sin(ang) * 0.3, -0.6) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			return true
		end, 3)
		S.say(u.model, "vrrr...", WHINE, 0.4)
		S.anim(0.7, function(a)
			spin.rate = 2 + 45 * a * a
		end)
		G.after(0.4, function()
			if u.alive and u.model then
				S.say(u.model, "VRRRRRR!", WHINE, 0.5)
			end
		end, "minigun")
		-- avviso: il ventaglio a terra
		local from0 = S.ground(u.root.Position)
		S.warn(S.ground(from0 + dir * (range * 0.5)), range * 0.35, 0.7, c)
		S.fx("cone", { from = u.root.Position, dir = dir, range = range, c = c })

		-- 2) la raffica: le scie spazzano il ventaglio avanti e indietro
		local shells = 0
		local pile = nil
		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root) then
					spin.on = false
					return
				end
				local nextShot = 0
				S.loop(function(dt, t)
					if not (u.alive and u.root) or t > 1.4 then
						spin.on = false
						if pile and pile.Parent then
							S.seq({
								{ 1.5, function()
									if pile.Parent then
										S.fade(pile, 0.8)
									end
								end },
							})
						end
						if u.alive and u.model then
							S.say(u.model, "...fiuuu", WHINE, 0.6)
						end
						return false
					end
					if t >= nextShot then
						nextShot = t + 0.07
						local m = muzzleOf(u)
						local sweep = math.sin(t * 4.5) * half
						local d = CFrame.Angles(0, sweep, 0):VectorToWorldSpace(dir)
						local to = m + d * range + Vector3.new(0, -1, 0)
						S.fx("line", { from = m, to = to, c = c, w = 0.12 })
						S.line(u, m, to, 1, 2 * k, { knock = 6, fx = item.fx, bag = w })
						-- rinculo: arretri piano
						G.pull(u, -dir * 0.12)
						-- bossoli che si ammucchiano ai piedi
						shells = shells + 1
						if shells % 3 == 0 then
							local feet = S.ground(u.root.Position - dir * 0.5 + Vector3.new(-dir.Z, 0, dir.X) * 1.2)
							if not pile then
								pile = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.2, 0.4), cf = CFrame.new(feet), color = BRASS, mat = "Metal", life = 5 })
							end
							if pile.Parent then
								local s = math.min(3, 0.4 + shells * 0.05)
								pile.Size = Vector3.new(s, s * 0.45, s)
								pile.CFrame = CFrame.new(feet)
							end
							if shells % 6 == 0 then
								local sh = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.16, 0.16), color = BRASS, mat = "Metal", life = 1 })
								S.fly(sh, m, feet + UP * 0.3, 0.35, 1.5, function()
									S.remove(sh)
								end, 3)
							end
						end
					end
					return true
				end, 2)
			end },
			{ 1.4, function()
				if u.alive then
					S.show("label", u.root and (u.root.Position + dir * 10 + UP * 3) or aim, { tx = "BRRRRRRT!", c = c })
				end
			end },
		})
		item.ready = G.now() + 2.3
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 30 ~= 1 then
				return false
			end
			return burst(ps, item, w)
		end,
	}
end
