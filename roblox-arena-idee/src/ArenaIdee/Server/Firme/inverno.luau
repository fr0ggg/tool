-- INVERNO (stella F, potere): il freddo attorno a te resta. In piu' sopra il nemico piu' vicino scende
-- dal cielo una gigantesca palla di vetro con la neve (cerchio azzurro a terra) e lo chiude dentro
-- come un soprammobile: resta congelato mentre la neve gli turbina attorno. Poi la palla viene scossa
-- forte ("SCUOTI SCUOTI!"), si crepa e scoppia in schegge di ghiaccio: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local WOOD = Color3.fromRGB(120, 75, 45)
	local SNOW = Color3.fromRGB(250, 252, 255)

	local function globe(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local cIce = G.fxColor(item.fx, item.colors[2] or GLASS)
		local R = 4.2 * math.clamp(item.size or 1, 0.8, 1.5)
		local e, lock, ball, base
		local flakes = {}
		S.say(u.model, "BRRR... UN RICORDINO!", SNOW, 1)
		S.seq({
			{ 0.2, function()
				e = S.enemy(u, 45)
				if not (e and u.alive) then
					return
				end
				lock = S.ground(G.pos(e))
				S.warn(lock, R, 0.8, cIce)
				ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = GLASS, mat = "Glass", transp = 0.65, life = 3.2 })
				base = S.part({ shape = "Cylinder", size = Vector3.new(1.4, R * 1.7, R * 1.7), color = item.colors[1] or WOOD, mat = "Wood", life = 3.2 })
				S.anim(0.8, function(a)
					local p = lock + UP * (R * 0.8 + 30 * (1 - a) * (1 - a))
					if ball.Parent then
						ball.CFrame = CFrame.new(p)
						base.CFrame = CFrame.new(p - UP * (R * 0.8)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
			end },
			{ 1.0, function()
				if not (lock and u.alive and ball and ball.Parent) then
					return
				end
				S.shake(lock, 1)
				S.show("label", lock + UP * (R * 2 + 1), { tx = "IN VETRINA!", c = cIce })
				S.hit(u, lock, R, 5 * k, { knock = 0, freeze = 1.6, fx = item.fx, bag = bag })
				-- la neve che turbina dentro la palla
				for i = 1, 8 do
					flakes[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = SNOW, neon = true, life = 2 })
				end
				S.loop(function(dt, t)
					if not (ball.Parent and t < 1.9) then
						return false
					end
					local c0 = ball.Position
					for i = 1, #flakes do
						local a = i * 0.8 + t * (3 + i * 0.3)
						if flakes[i].Parent then
							flakes[i].CFrame = CFrame.new(c0 + Vector3.new(math.cos(a) * R * 0.6, math.sin(t * 2 + i) * R * 0.5, math.sin(a) * R * 0.6))
						end
					end
					return true
				end, 2)
			end },
			{ 1.7, function()
				if not (lock and u.alive and ball and ball.Parent) then
					return
				end
				S.say(lock + UP * (R * 2 + 2), "SCUOTI SCUOTI!", SNOW, 0.7)
				S.warn(lock, R + 1.5, 0.7, cIce)
				local c0 = ball.Position
				S.anim(0.7, function(a)
					local off = Vector3.new(math.sin(a * 40) * 0.8 * a, 0, math.cos(a * 33) * 0.5 * a)
					if ball.Parent then
						ball.CFrame = CFrame.new(c0 + off)
						base.CFrame = CFrame.new(c0 + off - UP * (R * 0.8)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
			end },
			{ 2.4, function()
				if not (lock and u.alive) then
					return
				end
				S.show("label", lock + UP * (R + 3), { tx = "CRAC!", c = cIce, size = 1.3 })
				S.fx("nova", { pos = lock + UP * R * 0.6, r = R + 2, c = cIce })
				S.show("props", lock + UP * R, { mode = "wedge", c = GLASS, n = 10, size = 0.6 })
				S.show("sparkle", lock + UP * R, { c = SNOW, n = 14 })
				S.hit(u, lock, R + 1.5, 6 * k, { knock = 26, up = 8, slow = 2, fx = item.fx, bag = bag })
				if ball and ball.Parent then
					S.remove(ball)
					S.fade(base, 0.4)
				end
				for i = 1, #flakes do
					S.remove(flakes[i])
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			globe(ps, item)
		end,
	}
end
