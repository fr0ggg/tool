-- CAVIA (stella H, aura): le coccole che curano te e gli amici restano. In piu' sul nemico piu' vicino
-- piomba un cespo di lattuga gigante (cerchio verde = avviso) e tre cavie partono da te in TRENINO, una
-- dietro l'altra, strillando "UIIC UIIC!". Arrivate, la sgranocchiano tutt'intorno ("CRUNCH!") e chi sta
-- sotto la lattuga prende i morsi. Finito il pranzo fanno i saltelli di gioia: colpo finale e ti curano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LETTUCE = Color3.fromRGB(140, 220, 90)
	local LEAF = Color3.fromRGB(80, 170, 60)
	local CREAM = Color3.fromRGB(255, 235, 210)

	local function lunch(ps, item)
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
		local c = G.fxColor(item.fx, LETTUCE)
		local P = S.ground(G.pos(e))
		local start = S.ground(G.pos(u))
		local d = G.flatDir(start, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		S.warn(P, 4, 0.8, c)
		S.say(u.model, "UIIC UIIC!", CREAM, 0.9)
		-- la lattuga cade dal cielo, con tre foglie larghe
		local head = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = LETTUCE, mat = "Grass", life = 3.6 })
		local leaves = {}
		for i = 1, 3 do
			leaves[i] = S.part({ size = Vector3.new(2.4, 0.2, 1.8), color = LEAF, life = 3.6, cf = CFrame.new(P + UP * 20) })
		end
		local function drawLeaves(center, s)
			for i = 1, 3 do
				if leaves[i].Parent then
					local ang = i * math.pi * 2 / 3
					local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
					leaves[i].CFrame = CFrame.lookAt(center + out * 1.2 * s, center + out * 3) * CFrame.Angles(math.rad(35), 0, 0)
				end
			end
		end
		S.fly(head, P + UP * 18, P + UP * 1.7, 0.8, 0, function()
			drawLeaves(P + UP * 1.2, 1)
			S.fx("thud", { pos = P, r = 3 })
			S.show("label", P + UP * 5, { tx = "PLOF!", c = LEAF, size = 1 })
			if u.alive then
				S.hit(u, P, 4, 4 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag })
			end
		end)
		-- il trenino di cavie: zig-zag fino alla lattuga
		local pigs = {}
		for i = 1, 3 do
			local m = S.model(item, { height = 1.3 })
			S.remove(m, 3.8)
			pigs[i] = m
			local from = start - d * (i * 1.6)
			local ang = math.pi + (i - 2) * 0.9
			local to = P + (CFrame.Angles(0, ang, 0):VectorToWorldSpace(d)) * 2.6
			S.place(m, S.face(from, d))
			G.after(0.15 * i, function()
				S.anim(1.1, function(a)
					if m.Parent then
						local p = from:Lerp(to, a) + side * math.sin(a * math.pi * 3) * 1.2
						S.place(m, S.face(S.ground(p), G.flatDir(p, P)))
					end
				end)
			end, "cavia trenino")
		end
		local tiers = { 0.8, 0.6, 0.4 }
		for j = 1, 3 do
			G.after(1.4 + (j - 1) * 0.4, function()
				if not (u.alive and head.Parent) then
					return
				end
				local s = tiers[j]
				head.Size = Vector3.new(3.4, 3.4, 3.4) * s
				head.CFrame = CFrame.new(P + UP * 1.7 * s)
				drawLeaves(P + UP * 1.2 * s, s)
				S.show("label", P + UP * 4, { tx = "CRUNCH!", c = LEAF, size = 0.8 })
				S.show("props", P + UP * 1.5, { mode = "wedge", c = LETTUCE, n = 5, size = 0.3 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			end, "cavia morso")
		end
		G.after(2.4, function()
			if u.alive then
				S.warn(P, 4, 0.5, c)
			end
		end, "cavia avviso")
		G.after(2.9, function()
			S.remove(head)
			for i = 1, 3 do
				S.remove(leaves[i])
			end
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = "POPCORN!", c = CREAM, size = 1.2 })
			S.show("confetti", P + UP * 2, { c = LETTUCE, c2 = CREAM, n = 10 })
			for i = 1, 3 do
				local m = pigs[i]
				if m.Parent then
					local p = S.cf(m).Position
					S.fly(m, p, p, 0.45, 3, nil, 1)
					S.fade(m, 0.6)
				end
			end
			S.hit(u, P, 4, 4 * k, { knock = 20, up = 18, fx = item.fx, bag = bag })
			G.heal(u, 12, u)
			S.fx("heal", { amt = 12, pos = G.pos(u) })
		end, "cavia finale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			lunch(ps, item)
		end,
	}
end
