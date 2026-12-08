-- CASA (stella A): la casa esce dal terreno, le spuntano zampe di gallina, corre sui nemici
-- pestando tutto, salta e schiaccia, poi apre il tetto e sputa i mobili addosso a chi e' rimasto.
return function(G, S)
	local F = {}

	local FURNITURE = {
		{ "chair", "", 3.5 },
		{ "table", "", 3 },
		{ "sofa", "", 3 },
		{ "screen", "tv", 2.5 },
		{ "cabinet", "fridge", 6 },
	}

	function F.use(u, item, aim, ps)
		local dir = S.dir(u, aim)
		local spot = S.front(u, 10, aim)
		local target = S.aim(u, aim, 70)
		local e = S.enemy(u, 70)
		if e then
			target = G.pos(e)
		end
		local house = S.model(item)
		local h = S.height(house)
		local face = S.face(spot, dir)
		S.place(house, face * CFrame.new(0, -h, 0))
		S.fx("uproot", { pos = spot, r = math.max(5, h * 0.5) })
		S.shake(spot, 1.5)

		-- cinematica per chi la usa: dal basso davanti alla casa, poi di lato mentre corre
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.cine(u, {
			title = "LA CASA SI E' SVEGLIATA!",
			shots = {
				{ from = spot + dir * (h * 1.6) + Vector3.new(0, 2, 0), at = spot + Vector3.new(0, h * 0.6, 0), t = 1.1, fov = 55 },
				{ from = spot + side * (h * 2.2) + Vector3.new(0, h * 0.5, 0), to = target + side * (h * 2) + Vector3.new(0, h * 0.6, 0), at = target + Vector3.new(0, h * 0.5, 0), t = 1.3, fov = 65 },
			},
		})

		-- 1) esce dal terreno tremando
		S.anim(0.7, function(a)
			if house.Parent then
				local wob = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.8 * (1 - a)
				S.place(house, face * CFrame.new(wob.X, -h * (1 - S.ease.out(a)), wob.Z))
			end
		end, function()
			if not house.Parent then
				return
			end
			-- 2) zampe di gallina e corsa
			local legs = S.legs(house, { n = 2, len = math.clamp(h * 0.45, 3, 10), color = Color3.fromRGB(255, 190, 40), stride = 14 })
			S.say(house, "COCCODE'!", Color3.fromRGB(255, 230, 120), 1.4)
			local stompAt = 0
			local hitOnce = {}
			S.loop(function(dt, t)
				if not house.Parent or not legs.moving then
					return false
				end
				if t >= stompAt then
					stompAt = t + 0.3
					local p = S.cf(house).Position
					local g = S.ground(p)
					S.fx("thud", { pos = g, r = h * 0.35 })
					S.hit(u, g, h * 0.45, item.d * 0.15, { knock = 25, fx = item.fx, skip = hitOnce })
				end
				return true
			end, 6)
			legs:go(target, 34 * (item.speedMul or 1), function()
				-- 3) salto e schianto
				legs:hop(h * 0.9, 0.7, function()
					local g = S.ground(S.cf(house).Position)
					S.boom(u, g, 10 + h * 0.5, item.d, { fx = item.fx, knock = 70 })
					S.shake(g, 2.5)
					-- 4) il tetto si apre e sputa i mobili
					local roof = S.lid(house, {
						size = Vector3.new(h * 0.7, 0.5, h * 0.6),
						pos = Vector3.new(0, h * 0.95, 0),
						color = item.colors[3] or item.colors[1],
						hinge = Vector3.new(0, 0, h * 0.3),
					})
					roof:open(0.35, 120)
					local enemies = G.targets(u.team, g, 45)
					for i = 1, #FURNITURE do
						local f = FURNITURE[i]
						S.seq({
							{ 0.25 + i * 0.18, function()
								if not house.Parent then
									return
								end
								local top = S.cf(house).Position + Vector3.new(0, h * 0.9, 0)
								local t = enemies[((i - 1) % math.max(1, #enemies)) + 1]
								local land
								if t then
									land = G.pos(t.u)
								else
									local a = (i / #FURNITURE) * math.pi * 2
									land = S.ground(g + Vector3.new(math.cos(a), 0, math.sin(a)) * 14)
								end
								local prop = S.prop(f[1], f[2], { item.colors[2], item.colors[1] }, f[3])
								S.fly(prop, top, land, 0.8, 14, function()
									S.hit(u, land, 6, item.d * 0.4, { knock = 40, stun = 0.6 })
									S.fx("poof", { pos = land, r = 4 })
									S.fade(prop, 0.6)
								end, 1.5)
							end },
						})
					end
					-- 5) la casa si siede, saluta e sparisce
					S.seq({
						{ 1.6, function()
							legs:stop()
							if house.Parent then
								S.say(house, "CIAO!", Color3.new(1, 1, 1), 1)
								S.fade(house, 0.8)
							end
						end },
					})
				end)
			end)
		end)
	end

	return F
end
