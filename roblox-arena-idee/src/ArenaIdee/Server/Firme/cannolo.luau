-- CANNOLO (stella F, arma): gli spari di ricotta restano. Al primo colpo e poi ogni quinto una sac a poche
-- compare sopra la mano e riempie un cannolo GIGANTE ("RIPIENO!"), con una ciliegina candita per parte.
-- Poi lo posi di fianco e "ROTOLA!": corre per terra verso il nemico (la corsia d'avviso) lasciando una
-- scia di ricotta che appiccica, e in fondo la cialda si spacca "CRUNCH!" schizzando crema e gocce di cioccolato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(200, 140, 70)
	local CREAM = Color3.fromRGB(255, 250, 235)
	local CHERRY = Color3.fromRGB(230, 60, 60)
	local CHOCO = Color3.fromRGB(80, 50, 30)

	local function bigOne(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CREAM)
		local foe = S.enemy(u, 40)
		local dir = foe and G.flatDir(G.pos(u), G.pos(foe)) or S.dir(u, ps.aim)
		local A = S.ground(G.pos(u) + dir * 3)
		local L = math.clamp(foe and (G.pos(foe) - A).Magnitude + 3 or 18, 10, 26)
		local B = S.ground(A + dir * L)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		-- il cannolo che si riempie davanti a te
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1.6, 1.6) * sz, color = item.colors[1] or SHELL, mat = "Sand", life = 2.4 })
		local ends = {}
		for i = 1, 4 do
			ends[i] = S.part({ shape = "Ball", size = (i <= 2 and Vector3.new(1.5, 1.5, 1.5) or Vector3.new(0.6, 0.6, 0.6)) * sz, color = i <= 2 and (item.colors[2] or CREAM) or CHERRY, transp = i <= 2 and 1 or 0, life = 2.4 })
		end
		local bag = S.part({ shape = "Wedge", size = Vector3.new(0.9, 2, 1.2), color = CREAM, life = 0.8 })
		local roll, pos = 0, A + UP * 2.5
		local function place(lift)
			local cf = CFrame.lookAt(pos + UP * lift, pos + UP * lift + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(roll, 0, 0)
			if tube.Parent then
				tube.CFrame = cf
			end
			for i = 1, 4 do
				local s = (i % 2 == 0) and 1 or -1
				if ends[i].Parent then
					ends[i].CFrame = cf * CFrame.new(s * (i <= 2 and 1.7 or 2.3) * sz, 0, 0)
				end
			end
		end
		S.say(u.model, "RIPIENO!", c, 0.8)
		S.show("meter", A + UP * 5, { tx = "RICOTTA", c = c, dur = 0.6 })
		S.anim(0.6, function(a)
			place(0)
			if bag.Parent then
				bag.CFrame = CFrame.new(pos + UP * 1.8 + side * (math.sin(a * 6) * 1.2)) * CFrame.Angles(math.pi, 0, 0)
			end
			for i = 1, 2 do
				ends[i].Transparency = 1 - a
			end
		end, function()
			S.remove(bag)
		end)
		for i = 1, 3 do
			S.warn(A + dir * (L * i / 3), 3, 0.7, c)
		end
		-- rotola lungo la corsia
		local seen = {}
		local last = A
		S.seq({ { 0.7, function()
			if not u.alive then
				return
			end
			S.say(u.model, "ROTOLA!", SHELL, 0.6)
			local drops = 0
			S.anim(0.9, function(a)
				pos = A:Lerp(B, a) + UP * (0.8 * sz)
				roll = -a * L / (0.8 * sz)
				place(0)
				S.sweep(u, last + UP, pos, 2.2 * sz, 4 * k, { knock = 10, fx = item.fx, bag = w }, seen)
				for v, st in pairs(seen) do
					if st ~= "done" then
						S.status(v, "sticky", 1.5, 1, u)
						seen[v] = "done"
					end
				end
				last = pos
				if a * 6 > drops then
					drops = drops + 1
					S.part({ shape = "Ball", size = Vector3.new(1.6, 0.3, 1.6), color = CREAM, pos = S.ground(pos) + UP * 0.1, life = 2 })
				end
			end, function()
				S.remove(tube)
				for i = 1, 4 do
					S.fly(ends[i], ends[i].Position, S.ground(B + side * ((i % 2 == 0) and 3 or -3) + dir * (i - 2)), 0.5, 3, function()
						S.remove(ends[i])
					end)
				end
				S.show("label", B + UP * 4, { tx = "CRUNCH!", c = SHELL })
				S.show("props", B + UP, { c = CHOCO, c2 = CREAM, n = 12, mode = "cube" })
				S.fx("pop", { pos = B, r = 5, c = CREAM })
				S.hit(u, B, 5, 6 * k, { knock = 30, up = 6, fx = item.fx, bag = w })
			end)
		end } })
		S.seq({ { 0.7, function()
			S.warn(B, 5, 0.9, c)
		end } })
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return bigOne(ps, item, w)
		end,
	}
end
