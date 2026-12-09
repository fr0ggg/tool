-- PLESIOSAURO (stella I, mount): scivola via sulla sua scia bagnata come sempre. Ogni tanto si ferma
-- in una pozza e batte le quattro pinne tutte insieme: "FLAP! FLAP!". Davanti a lui si alza un'ONDA con
-- la cresta di schiuma (striscia di cerchi = avviso) che rotola verso il nemico e lo travolge: "SPLASH!",
-- lasciandolo fradicio e lento. Quando l'onda si rompe, un pesce schizza via e lui lo acchiappa al volo
-- col collo lunghissimo: "GLUP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(240, 250, 255)
	local FISH = Color3.fromRGB(255, 150, 60)
	local FLIP = { "LegFL", "LegFR", "LegBL", "LegBR" }

	local function wave(me, t, rec)
		local model = me.model
		if me.waving or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(70, 160, 230))
		local hgt = S.height(model)
		me.waving = true
		S.hold(me, 3)
		local O = S.ground(G.pos(me))
		local d = G.flatDir(O, G.pos(t))
		me.facing = d
		local dist = (Vector3.new(G.pos(t).X, 0, G.pos(t).Z) - Vector3.new(O.X, 0, O.Z)).Magnitude
		local L = math.clamp(dist + 6, 10, 30)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8, 8), color = c, transp = 0.4, life = 3.2,
			cf = CFrame.new(O + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		S.say(model, "FLAP! FLAP!", FOAM, 0.8)
		-- le quattro pinne battono insieme
		for i = 0, 3 do
			G.after(i * 0.2, function()
				if not model.Parent then
					return
				end
				local up = (i % 2 == 0) and 1 or -1
				for j = 1, 4 do
					local sd = (j % 2 == 1) and -1 or 1
					S.pose(model, FLIP[j], CFrame.Angles(0, 0, sd * up * math.rad(-30)), 0.15)
				end
				S.show("smoke", O + d * 2, { c = FOAM, n = 1 })
			end, "plesiosauro pinne")
		end
		for i = 1, 4 do
			S.warn(O + d * (3 + L * (i - 0.5) / 4), 3, 1.0, c)
		end
		-- l'onda: muro d'acqua con la cresta di schiuma, e un pesce sopra
		local W = 7
		local water = S.part({ size = Vector3.new(W, 1, 2.2), color = c, transp = 0.25, life = 3 })
		local foam = S.part({ shape = "Cylinder", size = Vector3.new(W + 0.4, 1.1, 1.1), color = FOAM, life = 3 })
		local fish = S.part({ size = Vector3.new(0.5, 0.7, 1.4), color = FISH, life = 3.2 })
		local st = { h = 0.1, x = 3 }
		local function put()
			local base = O + d * st.x
			local cf = CFrame.lookAt(base, base + d)
			if water.Parent then
				water.Size = Vector3.new(W, st.h, 2.2)
				water.CFrame = cf * CFrame.new(0, st.h / 2, 0)
				foam.CFrame = cf * CFrame.new(0, st.h, -0.6) * CFrame.Angles(0, math.pi / 2, 0)
				fish.CFrame = cf * CFrame.new(1, st.h + 0.8, 0)
			end
		end
		put()
		S.anim(0.9, function(a)
			st.h = 0.1 + 3.4 * S.ease.out(a)
			put()
		end)
		local seen, last = {}, nil
		S.seq({
			-- l'onda rotola verso il nemico
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "VAI, ONDA!", FOAM, 0.6)
				S.anim(0.9, function(a)
					if not (me.alive and S.alive(rec)) then
						return
					end
					st.x = 3 + L * a
					put()
					local p = O + d * st.x + UP * 1.5
					if last then
						local hit = S.sweep(me, last, p, W / 2, 8 * k, { knock = 40, slow = 2, fx = item.fx, bag = rec }, seen)
						for j = 1, #hit do
							S.show("label", G.pos(hit[j]) + UP * 4, { tx = "SPLASH!", c = c, size = 1.2 })
							S.say(hit[j].model, "FRADICIO!", FOAM, 0.8)
						end
					end
					last = p
				end, function()
					S.show("props", O + d * st.x + UP, { c = c, n = 6, mode = "ball" })
					S.anim(0.3, function(a)
						st.h = 3.5 * (1 - a) + 0.1
						put()
					end, function()
						S.remove(water)
						S.remove(foam)
					end)
				end)
			end },
			-- il pesce vola e lui lo acchiappa
			{ 2.25, function()
				if not (fish.Parent and me.alive and model.Parent) then
					return
				end
				local mouth = G.pos(me) + UP * hgt * 0.9 + d * hgt * 0.5
				S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.2)
				S.fly(fish, fish.Position, mouth, 0.5, 5, function()
					S.remove(fish)
					S.say(model, "GLUP!", FISH, 0.7)
					S.pose(model, "Head", CFrame.new(), 0.3)
				end, 2)
				S.fade(pool, 0.6)
			end },
			{ 2.9, function()
				me.waving = nil
				for j = 1, 4 do
					S.pose(model, FLIP[j], CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return wave(me, t, rec)
				end,
			}
		end,
	}
end
