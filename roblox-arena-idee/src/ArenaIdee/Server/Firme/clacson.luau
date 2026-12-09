-- CLACSON (stella I, aura): la clacsonata che fa saltare tutti resta. In piu' dietro al nemico spunta una
-- vecchia trombetta a pera, con la campana d'ottone puntata su di lui: la pera di gomma si schiaccia tre
-- volte, "pep..." "pep..." "PEP!" (cerchio d'avviso). Poi "PEEEEEEP!!!": il nemico fa un salto altissimo
-- per lo spavento ("!!") e ricade stordito con un "TUNF!", mentre la trombetta si sgonfia e fa "pof".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(230, 180, 60)
	local RUBBER = Color3.fromRGB(200, 40, 40)
	local YEL = Color3.fromRGB(255, 220, 40)

	local function honk(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[1] or YEL)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 4.5 * sz
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		-- la trombetta: dietro al nemico, la campana guarda verso di lui
		local base = S.face(P + d * 6 * sz + UP * 3 * sz, -d)
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.6, 0.6) * sz, color = BRASS, mat = "Metal", life = 2.9 })
		local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6) * sz, color = BRASS, mat = "Metal", life = 2.9 })
		local throat = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6) * sz, color = Color3.fromRGB(60, 40, 20), life = 2.9 })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * sz, color = item.colors[2] or RUBBER, life = 2.9 })
		local st = { grow = 0, squeeze = 0, puff = 0 }
		S.loop(function(dt, t)
			if not tube.Parent then
				return false
			end
			local g = math.max(0.05, st.grow)
			local cf = base * CFrame.new(0, 0, 0)
			tube.Size = Vector3.new(3.4, 0.6, 0.6) * sz * g
			tube.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			local bs = (2.6 + st.puff * 2) * sz * g
			bell.Size = Vector3.new(0.5 * sz * g, bs, bs)
			bell.CFrame = cf * CFrame.new(0, 0, -1.8 * sz * g) * CFrame.Angles(0, math.pi / 2, 0)
			throat.Size = Vector3.new(0.6 * sz * g, bs * 0.6, bs * 0.6)
			throat.CFrame = cf * CFrame.new(0, 0, -1.9 * sz * g) * CFrame.Angles(0, math.pi / 2, 0)
			local b = 2 * sz * g * (1 - 0.45 * st.squeeze)
			bulb.Size = Vector3.new(b, b, b)
			bulb.CFrame = cf * CFrame.new(0, 0, 2.4 * sz * g)
			return t < 2.8
		end, 2.9)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.fx("spawn", { c = BRASS, pos = base.Position - UP * 3 * sz, r = 2 })
		S.warn(P, R, 1.35, c)
		local words = { "pep...", "pep...", "PEP!" }
		for i = 1, 3 do
			G.after(0.35 + (i - 1) * 0.33, function()
				if not tube.Parent then
					return
				end
				S.anim(0.18, function(a)
					st.squeeze = math.sin(a * math.pi)
				end)
				S.say(bell, words[i], c, 0.3)
				S.show("ring", bell, { c = c, r = 1 + i, dur = 0.3 })
			end, "clacson pep")
		end
		G.after(1.4, function()
			if not (u.alive and tube.Parent) then
				return
			end
			S.anim(0.35, function(a)
				st.squeeze = 1
				st.puff = math.sin(a * math.pi)
			end)
			S.show("label", P + UP * 7, { tx = "PEEEEEEP!!!", c = c, size = 1.4 })
			S.fx("cone", { c = c, dir = -d, from = bell.Position, range = 9 })
			S.show("shake", P, { r = 14, size = 0.8 })
			local _, list = S.hit(u, P, R, 6 * k, { knock = 4, up = 34, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.show("glyphs", list[i].u, { tx = "!!", c = YEL, n = 4, mode = "burst" })
			end
			S.warn(P, R, 0.75, c)
		end, "clacson spavento")
		G.after(2.15, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 4, { tx = "TUNF!", c = Color3.new(1, 1, 1), size = 1 })
			S.fx("thud", { pos = P, r = R })
			S.hit(u, P, R, 3 * k, { knock = 0, stun = 1, fx = item.fx, bag = bag })
			if tube.Parent then
				S.say(bulb, "pof", RUBBER, 0.5)
				S.fx("poof", { c = BRASS, pos = base.Position, r = 2 })
				S.anim(0.4, function(a)
					st.grow = 1 - a
				end)
			end
		end, "clacson atterraggio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			honk(ps, item)
		end,
	}
end
