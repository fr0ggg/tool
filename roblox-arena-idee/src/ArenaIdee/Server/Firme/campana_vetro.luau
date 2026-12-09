-- CLOCHE DA GIARDINO (stella Q, shield): ti ripari sotto la campana di vetro come una piantina delicata,
-- come sempre. In piu' arriva una lumachina golosa che vuole entrare a tutti i costi: gira e rigira
-- sull'orlo di vetro e lo fa CANTARE come un bicchiere sfregato col dito, "UUUUH...". A ogni giro un'onda
-- di suono parte dalla cloche (il grande cerchio e' l'avviso) e spinge via chi e' vicino; al terzo giro la
-- lumaca corre, la nota sale, "DIIIIN!", e l'onda stordisce. La lumaca, delusa: "NON SI ENTRA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 235, 230)
	local SNAIL = Color3.fromRGB(235, 205, 120)
	local SHELL = Color3.fromRGB(170, 105, 60)
	local SPIRAL = Color3.fromRGB(230, 160, 90)

	local function hum(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GLASS
		local c = G.fxColor(item.fx, cG)
		local L = 3.3
		local R = 4.2
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2 + 0.4, R * 2 + 0.4), color = cG, neon = true, transp = 0.75, life = L })
		local body = S.part({ size = Vector3.new(0.7, 0.45, 1.8), color = SNAIL, life = L })
		local shell = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SHELL, life = L })
		local spiral = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = SPIRAL, life = L })
		local stalks, eyes = {}, {}
		for i = 1, 2 do
			stalks[i] = S.part({ size = Vector3.new(0.12, 0.6, 0.12), color = SNAIL, life = L })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.28, 0.28, 0.28), color = Color3.new(0.1, 0.1, 0.1), life = L })
		end
		local st = { ang = 0, speed = 7, ring = 0 }
		S.loop(function(dt, t)
			if not (body.Parent and u.alive and u.root) then
				return false
			end
			local C = S.ground(u.root.Position)
			st.ang = st.ang + dt * st.speed
			st.ring = math.max(0, st.ring - dt * 2)
			rim.CFrame = CFrame.new(C + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
			rim.Transparency = 0.75 - 0.5 * st.ring
			local out = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local tan = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			local p = C + out * R
			local cf = CFrame.lookAt(p, p + tan)
			local wob = math.sin(t * 14) * 0.08
			body.CFrame = cf * CFrame.new(0, 0.3, 0)
			shell.CFrame = cf * CFrame.new(0, 1 + wob, 0.35)
			spiral.CFrame = cf * CFrame.new(0.55, 1 + wob, 0.35)
			for i = 1, 2 do
				local sx = (i == 1) and -0.2 or 0.2
				stalks[i].CFrame = cf * CFrame.new(sx, 0.8, -0.8) * CFrame.Angles(-0.3, 0, sx + wob)
				eyes[i].CFrame = cf * CFrame.new(sx * 1.4, 1.12, -0.95)
			end
			return true
		end, L)
		S.say(body, "FAMMI ENTRARE!", SNAIL, 0.7)
		local function wave(n)
			if not (u.alive and u.root) then
				return
			end
			local C = S.ground(u.root.Position)
			local big = n == 3
			local r = big and 17 or 16
			S.warn(C, r, big and 0.7 or 0.6, c)
			S.say(body, big and "VELOCE VELOCE!" or "UUUUH...", cG, 0.5)
			G.after(big and 0.7 or 0.6, function()
				if not u.alive then
					return
				end
				st.ring = 1
				S.show("ring", C + UP * 1.5, { c = c, r = r, n = big and 3 or 1 })
				if big then
					S.show("label", C + UP * 7, { tx = "DIIIIN!", c = cG, size = 1.4 })
					S.show("sparkle", C + UP * 3, { c = cG, n = 10 })
					S.hit(u, C, r, 7 * k, { knock = 18, stun = 0.8, fx = item.fx, bag = bag })
				else
					S.show("label", C + UP * 6, { tx = "UUUH!", c = cG, size = 0.9 })
					S.hit(u, C, r, 3 * k, { knock = 10, fx = item.fx, bag = bag })
				end
			end, "cloche onda")
		end
		S.seq({
			{ 0.1, function() wave(1) end },
			{ 0.75, function() wave(2) end },
			{ 1.4, function()
				st.speed = 16
				wave(3)
			end },
			{ 2.35, function()
				st.speed = 1.5
				S.say(body, "NON SI ENTRA...", SNAIL, 0.8)
			end },
			{ 2.8, function()
				for _, p in ipairs({ rim, body, shell, spiral, stalks[1], stalks[2], eyes[1], eyes[2] }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				hum(ps, item)
			end, "campana_vetro")
		end,
	}
end
