-- UOMO ALBERO (stella H, summon): l'albero che cammina picchia e blocca come sempre, ma ogni tanto affonda
-- un braccio nel terreno ("SCAVA... SCAVA..."): una radice corre sotto terra verso il nemico sollevando una
-- fila di zolle. Arrivata sotto di lui il cerchio verde si accende e sei radici sbucano tutte attorno, si
-- piegano verso il centro e si chiudono come una gabbia: "PRESO!". Poi stringono, "CRIC CROC!", e si ritirano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(105, 75, 45)
	local DIRT = Color3.fromRGB(95, 70, 45)
	local LEAF = Color3.fromRGB(90, 170, 70)

	local function roots(me, t, rec)
		if me.dig or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or LEAF)
		local bark = item.colors[1] or BARK
		me.dig = true
		S.hold(me, 2.8)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		me.facing = d
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-30), 0, 0), 0.3)
		S.say(me.model, "SCAVA... SCAVA...", c, 0.9)
		S.fx("uproot", { pos = A + d * 3, r = 2 })
		S.warn(P, R, 1.2, c)
		-- la fila di zolle che corre verso il nemico
		local len = (Vector3.new(P.X - A.X, 0, P.Z - A.Z)).Magnitude
		local n = math.clamp(math.floor(len / 3), 3, 9)
		for i = 1, n do
			G.after(0.1 + i * (0.65 / n), function()
				if not S.alive(rec) then
					return
				end
				local at = S.ground(A:Lerp(P, i / n))
				local clod = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.9, 1.8), color = DIRT, mat = "Ground", life = 1.4, cf = CFrame.new(at) })
				S.fade(clod, 1.3)
			end, "uomo_albero")
		end
		-- la gabbia di radici
		G.after(0.8, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.fx("quake", { pos = P, r = R })
			local list = {}
			for i = 1, 6 do
				local a = i / 6 * math.pi * 2
				local base = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
				local rt = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = bark, mat = "Wood", life = 2.2 })
				local leaf = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Grass", life = 2.2 })
				list[i] = { base = base, rt = rt, leaf = leaf }
			end
			local function draw(h, lean)
				for i = 1, #list do
					local r = list[i]
					if r.rt.Parent then
						local top = r.base + UP * h + G.flatDir(r.base, P) * (R * lean)
						r.rt.Size = Vector3.new(math.max(0.2, (top - r.base).Magnitude), 1.1, 1.1)
						r.rt.CFrame = CFrame.lookAt((r.base + top) / 2, top) * CFrame.Angles(0, math.pi / 2, 0)
						r.leaf.CFrame = CFrame.new(top)
					end
				end
			end
			S.anim(0.5, function(a)
				draw(6 * S.ease.back(a), 0.8 * a)
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PRESO!", c = c, size = 1.1 })
				S.hit(me, P, R, 8 * k, { knock = 0, slow = 2, stun = 0.7, fx = item.fx, bag = rec })
			end)
			-- stringono
			G.after(1.1, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.2, function(a)
					draw(6 - a, 0.8 + 0.15 * a)
				end, function()
					S.show("label", P + UP * 6, { tx = "CRIC CROC!", c = bark, size = 0.9 })
					S.show("props", P + UP * 3, { mode = "wedge", c = c, c2 = bark, n = 12, r = 4, size = 0.5 })
					S.hit(me, P, R * 0.8, 6 * k, { knock = 25, up = 12, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.fade(list[i].rt, 0.5)
						S.fade(list[i].leaf, 0.5)
					end
				end)
			end, "uomo_albero")
			S.pose(me.model, "ArmR", CFrame.new(), 0.4)
		end, "uomo_albero")
		G.after(2.8, function()
			me.dig = nil
		end, "uomo_albero")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 34,
				pause = 1.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return roots(me, t, rec)
				end,
			}
		end,
	}
end
