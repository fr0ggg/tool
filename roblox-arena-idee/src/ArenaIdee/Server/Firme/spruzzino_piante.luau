-- SPRUZZINO PER PIANTE (stella N, shoot): gli spruzzini in faccia che confondono restano. Al primo colpo
-- e poi ogni tre uno SPRUZZINO GIGANTE vola accanto al nemico e lo scambia per una piantina: "PSS! PSS!
-- PSS!". A ogni spruzzo in testa al nemico spunta una fogliolina in piu'... al terzo il bocciolo si apre
-- di colpo in un girasole enorme, "SBOCCIATO!", che lo sbalza in aria tra i petali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(80, 190, 70)
	local PETAL = Color3.fromRGB(255, 205, 40)
	local MIST = Color3.fromRGB(200, 235, 255)

	local function mist(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(90, 200, 180)
		local c = G.fxColor(item.fx, MIST)
		local st = { leaves = 0, bloom = 0, P = G.pos(e) }
		local bottle = S.part({ size = Vector3.new(1.6, 2.6, 1.6), color = cB, life = 3.1 })
		local trigger = S.part({ size = Vector3.new(0.4, 1, 1.2), color = Color3.fromRGB(240, 240, 240), life = 3.1 })
		local leaves, petals = {}, {}
		for i = 1, 3 do
			leaves[i] = S.part({ size = Vector3.new(0.9, 0.12, 0.5), color = LEAF, mat = "Grass", transp = 1, life = 3.1 })
		end
		for i = 1, 6 do
			petals[i] = S.part({ size = Vector3.new(0.9, 0.15, 2), color = PETAL, transp = 1, life = 3.1 })
		end
		local heart = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = Color3.fromRGB(110, 70, 30), transp = 1, life = 3.1 })
		S.loop(function(dt, t)
			if not bottle.Parent then
				return false
			end
			if e.alive then
				st.P = G.pos(e)
			end
			local d = G.flatDir(G.pos(u), st.P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local B = st.P + side * 3.2 + UP * 3.2
			bottle.CFrame = CFrame.lookAt(B, st.P + UP * 3) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.1)
			trigger.CFrame = bottle.CFrame * CFrame.new(0, 1, -1)
			local head = st.P + UP * 3.2
			for i = 1, 3 do
				local on = st.leaves >= i
				leaves[i].Transparency = on and 0 or 1
				leaves[i].CFrame = CFrame.new(head) * CFrame.Angles(0, i * 2.1 + t, 0) * CFrame.Angles(0.5, 0, 0) * CFrame.new(0, 0.3, -0.5)
			end
			local b = st.bloom
			heart.Transparency = (b > 0) and 0 or 1
			heart.Size = Vector3.new(1, 0.6, 1) * (0.4 + 1.6 * b)
			heart.CFrame = CFrame.new(head + UP * (0.4 + b * 1.5))
			for i = 1, 6 do
				petals[i].Transparency = (b > 0) and 0 or 1
				petals[i].CFrame = CFrame.new(head + UP * (0.4 + b * 1.5)) * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.Angles(-1.4 * (1 - b), 0, 0) * CFrame.new(0, 0, -(0.5 + 1.5 * b))
			end
			return true
		end, 3.1)
		S.say(bottle, "CHE BELLA PIANTINA!", cB, 0.8)
		for i = 1, 3 do
			local L
			G.after(0.1 + (i - 1) * 0.4, function()
				L = S.ground(st.P)
				S.warn(L, 2.8, 0.55, c)
			end, "spruzzino mira")
			G.after(0.65 + (i - 1) * 0.4, function()
				if not (u.alive and w.item == item and L) then
					return
				end
				S.anim(0.1, function(a)
					trigger.Size = Vector3.new(0.4, 1, 1.2 - 0.6 * a)
				end, function()
					trigger.Size = Vector3.new(0.4, 1, 1.2)
				end)
				S.fx("cone", { c = c, dir = G.flatDir(bottle.Position, L), from = bottle.Position, range = 4 })
				S.show("label", L + UP * 5, { tx = "PSS!", c = c, size = 0.8 })
				st.leaves = i
				local _, list = S.hit(u, L, 2.8, 2 * k, { knock = 0, fx = item.fx, bag = w })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1)
				end
			end, "spruzzino pss")
		end
		-- il bocciolo si gonfia (avviso) e sboccia
		G.after(1.5, function()
			if not (u.alive and w.item == item) then
				return
			end
			st.lock = S.ground(st.P)
			S.warn(st.lock, 3.4, 0.6, PETAL)
			S.show("glyphs", st.P + UP * 4, { tx = "*", c = PETAL, mode = "rise", n = 4 })
			S.anim(0.6, function(a)
				st.bloom = 0.15 * a
			end)
		end, "spruzzino bocciolo")
		G.after(2.1, function()
			if not (u.alive and w.item == item) then
				return
			end
			local P = st.lock or S.ground(st.P)
			S.anim(0.2, function(a)
				st.bloom = 0.15 + 0.85 * S.ease.back(a)
			end)
			S.show("label", P + UP * 8, { tx = "SBOCCIATO!", c = PETAL, size = 1.3 })
			S.show("props", P + UP * 4, { mode = "wedge", c = PETAL, c2 = LEAF, n = 12, size = 0.5 })
			S.fx("pop", { c = PETAL, pos = P + UP * 4, r = 3.4 })
			S.hit(u, P, 3.4, 7 * k, { knock = 10, up = 30, fx = item.fx, bag = w })
			G.after(0.7, function()
				S.fade(bottle, 0.3)
				S.fade(trigger, 0.3)
				S.fade(heart, 0.3)
				for i = 1, 6 do
					S.fade(petals[i], 0.3)
				end
				for i = 1, 3 do
					S.fade(leaves[i], 0.3)
				end
			end, "spruzzino via")
		end, "spruzzino girasole")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			mist(ps, item, w)
		end,
	}
end
