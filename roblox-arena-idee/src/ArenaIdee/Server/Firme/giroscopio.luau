-- GIROSCOPIO (stella I, potenziamento): ti tiene in equilibrio e ti protegge come sempre. In piu' accanto
-- a te compaiono tre anelli che girano uno dentro l'altro, "ZIIING!". Poi l'anello grande si raddrizza,
-- punta il nemico (scia per terra = avviso) e parte ROTOLANDO come una ruota, oscillando di qua e di la':
-- "TOC!", lo colpisce e lo rovescia, poi torna indietro e si rimette al suo posto: "IN EQUILIBRIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local RED = Color3.fromRGB(220, 50, 50)

	local function gyro(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or SILVER
		local c2 = item.colors[2] or RED
		local c = G.fxColor(item.fx, c2)
		local R = 2.2 * math.clamp(item.size or 1, 0.8, 1.5)
		local hub = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c2, mat = "Metal", life = 3.4 })
		local rings = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = c1, neon = true, transp = 0.45, life = 3.4 }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 1.5, R * 1.5), color = c2, neon = true, transp = 0.45, life = 3.4 }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.2, R, R), color = c1, neon = true, transp = 0.45, life = 3.4 }),
		}
		S.say(u.model, "ZIIING!", c1, 0.7)
		local phase = "spin"
		local T = 0
		local roll = { pos = nil, d = Vector3.new(0, 0, -1), ang = 0, wob = 0 }
		S.loop(function(dt, t)
			if not (u.alive and hub.Parent) then
				return false
			end
			T = t
			local C = G.pos(u) + UP * 3.5 + u.root.CFrame.RightVector * 3
			hub.CFrame = CFrame.new(C)
			if rings[2].Parent then
				rings[2].CFrame = CFrame.new(C) * CFrame.Angles(0, t * 7, 0)
				rings[3].CFrame = CFrame.new(C) * CFrame.Angles(t * 9, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			if phase == "spin" then
				rings[1].CFrame = CFrame.new(C) * CFrame.Angles(0, t * 5, 0) * CFrame.Angles(0, 0, math.pi / 2 - t * 1.6)
			elseif roll.pos then
				local p = roll.pos + UP * R
				rings[1].CFrame = CFrame.lookAt(p, p + roll.d) * CFrame.Angles(0, 0, roll.wob) * CFrame.Angles(roll.ang, 0, 0)
			end
			return t < 3.3
		end, 3.4)
		-- l'anello grande punta il nemico
		G.after(0.8, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 40)
			local A = S.ground(G.pos(u) + u.root.CFrame.RightVector * 3)
			local P = e and S.ground(G.pos(e)) or S.front(u, 14)
			local d = G.flatDir(A, P)
			roll.d = d
			roll.pos = A
			phase = "roll"
			S.warn(P, 3.2, 0.8, c)
			S.fx("line", { c = c, from = A + UP * 0.2, to = P + UP * 0.2, w = 0.4 })
			local D = Vector3.new(P.X - A.X, 0, P.Z - A.Z).Magnitude
			G.after(0.2, function()
				S.anim(0.6, function(a)
					local s = D * S.ease.inOut(a)
					roll.pos = A + d * s
					roll.ang = -s / R
					roll.wob = math.sin(a * 14) * 0.25
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "TOC!", c = c1, size = 1.1 })
					S.fx("pulse", { c = c, pos = P, r = 3.2 })
					S.hit(u, P, 3.2, 10 * k, { knock = 40, up = 14, fx = item.fx, bag = bag })
					S.anim(0.6, function(a)
						local s = D * (1 - S.ease.inOut(a))
						roll.pos = A + d * s
						roll.ang = -s / R
						roll.wob = math.sin(a * 10) * 0.15
					end, function()
						phase = "spin"
						if u.alive then
							S.say(u.model, "IN EQUILIBRIO!", c1, 0.8)
							S.show("ring", G.pos(u), { c = c1, r = 3, dur = 0.5 })
						end
					end)
				end)
			end, "giroscopio rotola")
		end, "giroscopio punta")
		G.after(3, function()
			S.fade(hub, 0.3)
			for i = 1, 3 do
				if rings[i].Parent then
					S.fade(rings[i], 0.3)
				end
			end
		end, "giroscopio fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			gyro(ps, item)
		end,
	}
end
