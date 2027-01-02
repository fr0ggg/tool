-- SGAMBETTO (stella F, arma): i piedini normali restano. Al primo colpo e poi ogni 3 da sotto di te parte
-- una gamba lunghissima con la scarpa: striscia per terra fino al nemico (la riga si accende), gli passa
-- dietro la caviglia e "ZAC!" tira: lui vola in aria a gambe all'aria, ricade "PATAPUM!" e per un po'
-- gli girano tre stelline sopra la testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PANTS = Color3.fromRGB(60, 90, 170)
	local STAR = Color3.fromRGB(255, 230, 80)

	local function trip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 20)
		local t = G.nearestEnemy(u.team, aim, 8)
		if not t or (G.pos(t) - G.pos(u)).Magnitude > 20 then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(120, 80, 45))
		local hip = S.ground(G.pos(u)) + UP * 0.5
		local dir = G.flatDir(hip, G.pos(t))
		local hook = S.ground(G.pos(t)) + dir * 1.2 + UP * 0.5
		local dist = (hook - hip).Magnitude
		for i = 1, 3 do
			S.warn(S.ground(hip + dir * dist * (i / 3)), 1.6, 0.55, c)
		end
		local leg = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.9, 0.9), color = PANTS, mat = "Fabric", life = 1.6 })
		local shoe = S.part({ size = Vector3.new(1.1, 0.8, 2), color = c, mat = "Leather", life = 1.6 })
		local function draw(tip, toe)
			local len = math.max(0.2, (tip - hip).Magnitude)
			leg.Size = Vector3.new(len, 0.9, 0.9)
			leg.CFrame = CFrame.lookAt((hip + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
			shoe.CFrame = CFrame.lookAt(tip, tip + dir) * CFrame.Angles(toe, 0, 0) * CFrame.new(0, 0, -0.4)
		end
		S.say(u.model, "TIP TAP...", c, 0.6)
		-- 1) la gamba si allunga strisciando (con un'ondina)
		S.anim(0.55, function(a)
			if leg.Parent then
				local side = Vector3.new(-dir.Z, 0, dir.X) * math.sin(a * 12) * 0.5 * (1 - a)
				draw(hip:Lerp(hook, S.ease.out(a)) + side, 0)
			end
		end)
		S.seq({
			-- 2) aggancia e tira
			{ 0.6, function()
				if not (u.alive and leg.Parent) then
					return
				end
				S.show("label", hook + UP * 3, { tx = "ZAC!", c = c })
				local _, list = S.hit(u, hook - dir * 1.2, 3, 7 * k, { knock = 8, up = 45, stun = 1.3, fx = item.fx, bag = w })
				S.anim(0.35, function(a)
					if leg.Parent then
						draw(hook:Lerp(hip, S.ease.inOut(a)), math.rad(50) * (1 - a))
					end
				end, function()
					S.remove(leg)
					S.remove(shoe)
				end)
				-- 3) ricade e vede le stelline
				local victim = list and list[1] and list[1].u
				if not victim then
					return
				end
				G.after(0.8, function()
					if not (victim.alive and u.alive) then
						return
					end
					S.show("label", G.pos(victim) + UP * 3, { tx = "PATAPUM!", c = STAR })
					S.fx("thud", { pos = S.ground(G.pos(victim)), r = 2.5 })
					S.hitOne(u, victim, 3 * k, { knock = 0, bag = w })
					local stars = {}
					for i = 1, 3 do
						stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = STAR, neon = true, life = 1.4 })
					end
					S.anim(1.3, function(a)
						if not victim.alive then
							return
						end
						local head = G.pos(victim) + UP * ((victim.height or 5) * 0.6 + 1)
						for i = 1, 3 do
							local ang = a * 14 + i * 2.1
							if stars[i].Parent then
								stars[i].CFrame = CFrame.new(head + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.4)
							end
						end
					end)
				end, "sgambetto")
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return trip(ps, item, w)
		end,
	}
end
