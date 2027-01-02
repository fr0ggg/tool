-- VAPORE (stella J, beam): il getto di vapore bollente resta. Al primo colpo e poi ogni tre sotto il
-- nemico spunta un mucchio di PIETRE ROVENTI da sauna (il cerchio e' l'avviso) e dall'alto arriva un
-- mestolo di legno gigante. Versa un po' d'acqua: "FSSSH!", sbuffo caldo. "ANCORA UN MESTOLO!": lo
-- rituffa, versa una secchiata intera e la colonna di vapore lo spara in alto: "FIIUUUSSSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOT = Color3.fromRGB(255, 120, 40)
	local ROCK = Color3.fromRGB(70, 65, 65)
	local WOOD = Color3.fromRGB(175, 125, 75)
	local STEAM = Color3.fromRGB(240, 240, 245)
	local DROP = Color3.fromRGB(90, 170, 255)

	local function sauna(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, HOT)
		local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local glow = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2 * R, 2 * R), color = c, neon = true, transp = 0.4, life = 3,
			cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local rocks = {}
		for i = 1, 5 do
			local a = i * 1.26
			local off = (i == 5) and Vector3.new(0, 1, 0) or Vector3.new(math.cos(a) * 1.1, 0.4, math.sin(a) * 1.1)
			rocks[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.3, 1.6), color = ROCK, mat = "Slate", life = 3, cf = CFrame.new(P + off) })
		end
		-- il mestolo gira attorno al manico (cardine H)
		local H = P + side * 6.5 + UP * 7
		local st = { sw = 0.6 }
		local handle = S.part({ size = Vector3.new(0.45, 0.45, 6), color = item.colors[2] or WOOD, mat = "Wood", life = 3 })
		local cup = S.part({ shape = "Ball", size = Vector3.new(2, 1.4, 2), color = item.colors[2] or WOOD, mat = "Wood", life = 3 })
		S.loop(function()
			if not cup.Parent then
				return false
			end
			local F = CFrame.lookAt(H, H - side) * CFrame.Angles(st.sw, 0, 0)
			handle.CFrame = F * CFrame.new(0, 0, -3)
			cup.CFrame = F * CFrame.new(0, -0.3, -6.3)
			return true
		end, 3)
		local function pour(n, big)
			S.anim(0.3, function(a)
				st.sw = -0.3 - 0.45 * a
			end)
			for i = 1, n do
				G.after(0.25 + i * 0.05, function()
					if not cup.Parent then
						return
					end
					local s = big and 1 or 0.5
					local dp = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = DROP, mat = "Glass", transp = 0.2, life = 0.6, cf = cup.CFrame })
					S.fly(dp, cup.Position, P + UP * 1.2, 0.25, 0, function()
						S.remove(dp)
					end)
				end, "vapore goccia")
			end
		end
		local function puff(r, dmg, opts, text)
			local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = STEAM, transp = 0.35, life = 1.2, cf = CFrame.new(P + UP * 2) })
			S.anim(0.4, function(a)
				if ball.Parent then
					local s = 1 + r * 2.2 * S.ease.out(a)
					ball.Size = Vector3.new(s, s * 1.4, s)
					ball.CFrame = CFrame.new(P + UP * (1 + s * 0.6))
				end
			end, function()
				S.fade(ball, 0.6)
			end)
			S.show("label", P + UP * 7, { tx = text, c = STEAM, size = 1 + r * 0.06 })
			S.show("smoke", P + UP * 3, { c = STEAM, r = r })
			S.hit(u, P, r, dmg, opts)
		end
		S.warn(P, R, 0.9, c)
		S.say(u.model, "UN PO' DI SAUNA?", c, 0.7)
		S.anim(0.4, function(a)
			st.sw = 0.6 - 0.9 * S.ease.out(a)
		end)
		S.seq({
			{ 0.45, function()
				pour(2, false)
			end },
			{ 0.9, function()
				if u.alive then
					puff(R, 4 * k, { knock = 5, up = 8, fx = item.fx, bag = w }, "FSSSH!")
				end
				st.sw = -0.3
			end },
			{ 1.1, function()
				if not cup.Parent then
					return
				end
				S.say(cup, "ANCORA UN MESTOLO!", WOOD, 0.8)
				S.warn(P, R + 1.5, 1, c)
				S.anim(0.35, function(a)
					st.sw = -0.3 + 0.8 * math.sin(math.pi * a)
				end)
			end },
			{ 1.55, function()
				pour(4, true)
			end },
			{ 2.1, function()
				if u.alive then
					S.shake(P, 1)
					puff(R + 1.5, 8 * k, { knock = 30, up = 16, burn = 1.5, fx = item.fx, bag = w }, "FIIUUUSSSH!")
				end
				S.show("props", P + UP, { mode = "ball", c = ROCK, n = 6, size = 0.5 })
				for i = 1, #rocks do
					S.fade(rocks[i], 0.5)
				end
				S.fade(glow, 0.5)
				S.fade(handle, 0.5)
				S.fade(cup, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			sauna(ps, item, w)
		end,
	}
end
