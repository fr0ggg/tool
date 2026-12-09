-- RIDERE (stella D, potere): l'aura della ridarella resta. In piu' scoppi a ridere e dalla bocca
-- escono due grosse palle gialle "AH!" che rimbalzano: ognuna cade su un nemico (cerchio giallo),
-- chi viene preso ride "AHAHAH!" e la palla rimbalza da lui su un suo compagno vicino (contagio),
-- fino a tre rimbalzi. Se non c'e' nessun altro, rimbalza ancora sullo stesso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 220, 60)
	local ORANGE = Color3.fromRGB(255, 150, 40)

	local function hop(u, item, bag, ball, from, t, left, seen)
		if not (ball.Parent and t and t.alive and u.alive) then
			if ball.Parent then
				S.fade(ball, 0.3)
			end
			return
		end
		local k = S.mul(item)
		local land = S.ground(G.pos(t))
		S.warn(land, 3, 0.6, SUN)
		S.fly(ball, from, land + UP * 1.3, 0.6, 6, function()
			if not (ball.Parent and u.alive) then
				return
			end
			S.say(land + UP * 3, "AH!", ORANGE, 0.6)
			S.fx("pop", { pos = land + UP, r = 3, c = SUN })
			local _, list = S.hit(u, land, 3, 4 * k, { knock = 20, stun = 0.5, fx = item.fx, bag = bag })
			seen[t] = true
			for i = 1, #list do
				local o = list[i].u
				seen[o] = true
				S.say(G.pos(o) + UP * 4, "AHAHAH!", SUN, 0.8)
				S.show("glyphs", o, { tx = "AH", c = SUN, n = 4, mode = "rise" })
			end
			if left <= 0 then
				S.fade(ball, 0.3)
				return
			end
			-- contagio: un compagno vicino non ancora preso, se no di nuovo il primo
			local near = G.targets(u.team, land, 18)
			local nextT = nil
			for i = 1, #near do
				if not seen[near[i].u] then
					nextT = near[i].u
					break
				end
			end
			if not nextT and near[1] then
				nextT = near[1].u
			end
			hop(u, item, bag, ball, land + UP * 1.3, nextT, left - 1, seen)
		end, 2)
	end

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local s = math.clamp(2.4 * (item.size or 1), 1.8, 4)
		S.say(u.model, "AHAHAHAH!", SUN, 1)
		S.show("glyphs", u, { tx = "AH", c = SUN, n = 6, mode = "burst" })
		for b = 0, 1 do
			S.seq({ { 0.3 + b * 0.45, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 40)
				if not e then
					return
				end
				local mouth = G.pos(u) + UP * 1.5 + S.dir(u) * 1.5
				local ball = S.part({ size = Vector3.new(s, s, s), shape = "Ball", color = (b == 0) and SUN or ORANGE, neon = true, pos = mouth, life = 5 })
				S.say(ball, "AH!", ORANGE, 0.5)
				hop(u, item, bag, ball, mouth, e, 2, {})
			end } })
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
