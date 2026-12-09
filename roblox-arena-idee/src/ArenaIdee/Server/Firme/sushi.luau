-- SUSHI (stella C, arma da lancio): i lanci normali restano. Al primo lancio e poi ogni quarto
-- "GIRA GIRA SUSHI!": davanti a te si srotola un nastro trasportatore con i bordi rossi, le strisce che
-- scorrono e tre piattini di sushi che viaggiano verso il nemico. Chi ci mette piede scivola sul riso e
-- viene portato in fondo al nastro ("SCIVOLO!"). In fondo spunta una pallina verde di wasabi (cerchio
-- d'avviso): scoppia, e chi la prende sputa fuoco dalla bocca ("PICCA!!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BELT = Color3.fromRGB(45, 45, 52)
	local RAIL = Color3.fromRGB(190, 40, 40)
	local STRIPE = Color3.fromRGB(150, 150, 160)
	local WASABI = Color3.fromRGB(120, 200, 60)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local LEN = 22

	local function belt(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local dir = S.dir(u, ps.aim)
		local a = S.ground(G.pos(u) + dir * 3)
		local b = a + dir * LEN
		local base = CFrame.lookAt(a, a + dir) -- -Z = verso il nemico
		item.ready = math.max(item.ready or 0, G.now() + 1.5)

		local parts = {}
		local function add(p)
			parts[#parts + 1] = p
			return p
		end
		local floor = add(S.part({ size = Vector3.new(4, 0.3, 0.1), color = BELT, mat = "Fabric", life = 6 }))
		local railL = add(S.part({ size = Vector3.new(0.4, 0.6, 0.1), color = RAIL, life = 6 }))
		local railR = add(S.part({ size = Vector3.new(0.4, 0.6, 0.1), color = RAIL, life = 6 }))
		local stripes = {}
		for i = 1, 6 do
			stripes[i] = add(S.part({ size = Vector3.new(3.6, 0.05, 0.3), color = STRIPE, life = 6, transp = 1 }))
		end
		local plates = {}
		for i = 1, 3 do
			local m = S.prop("food_dish", "sushi", { item.colors[1], item.colors[2], item.colors[3] }, 1)
			plates[i] = m
		end

		-- il nastro si srotola
		S.anim(0.4, function(t)
			local len = math.max(0.2, LEN * S.ease.out(t))
			local mid = base * CFrame.new(0, 0.15, -len / 2)
			floor.Size = Vector3.new(4, 0.3, len)
			floor.CFrame = mid
			railL.Size = Vector3.new(0.4, 0.6, len)
			railL.CFrame = mid * CFrame.new(-2.1, 0.15, 0)
			railR.Size = Vector3.new(0.4, 0.6, len)
			railR.CFrame = mid * CFrame.new(2.1, 0.15, 0)
		end)
		S.say(base * CFrame.new(0, 3, -LEN / 2), "GIRA GIRA SUSHI!", RAIL, 1.2)
		for i = 1, 4 do
			S.warn(S.ground(a + dir * (i * 5.5 - 2)), 2.6, 0.75, RAIL)
		end

		-- il nastro gira: strisce e piattini scorrono, e chi ci sta sopra scivola
		local told = {}
		local nextTick = 0.75
		S.loop(function(dt, t)
			if not floor.Parent then
				return false
			end
			local shift = (t * 6) % LEN
			for i = 1, 6 do
				local z = ((i - 1) * LEN / 6 + shift) % LEN
				stripes[i].Transparency = 0
				stripes[i].CFrame = base * CFrame.new(0, 0.32, -z)
			end
			for i = 1, 3 do
				local m = plates[i]
				if m.Parent then
					local z = ((i - 1) * LEN / 3 + t * 4) % LEN
					S.place(m, base * CFrame.new(0, 0.35, -z) * CFrame.Angles(0, t * 2 + i, 0))
				end
			end
			if t >= nextTick and t < 3.6 then
				nextTick = nextTick + 0.5
				if u.alive then
					local list = G.targets(u.team, (a + b) / 2, LEN / 2 + 4)
					for j = 1, #list do
						local e = list[j].u
						if G.hitDist(e, a, b) <= 2.2 + (e.radius or 1) then
							S.hitOne(u, e, 2 * k, { knock = 6, slow = 0.6, bag = w })
							G.knock(e, dir * 28)
							if not told[e] then
								told[e] = true
								S.say(G.pos(e) + UP * 3, "SCIVOLO!", STRIPE, 0.9)
							end
						end
					end
				end
			end
			return t < 4.6
		end, 5)

		S.seq({
			{ 2.9, function()
				if not u.alive then
					return
				end
				-- in fondo al nastro sale il wasabi
				S.warn(b, 5, 0.8, WASABI)
				local ball = add(S.part({ size = Vector3.new(1.4, 1.4, 1.4), shape = "Ball", color = WASABI, mat = "Sand", life = 2 }))
				S.anim(0.8, function(t)
					if ball.Parent then
						local s = 1.4 + t * 1.6
						ball.Size = Vector3.new(s, s, s)
						ball.CFrame = CFrame.new(b + UP * (0.8 + t * 1.5 + math.sin(t * 30) * 0.15))
					end
				end, function()
					S.remove(ball)
					S.fx("boom", { pos = b + UP, r = 5, c = WASABI })
					S.show("smoke", b, { c = WASABI, n = 8, r = 4 })
					if not u.alive then
						return
					end
					local _, list = S.hit(u, b, 5, 8 * k, { knock = 25, burn = 2, fx = item.fx, bag = w })
					for j = 1, #(list or {}) do
						local e = list[j].u
						if e.alive then
							local p = G.pos(e) + UP * 1.5
							local look = G.flatDir(G.pos(u), G.pos(e))
							S.fx("cone", { c = FIRE, dir = look, from = p, range = 8 })
							S.say(p + UP * 2, "PICCA!!", FIRE, 1)
						end
					end
				end)
			end },
			{ 4.5, function()
				for i = 1, #parts do
					if parts[i].Parent then
						S.fade(parts[i], 0.5)
					end
				end
				for i = 1, 3 do
					if plates[i].Parent then
						S.fade(plates[i], 0.5)
					end
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return belt(ps, item, w)
		end,
	}
end
