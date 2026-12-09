-- PANNA MONTATA (stella G, raggio): al primo spruzzo e poi uno si' e uno no la bomboletta si agita da
-- sola ("SHAKE SHAKE!") e invece del raggio decora il nemico come una torta: dentro il cerchio bianco tre
-- anelli di panna si avvitano uno sopra l'altro e chi c'e' rimane impannato fino al collo (lento). Poi dal
-- cielo scende un cucchiaio gigante (secondo cerchio): "GNAM!" e lo tira su in aria con tutta la panna.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 252, 240)
	local SILVER = Color3.fromRGB(200, 205, 215)

	local function cake(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cream = item.colors[1] or CREAM
		local c2 = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 210, 255))
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local aim = S.aim(u, ps.aim, 25)
		local foe = G.nearestEnemy(u.team, aim, 12)
		local spot = S.ground(foe and G.pos(foe) or aim)
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		S.say(u.model, "SHAKE SHAKE!", c2, 0.6)
		S.warn(spot, R, 1, cream)
		-- la bomboletta che si agita in mano
		local can = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = item.colors[2] or c2, mat = "Metal", life = 1.1 })
		local nozzle = S.part({ size = Vector3.new(0.3, 0.3, 0.3), color = cream, life = 1.1 })
		S.anim(1, function(a)
			if not (u.alive and u.root and can.Parent) then
				return
			end
			local cf = u.root.CFrame * CFrame.new(1.4, 1 + math.sin(a * 40) * 0.35 * (1 - a), -1.2)
			can.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			nozzle.CFrame = cf * CFrame.new(0, 0.85, 0)
		end)
		-- tre anelli di panna che si avvitano
		local rings = {}
		for i = 1, 3 do
			G.after(0.35 + i * 0.2, function()
				if not u.alive then
					return
				end
				S.fx("line", { from = G.pos(u) + UP * 1.5, to = spot + UP * i, c = cream, w = 0.8 })
				local r = S.part({ shape = "Cylinder", size = Vector3.new(1.1, R * 2 * (1.15 - i * 0.22), R * 2 * (1.15 - i * 0.22)), color = cream, mat = "SmoothPlastic", life = 2.4 })
				rings[i] = r
				local base = CFrame.new(spot + UP * (0.5 + (i - 1) * 1.1)) * CFrame.Angles(0, 0, math.pi / 2)
				S.anim(0.25, function(a)
					if r.Parent then
						r.CFrame = base * CFrame.Angles(a * 4, 0, 0) * CFrame.new(-2 * (1 - a), 0, 0)
					end
				end)
			end, "panna anello")
		end
		G.after(1, function()
			if not u.alive then
				return
			end
			S.show("label", spot + UP * 5, { tx = "IMPANNATO!", c = c2 })
			S.hit(u, spot, R, 5 * k, { knock = 5, slow = 2.5, fx = item.fx, bag = bag })
			S.warn(spot, R * 0.8, 0.65, SILVER)
		end, "panna torta")
		-- il cucchiaio gigante dal cielo
		local handle = S.part({ size = Vector3.new(0.6, 0.3, 6), color = SILVER, mat = "Metal", life = 2.6 })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(3.6, 1, 4.4), color = SILVER, mat = "Metal", life = 2.6 })
		local function spoon(p, tilt)
			if handle.Parent then
				local cf = CFrame.new(p) * CFrame.Angles(tilt, 0, 0)
				bowl.CFrame = cf
				handle.CFrame = cf * CFrame.new(0, 0.8, 4.5) * CFrame.Angles(math.rad(-20), 0, 0)
			end
		end
		spoon(spot + UP * 60, 0)
		G.after(1, function()
			S.anim(0.6, function(a)
				spoon(spot + UP * (30 - 27 * S.ease.out(a)), 0)
			end)
		end, "panna discesa")
		G.after(1.65, function()
			if not u.alive then
				return
			end
			S.show("label", spot + UP * 6, { tx = "GNAM!", c = cream, size = 1.3 })
			S.hit(u, spot, R * 0.8, 6 * k, { knock = 10, up = 45, fx = item.fx, bag = bag })
			for i = 1, 3 do
				if rings[i] then
					S.fly(rings[i], rings[i].Position, spot + UP * (14 + i), 0.4, 0)
					S.fade(rings[i], 0.5)
				end
			end
			S.anim(0.4, function(a)
				spoon(spot + UP * (3 + 14 * a), math.rad(-50) * a)
			end, function()
				S.fade(handle, 0.3)
				S.fade(bowl, 0.3)
			end)
		end, "panna cucchiaio")
		return true
	end

	return {
		replaceUse = function(ps, item, w)
			if w and (w.n or 1) % 2 == 1 then
				return cake(ps, item, w)
			end
			return false
		end,
	}
end
