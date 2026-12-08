-- CASA (stella A): la casa esce dal terreno davanti a te, le spuntano zampe di gallina, corre
-- sul nemico piu' vicino pestando, salta e schiaccia, poi apre il tetto e sputa i mobili addosso.
return function(G, S)
	local FURNITURE = {
		{ "chair", "", 3.5 },
		{ "table", "", 3 },
		{ "sofa", "", 3 },
		{ "screen", "tv", 2.5 },
		{ "cabinet", "fridge", 6 },
	}
	local YELLOW = Color3.fromRGB(255, 190, 40)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local bag = { bag = rec }
		local house = S.model(item)
		rec.model = house
		local h = math.clamp(S.height(house), 4, 26)
		local face = S.face(spot, dir)
		S.place(house, face * CFrame.new(0, -h, 0))
		S.fx("uproot", { pos = spot, r = math.max(5, h * 0.5) })
		S.shake(spot, 1.5)

		local e = S.enemy(u, 70)
		local target = e and G.pos(e) or (spot + dir * 30)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.cine(u, {
			title = "LA CASA SI E' SVEGLIATA!",
			c = Color3.fromRGB(255, 230, 140),
			shots = {
				{ from = spot + dir * (h * 1.6) + Vector3.new(0, 2, 0), at = spot + Vector3.new(0, h * 0.6, 0), t = 1.0, fov = 55 },
				{ from = spot + side * (h * 2.2) + Vector3.new(0, h * 0.5, 0), to = target + side * (h * 2) + Vector3.new(0, h * 0.6, 0), at = target + Vector3.new(0, h * 0.5, 0), t = 1.1, fov = 65 },
			},
		})

		-- 1) esce dal terreno tremando
		S.anim(0.7, function(a)
			if house.Parent then
				local wob = (1 - a) * 0.8
				S.place(house, face * CFrame.new((math.random() - 0.5) * wob, -h * (1 - S.ease.out(a)), (math.random() - 0.5) * wob))
			end
		end, function()
			if not (house.Parent and S.alive(rec)) then
				return
			end
			-- 2) zampe di gallina e corsa
			local legs = S.legs(house, { n = 2, len = math.clamp(h * 0.45, 3, 10), color = YELLOW, stride = 14 })
			rec.legs = legs
			S.say(house, "COCCODE'!", Color3.fromRGB(255, 230, 120), 1.4)
			local stompAt = 0.4
			local hitOnce = {}
			S.loop(function(dt, t)
				if not (house.Parent and S.alive(rec) and legs.moving) then
					return false
				end
				if t >= stompAt then
					stompAt = t + 0.3
					local g = S.ground(S.cf(house).Position)
					S.fx("thud", { pos = g, r = h * 0.35 })
					S.hit(u, g, h * 0.4, 4 * k, { knock = 25, fx = item.fx, skip = hitOnce, bag = rec })
				end
				return true
			end, 6)
			-- se il bersaglio si e' spostato, insegue la sua posizione nuova
			local again = e and e.alive and G.pos(e) or target
			legs:go(again, 30 * (item.speedMul or 1), function()
				if not (house.Parent and S.alive(rec)) then
					return
				end
				-- 3) avviso, salto e schianto
				local g0 = S.ground(S.cf(house).Position)
				S.warn(g0, 8 + h * 0.4, 0.7)
				legs:hop(h * 0.9, 0.7, function()
					if not (house.Parent and S.alive(rec)) then
						return
					end
					local g = S.ground(S.cf(house).Position)
					S.fx("boom", { pos = g, r = 8 + h * 0.4, c = item.colors[1] })
					S.hit(u, g, 8 + h * 0.4, 18 * k, { knock = 70, fx = item.fx, bag = rec })
					S.shake(g, 2.5)
					S.show("label", g + Vector3.new(0, h, 0), { tx = "CRASH!", c = YELLOW })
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
							{ 0.25 + i * 0.2, function()
								if not (house.Parent and S.alive(rec)) then
									return
								end
								local top = S.cf(house).Position + Vector3.new(0, h * 0.9, 0)
								local t = enemies[((i - 1) % math.max(1, #enemies)) + 1]
								local land
								if t and t.u.alive then
									land = S.ground(G.pos(t.u))
								else
									local a = (i / #FURNITURE) * math.pi * 2
									land = S.ground(g + Vector3.new(math.cos(a), 0, math.sin(a)) * 14)
								end
								S.warn(land, 5, 0.8)
								local prop = S.prop(f[1], f[2], { item.colors[2] or item.colors[1], item.colors[1] }, f[3])
								S.fly(prop, top, land, 0.8, 14, function()
									S.hit(u, land, 5, 6 * k, { knock = 40, stun = 0.5, bag = rec })
									S.fx("poof", { pos = land, r = 4 })
									S.fade(prop, 0.6)
								end, 1.5)
							end },
						})
					end
					-- 5) la casa saluta e sparisce
					S.seq({
						{ 1.9, function()
							legs:stop()
							if house.Parent then
								S.say(house, "CIAO!", Color3.new(1, 1, 1), 1)
								S.show("confetti", house, { c = item.colors[1], c2 = YELLOW })
								S.fade(house, 0.8)
							end
						end },
					})
				end)
			end)
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9
			rec.expires = G.now() + 9
			run(rec, spot or S.front(S.owner(rec), 10), dir or S.dir(S.owner(rec)))
		end,
		onEnd = function(rec)
			if rec.legs then
				rec.legs:stop()
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
