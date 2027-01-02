-- MINESTRONE (stella H, aura): la zuppa calda che cura te e chi ti sta vicino resta. In piu' sopra la
-- tua testa galleggia la scodella che bolle: "TUTTI A TAVOLA!", e le verdure saltano fuori una alla volta
-- (carota, pisello, fagiolo, sedano) e piovono sul nemico come piccoli mortai, ognuna col suo cerchio.
-- Poi la scodella vola sopra di lui (cerchio grande) e si rovescia: "BRODO CALDO!", e il resto torna a te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VEG = {
		{ c = Color3.fromRGB(255, 140, 30), shape = "Wedge", s = Vector3.new(0.6, 0.6, 1.6) },
		{ c = Color3.fromRGB(110, 200, 70), shape = "Ball", s = Vector3.new(0.9, 0.9, 0.9) },
		{ c = Color3.fromRGB(150, 90, 50), shape = "Ball", s = Vector3.new(1.1, 0.7, 0.7) },
		{ c = Color3.fromRGB(150, 210, 110), s = Vector3.new(0.5, 0.5, 1.6) },
	}
	local BROTH = Color3.fromRGB(230, 170, 70)

	local function dinner(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
		local bowl = S.model(item, { height = 1.8 })
		S.remove(bowl, 3.8)
		local bpos, follow, flip = G.pos(u) + UP * 5, true, 0
		S.loop(function(dt, t)
			if not (bowl.Parent and u.alive) then
				S.remove(bowl)
				return false
			end
			if follow then
				bpos = G.pos(u) + UP * (5 + math.sin(t * 6) * 0.25)
			end
			S.place(bowl, CFrame.new(bpos) * CFrame.Angles(flip, t, 0))
			return true
		end, 3.8)
		S.say(bowl, "TUTTI A TAVOLA!", item.colors[1] or BROTH, 1)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		for i = 1, 4 do
			G.after(0.1 + (i - 1) * 0.3, function()
				if not (u.alive and bowl.Parent) then
					return
				end
				local v = VEG[i]
				local a = i * math.pi / 2
				local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2)
				S.warn(to, 3, 0.7, v.c)
				local p = S.part({ shape = v.shape, size = v.s * 1.4, color = v.c, life = 1 })
				S.fly(p, bpos + UP, to + UP * 0.5, 0.7, 9, function()
					S.remove(p)
					if not u.alive then
						return
					end
					S.show("label", to + UP * 3, { tx = "PLOF!", c = v.c, size = 0.6 })
					S.fx("pop", { c = v.c, pos = to + UP, r = 2.5 })
					S.hit(u, to, 3, 3 * k, { bag = bag, fx = item.fx, knock = 6 })
				end, 2)
			end, "minestrone verdura")
		end
		-- la scodella vola sopra il nemico e si rovescia
		G.after(1.6, function()
			if not (u.alive and bowl.Parent) then
				return
			end
			follow = false
			local from = bpos
			S.warn(P, R, 0.8, BROTH)
			S.anim(0.5, function(a)
				bpos = from:Lerp(P + UP * 6, S.ease.out(a))
			end)
			G.after(0.8, function()
				if not (u.alive and bowl.Parent) then
					return
				end
				flip = math.pi
				S.show("label", P + UP * 8, { tx = "BRODO CALDO!", c = BROTH, size = 1.2 })
				S.show("glyphs", P + UP * 6, { tx = "o", mode = "rain", r = R, n = 18, c = BROTH, dur = 1 })
				S.show("smoke", P, { c = Color3.fromRGB(240, 240, 240), n = 6, r = R * 0.6 })
				S.hit(u, P, R, 8 * k, { bag = bag, fx = item.fx, knock = 10, slow = 2 })
				-- quel che resta torna a te: un sorso caldo
				local back = bpos
				S.anim(0.6, function(a)
					bpos = back:Lerp(G.pos(u) + UP * 4, a)
				end, function()
					if u.alive then
						G.heal(u, 6, u)
						S.fx("heal", { amt = 6, pos = G.pos(u) })
					end
					if bowl.Parent then
						S.fade(bowl, 0.4)
					end
				end)
			end, "minestrone rovescia")
		end, "minestrone")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				dinner(ps, item)
			end, "minestrone")
		end,
	}
end
