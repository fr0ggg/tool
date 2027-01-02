-- PIZZA (stella A, arma): la pizza gira sul dito sopra la tua testa spargendo farina (la prima
-- volta con la cinematica), poi la lanci come un disco: rimbalza da un nemico all'altro (ogni
-- salto ha il suo cerchio d'avviso) lasciando fili di mozzarella che li incollano. Quando torna
-- da te, ogni spicchio ti cura.
return function(G, S)
	local FLOUR = Color3.fromRGB(250, 245, 235)
	local MOZZA = Color3.fromRGB(255, 245, 190)
	local UP = Vector3.new(0, 1, 0)

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
		return t
	end

	local function throw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive) then
			return false
		end
		local k = S.mul(item)
		local fx = fxOf(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local crustC = item.colors[1] or Color3.fromRGB(220, 170, 90)
		local sauceC = item.colors[2] or Color3.fromRGB(210, 50, 30)
		local cheeseC = item.colors[3] or MOZZA
		local maxHits = math.clamp(2 + math.floor(item.count or 1), 3, 5)
		item.ready = G.now() + 2.6
		local dir = S.dir(u, ps.aim)

		-- la pizza: crosta, sugo e formaggio (tre dischi)
		local crust = S.part({ size = Vector3.new(0.35, 3.4 * sz, 3.4 * sz), shape = "Cylinder", color = crustC, life = 6 })
		local sauce = S.part({ size = Vector3.new(0.2, 3.0 * sz, 3.0 * sz), shape = "Cylinder", color = sauceC, life = 6 })
		local top = S.part({ size = Vector3.new(0.18, 2.3 * sz, 2.3 * sz), shape = "Cylinder", color = cheeseC, life = 6 })
		local spin = 0
		local function put(p)
			local cf = CFrame.new(p) * CFrame.Angles(0, spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
			crust.CFrame = cf
			sauce.CFrame = cf * CFrame.new(0.15, 0, 0)
			top.CFrame = cf * CFrame.new(0.25, 0, 0.3)
		end
		local function gone()
			for _, p in ipairs({ crust, sauce, top }) do
				if p.Parent then
					S.fade(p, 0.25)
				end
			end
		end

		-- primo bersaglio: chi e' vicino a dove miri, o il nemico piu' vicino
		local aimAt = S.aim(u, ps.aim, 45)
		local near = G.targets(u.team, aimAt, 12)
		local first = (near[1] and near[1].u) or S.enemy(u, 40)
		local firstPos = first and S.ground(G.pos(first)) or S.ground(G.pos(u) + dir * 25)

		-- 1) gira sul dito 0,5 s (avviso sul primo bersaglio)
		S.warn(firstPos, 3 * sz, 0.55, cheeseC)
		S.say(u.model, w.cined and "OPLA'!" or "PIZZA AL VOLO!", MOZZA, 0.7)
		if not w.cined then
			w.cined = true
			local side = Vector3.new(-dir.Z, 0, dir.X)
			S.cine(u, {
				title = "PIZZA VOLANTE!",
				c = MOZZA,
				shots = {
					{ from = G.pos(u) + dir * 4 + side * 2 + UP * 3.5, at = G.pos(u) + UP * 3.2, t = 0.9, fov = 45 },
					{ from = G.pos(u) - dir * 6 + UP * 4, at = firstPos, t = 0.9, fov = 65 },
				},
			})
		end
		local hits = 0
		local done = {}
		local leg
		-- 3) ritorno: segue chi l'ha lanciata, poi cura uno spicchio alla volta
		local function back(from)
			local t0 = 0
			S.anim(0.55, function(a)
				t0 = a
				if not crust.Parent then
					return
				end
				spin = spin + 0.5
				local home = (u.alive and G.pos(u) or from) + UP * 1.5
				put(from:Lerp(home, S.ease.inOut(a)) + UP * (3 * a * (1 - a)))
			end, function()
				gone()
				if u.alive then
					local slices = math.min(8, 2 + hits * 2)
					G.heal(u, slices * 1.5, u)
					S.fx("heal", { amt = slices * 1.5, pos = G.pos(u) + UP * 2 })
					S.say(u.model, "GNAM! " .. slices .. " SPICCHI", MOZZA, 0.9)
				end
			end)
		end
		-- 2) un salto: 0,5 s di volo con il cerchio d'avviso gia' a terra
		leg = function(from, target, to)
			S.anim(0.5, function(a)
				if not crust.Parent then
					return
				end
				spin = spin + 0.6
				put(from:Lerp(to + UP * 1.2, a) + UP * (2.5 * a * (1 - a)))
			end, function()
				if not (crust.Parent and u.alive) then
					gone()
					return
				end
				S.fx("poof", { c = FLOUR, pos = to + UP, r = 2 })
				local n = S.hit(u, to + UP, 3 * sz, 6 * k, { fx = fx, knock = 12, bag = w })
				if n > 0 then
					hits = hits + 1
					local list = G.targets(u.team, to, 3 * sz)
					for i = 1, #list do
						done[list[i].u] = true
						S.status(list[i].u, "glue", 1.2, 1, u)
					end
					S.say(to + UP * 3, "CHE FILANTE!", MOZZA, 0.7)
				end
				-- filo di mozzarella fra un salto e l'altro
				local a0, b0 = from, to + UP * 1.2
				local mid = (a0 + b0) / 2
				local dist = (b0 - a0).Magnitude
				if dist > 1 then
					S.part({ size = Vector3.new(0.18, 0.18, dist), cf = CFrame.lookAt(mid, b0), color = MOZZA, life = 2.2 })
				end
				-- prossimo nemico entro 18 studs non ancora colpito
				local nxt = nil
				if hits < maxHits then
					local cand = G.targets(u.team, to, 18)
					for i = 1, #cand do
						if not done[cand[i].u] then
							nxt = cand[i].u
							break
						end
					end
				end
				if nxt then
					local np = S.ground(G.pos(nxt))
					S.warn(np, 3 * sz, 0.5, cheeseC)
					leg(to + UP * 1.2, nxt, np)
				else
					back(to + UP * 1.2)
				end
			end)
		end
		S.anim(0.55, function(a)
			if crust.Parent and u.alive then
				spin = spin + 0.45
				put(G.pos(u) + UP * (3 + 0.3 * math.sin(a * 12)) + dir * 0.4)
			end
		end, function()
			if not (crust.Parent and u.alive) then
				gone()
				return
			end
			S.fx("poof", { c = FLOUR, pos = G.pos(u) + UP * 3, r = 2 })
			leg(G.pos(u) + UP * 3, first, firstPos)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w then
				return false
			end
			return throw(ps, item, w)
		end,
	}
end
