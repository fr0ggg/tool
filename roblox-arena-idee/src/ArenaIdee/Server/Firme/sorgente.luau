-- SORGENTE (stella J, aura): la fonte fresca che ti cura resta. In piu' sotto il nemico sgorga la FONTE
-- DELLA GIOVINEZZA: una pozza azzurra tra i sassi che fa "BLUB... BLUB..." (il cerchio e' l'avviso). Poi
-- "SPLASH!": uno zampillo lo lancia in aria e lo fa tornare piccolo piccolo come un bebe', col ciuccio:
-- "GUE GUE!". Tre goccioline volano da te: "CHE FRESCHEZZA!", e ti senti ringiovanito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPRING = Color3.fromRGB(110, 210, 240)
	local STONE = Color3.fromRGB(150, 150, 145)
	local PINK = Color3.fromRGB(255, 160, 200)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function youth(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[1] or SPRING)
		local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.4, 0.4), color = c, mat = "Glass", transp = 0.2, life = 2.6 })
		local stones, bubbles = {}, {}
		for i = 1, 6 do
			local a = i * math.pi / 3
			stones[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 0.9, 1.3), color = item.colors[2] or STONE, mat = "Slate", life = 2.6,
				cf = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 0.4) + UP * 0.3) })
		end
		for i = 1, 4 do
			bubbles[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.new(1, 1, 1), mat = "Glass", transp = 0.3, life = 1.1 })
		end
		S.anim(0.3, function(a)
			if pond.Parent then
				local s = math.max(0.4, 2 * R * S.ease.back(a))
				pond.Size = Vector3.new(0.2, s, s)
				pond.CFrame = CFrame.new(P + UP * 0.12) * FLAT
			end
		end)
		S.loop(function(dt, t)
			if not bubbles[1].Parent then
				return false
			end
			for i = 1, 4 do
				local f = (t * 1.5 + i / 4) % 1
				local a = i * 1.7
				bubbles[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R * 0.5) + UP * (0.2 + f * 1.5))
			end
			return true
		end, 1.1)
		S.warn(P, R, 1, c)
		S.say(P + UP * 3, "BLUB... BLUB...", c, 0.8)
		S.say(u.model, "ACQUA MAGICA!", c, 0.7)
		G.after(1, function()
			if not u.alive then
				return
			end
			-- lo zampillo
			local jet = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R, R), color = c, mat = "Glass", transp = 0.25, life = 1.2 })
			S.anim(0.25, function(a)
				local h = math.max(0.2, 10 * S.ease.out(a))
				if jet.Parent then
					jet.Size = Vector3.new(h, R * 0.9, R * 0.9)
					jet.CFrame = CFrame.new(P + UP * (h / 2)) * FLAT
				end
			end, function()
				S.fade(jet, 0.6)
			end)
			S.show("label", P + UP * 8, { tx = "SPLASH!", c = c, size = 1.3 })
			S.fx("geyser", { c = c, pos = P, r = R })
			local _, list = S.hit(u, P, R, 7 * k, { knock = 6, up = 18, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				local v = list[i].u
				if v.alive then
					S.status(v, "shrink", 2.5, 1, u)
					S.show("label", v, { tx = "GUE GUE!", c = PINK, size = 0.9 })
					local paci = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = PINK, neon = true, life = 1.2 })
					S.fly(paci, P + UP * 9, G.pos(v) + UP * 1.5, 0.45, 2, function()
						S.fade(paci, 0.5)
					end)
				end
			end
			-- tre goccioline da chi ha usato la sorgente
			for i = 1, 3 do
				local g = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 1.2, cf = CFrame.new(P + UP * 9) })
				S.fly(g, P + UP * 9, G.pos(u) + UP * 2, 0.5 + i * 0.1, 4, function()
					S.remove(g)
				end)
			end
			G.after(0.75, function()
				if u.alive then
					G.heal(u, 6, u)
					S.say(u.model, "CHE FRESCHEZZA!", c, 0.6)
				end
			end, "sorgente cura")
			G.after(0.9, function()
				S.fade(pond, 0.5)
				for i = 1, #stones do
					S.fade(stones[i], 0.5)
				end
			end, "sorgente fine")
		end, "sorgente zampillo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				youth(ps, item)
			end, "sorgente")
		end,
	}
end
