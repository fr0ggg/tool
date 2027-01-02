-- PELLICANO (stella H, force): il beccone che risucchia tutto resta. Alla prima aspirata e poi ogni tre,
-- accanto al nemico spunta da terra un becco di pellicano GIGANTE, spalancato (cerchio = avviso): "GLOMP!"
-- si chiude, la sacca arancione si gonfia con lui dentro e qualche pesce che sguazza ("GLU GLU?"), e il
-- becco si alza. Poi "PTUI!": lo risputa lontano insieme ai pesci, che gli piovono attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAK = Color3.fromRGB(250, 160, 50)
	local POUCH = Color3.fromRGB(255, 190, 110)
	local FISH = Color3.fromRGB(170, 190, 210)

	local function scoop(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local beakC = item.colors[2] or BEAK
		local c = G.fxColor(item.fx, beakC)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local L = 8
		local H0 = P - d * 4.5 -- cerniera del becco, dalla tua parte
		local st = { open = 0, lift = 0 }
		local lower = S.part({ size = Vector3.new(3.4, 0.4, L), color = beakC, life = 2.6 })
		local upper = S.part({ size = Vector3.new(3, 0.5, L), color = beakC, life = 2.6 })
		local pouch = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = POUCH, transp = 0.45, life = 2.6, cf = CFrame.new(P - UP * 3) })
		local function draw()
			if not upper.Parent then
				return
			end
			local hinge = S.face(H0 + UP * (0.3 + st.lift), d)
			lower.CFrame = hinge * CFrame.new(0, 0, -L / 2)
			upper.CFrame = hinge * CFrame.new(0, 0.5, 0) * CFrame.Angles(math.rad(st.open), 0, 0) * CFrame.new(0, 0, -L / 2)
		end
		draw()
		S.anim(0.35, function(a)
			st.open = 65 * S.ease.back(a)
			draw()
		end)
		S.warn(P, 3, 0.8, c)
		S.say(H0 + UP * 4, "AAAAH...", beakC, 0.8)
		S.seq({
			{ 0.8, function()
				S.anim(0.12, function(a)
					st.open = 65 * (1 - a)
					draw()
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "GLOMP!", c = c, size = 1.2 })
				S.hit(u, P, 3, 4 * k, { knock = 0, stun = 1.1, up = 10, fx = item.fx, bag = w })
				S.anim(0.4, function(a)
					st.lift = 2.5 * a
					draw()
					if pouch.Parent then
						pouch.Size = Vector3.new(1, 1, 1) * (1 + 5 * a)
						pouch.CFrame = CFrame.new(P + UP * (st.lift + 1.5))
					end
				end)
				S.say(P + UP * 4, "GLU GLU?", FISH, 0.8)
				S.show("props", P + UP * 3, { mode = "wedge", c = FISH, n = 6, size = 0.4 })
			end },
			{ 1.3, function()
				if u.alive then
					S.warn(P, 3.5, 0.6, c)
				end
			end },
			{ 1.9, function()
				st.open = 70
				draw()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PTUI!", c = c, size = 1.4 })
				S.fx("pop", { pos = P + UP * 3, r = 3, c = POUCH })
				S.hit(u, P, 3.5, 8 * k, { knock = 70, up = 25, fx = item.fx, bag = w })
				local side = Vector3.new(-d.Z, 0, d.X)
				for i = 1, 3 do
					local fish = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.8, 1.6), color = FISH, mat = "Foil", life = 1 })
					S.fly(fish, P + UP * 3, S.ground(P + d * 8 + side * (i - 2) * 3) + UP * 0.4, 0.6, 5, nil, 2)
				end
				S.remove(pouch)
				S.fade(upper, 0.4)
				S.fade(lower, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			scoop(ps, item, w)
		end,
	}
end
