-- ZEPPE (stella Q, buff): le suole altissime che fanno saltare come molle restano. In piu' accanto al nemico
-- arriva una ZEPPA gigante anni '70 col tacco di vetro: dentro c'e' un acquario con un pesciolino rosso!
-- La scarpa pesta tre volte attorno a lui (ogni pestone ha il suo cerchio) e l'acqua nel tacco sale sempre
-- piu' su, "BLUB!", "BLUB BLUB!". Al terzo pestone l'acqua schizza fuori come una fontana: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 60, 170)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local WATER = Color3.fromRGB(60, 150, 255)
	local FISH = Color3.fromRGB(255, 130, 30)

	local function aquarium(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or PINK
		local cB = item.colors[2] or Color3.fromRGB(255, 220, 60)
		local cw = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local heel = S.part({ size = Vector3.new(3, 3.6, 3.4), color = GLASS, transp = 0.55, life = L })
		local water = S.part({ size = Vector3.new(2.6, 1, 3), color = cw, transp = 0.35, life = L })
		local fish = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = FISH, life = L })
		local tail = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.7, 0.6), color = FISH, life = L })
		local upper = S.part({ size = Vector3.new(3.2, 1.6, 5.6), color = cA, life = L })
		local strap = S.part({ size = Vector3.new(3.4, 0.5, 1), color = cB, neon = true, life = L })
		local st = { pos = P - d * 6, h = 0, lvl = 0.3 }
		S.loop(function(dt, t)
			if not (heel.Parent and u.alive) then
				return false
			end
			local b = S.face(st.pos + UP * st.h, d)
			heel.CFrame = b * CFrame.new(0, 1.8, 1)
			local wl = 0.3 + 2.8 * st.lvl
			water.Size = Vector3.new(2.6, wl, 3)
			water.CFrame = b * CFrame.new(0, 0.15 + wl / 2, 1) * CFrame.Angles(math.sin(t * 9) * 0.08 * st.lvl, 0, 0)
			local fy = math.max(0.6, wl - 0.4)
			local fc = b * CFrame.new(math.sin(t * 3) * 0.7, fy, 1 + math.cos(t * 3) * 0.6) * CFrame.Angles(0, t * 3, 0)
			fish.CFrame = fc
			tail.CFrame = fc * CFrame.new(0, 0, 0.7) * CFrame.Angles(0, math.sin(t * 20) * 0.5, 0)
			upper.CFrame = b * CFrame.new(0, 4.4, -0.6)
			strap.CFrame = b * CFrame.new(0, 5.2, -1.6)
			return true
		end, L)
		S.say(fish, "BLUB?", FISH, 0.6)
		local function stomp(t0, n)
			G.after(t0, function()
				if not (heel.Parent and u.alive) then
					return
				end
				local base = (e and e.alive) and S.ground(G.pos(e)) or P
				local T = base
				if n == 1 then
					T = base + side * 3.5
				elseif n == 2 then
					T = base - side * 3.5
				end
				local r = (n == 3) and 4.2 or 2.8
				S.warn(T, r, 0.55, (n == 3) and cw or cA)
				local p0 = st.pos
				S.anim(0.55, function(a)
					st.pos = p0:Lerp(T - d * 1, a)
					st.h = 6 * math.sin(a * math.pi) * (1 - a * 0.3)
				end, function()
					st.h = 0
					if not u.alive then
						return
					end
					S.fx("thud", { pos = T, r = r })
					S.shake(T, 0.3)
					if n < 3 then
						S.anim(0.3, function(a)
							st.lvl = (n - 1) * 0.35 + 0.35 * a
						end)
						S.say(fish, (n == 1) and "BLUB!" or "BLUB BLUB!", FISH, 0.5)
						S.show("label", T + UP * 7, { tx = "TUMP!", c = cA, size = 0.9 })
						S.hit(u, T, r, 3 * k, { knock = 5, fx = item.fx, bag = bag })
					else
						st.lvl = 1
						S.show("label", T + UP * 9, { tx = "SPLASH!", c = cw, size = 1.5 })
						S.fx("geyser", { c = cw, pos = T, r = 4 })
						S.show("props", T + UP * 6, { c = cw, n = 12, mode = "ball", dur = 0.8 })
						S.hit(u, T, r, 8 * k, { knock = 10, up = 20, slow = 1.5, fx = item.fx, bag = bag })
						S.say(fish, "CHE ONDA!", FISH, 0.8)
					end
				end)
			end, "zeppe pestone")
		end
		stomp(0.2, 1)
		stomp(0.9, 2)
		stomp(1.6, 3)
		G.after(2.6, function()
			for _, p in ipairs({ heel, water, fish, tail, upper, strap }) do
				S.fade(p, 0.35)
			end
		end, "zeppe via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				aquarium(ps, item)
			end, "zeppe")
		end,
	}
end
