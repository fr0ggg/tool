-- SCUDO DI CORTECCIA (stella M, shield): ti avvolgi di corteccia dura come sempre. In piu' dai tuoi piedi
-- corre sottoterra una RADICE fino al nemico e sotto di lui spunta un vecchio CEPPO, "CRAC!", che cola un po'
-- di linfa appiccicosa. Sul ceppo si accendono gli anelli dell'eta', dal centro in fuori, e ognuno da' una
-- scossa piu' larga: "10 ANNI...", "50 ANNI...", e l'ultimo, enorme: "CENTO ANNI!" (il cerchio e' l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local WOOD = Color3.fromRGB(225, 190, 140)
	local SAP = Color3.fromRGB(215, 140, 40)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local RINGS = {
		{ r = 2.2, tx = "10 ANNI..." },
		{ r = 3.6, tx = "50 ANNI..." },
		{ r = 5, tx = "CENTO ANNI!" },
	}

	local function stump(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BARK
		local cL = item.colors[2] or Color3.fromRGB(110, 170, 70)
		local c = G.fxColor(item.fx, SAP)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local L = 3
		-- la radice che corre fino al nemico
		local root = S.part({ size = Vector3.new(0.6, 0.25, 0.2), color = cB, mat = "Wood", life = 1.6 })
		local leaf = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.5, 0.9), color = cL, mat = "Grass", life = 1.6 })
		S.anim(0.4, function(a)
			local tip = A:Lerp(P, a)
			local len = math.max(0.2, (tip - A).Magnitude)
			root.Size = Vector3.new(0.6, 0.25, len)
			root.CFrame = CFrame.lookAt((A + tip) / 2 + UP * 0.1, tip + UP * 0.1)
			leaf.CFrame = CFrame.new(tip + UP * 0.3)
		end, function()
			S.fade(root, 0.8)
			S.fade(leaf, 0.8)
		end)
		S.say(u.model, "SCRICCH...", cB, 0.5)
		S.warn(P, 5, 0.9, c)
		local log = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 6, 6), color = cB, mat = "Wood", life = L })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 5.6, 5.6), color = WOOD, mat = "Wood", life = L })
		local rings = {}
		for i = 1, 3 do
			local dia = RINGS[i].r * 1.05
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.14, dia, dia), color = Color3.fromRGB(170, 120, 75), mat = "Wood", life = L })
		end
		local drips = {}
		for i = 1, 3 do
			drips[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = SAP, mat = "Glass", transp = 0.15, life = L })
		end
		local st = { y = -1.6, lit = 0 }
		S.loop(function(dt, t)
			if not log.Parent then
				return false
			end
			local base = P + UP * st.y
			log.CFrame = CFrame.new(base + UP * 0.7) * ROT
			top.CFrame = CFrame.new(base + UP * 1.42) * ROT
			for i = 1, 3 do
				rings[i].CFrame = CFrame.new(base + UP * (1.46 + i * 0.02)) * ROT
				local a = i * 2.1
				drips[i].CFrame = CFrame.new(base + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * (1.1 - (t * 0.6 + i * 0.3) % 1))
			end
			return true
		end, L)
		G.after(0.4, function()
			S.show("label", P + UP * 4, { tx = "CRAC!", c = cB, size = 0.9 })
			S.fx("uproot", { pos = P, r = 3 })
			S.anim(0.25, function(a)
				st.y = -1.6 + 1.6 * S.ease.back(a)
			end)
		end, "corteccia ceppo")
		local function ring(i)
			if not (u.alive and log.Parent) then
				return
			end
			local R = RINGS[i]
			rings[i].Color = c
			rings[i].Material = Enum.Material.Neon
			S.show("label", P + UP * (5 + i * 0.5), { tx = R.tx, c = (i == 3) and c or cB, size = (i == 3) and 1.4 or 0.9 })
			S.show("ring", P + UP * 1.5, { c = c, r = R.r, n = 1, dur = 0.35 })
			if i == 1 then
				local _, list = S.hit(u, P, R.r, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "glue", 0.8)
				end
			elseif i == 2 then
				S.hit(u, P, R.r, 3 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = bag })
			else
				S.shake(P, 0.6)
				S.show("props", P + UP * 2, { mode = "cube", c = WOOD, c2 = cL, n = 8, size = 0.5 })
				S.hit(u, P, R.r, 8 * k, { knock = 18, up = 14, fx = item.fx, bag = bag })
			end
		end
		S.seq({
			{ 0.85, function()
				if u.alive then
					S.warn(P, 3.6, 0.5, c)
				end
			end },
			{ 0.9, function()
				ring(1)
			end },
			{ 1.35, function()
				ring(2)
			end },
			{ 1.4, function()
				if u.alive then
					S.warn(P, 5.2, 0.6, c)
				end
			end },
			{ 2.0, function()
				ring(3)
			end },
			{ 2.4, function()
				S.anim(0.4, function(a)
					st.y = -1.8 * a
				end, function()
					for _, p in ipairs({ log, top, rings[1], rings[2], rings[3], drips[1], drips[2], drips[3] }) do
						S.fade(p, 0.15)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			stump(ps, item)
		end,
	}
end
