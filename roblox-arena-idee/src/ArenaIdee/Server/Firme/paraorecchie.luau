-- PARAORECCHIE (stella L, buff): le orecchie al calduccio che ignorano urli e stordimenti restano. In piu'
-- sopra il nemico cala un paio di PARAORECCHIE GIGANTI e pelosi: "SSST... SILENZIO!". I due pompon si
-- chiudono sulla sua testa come due cuscini ("FLUFF!") e lui non sente piu' niente e gira a vuoto. Poi
-- l'archetto fa da molla: "BOIOING!", si allunga di colpo verso l'alto e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 200)
	local WHITE = Color3.fromRGB(250, 248, 245)
	local NB = 5

	local function muffs(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { y = 16, spread = 2.4, stretch = 0 }
		local all = {}
		local band = {}
		for i = 1, NB do
			band[i] = S.part({ size = Vector3.new(0.6, 0.6, 1), color = c1, mat = "Fabric", life = 3.2 })
			all[#all + 1] = band[i]
		end
		local mL = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3) * sz, color = c2, mat = "Fabric", life = 3.2 })
		local mR = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3) * sz, color = c2, mat = "Fabric", life = 3.2 })
		all[#all + 1] = mL
		all[#all + 1] = mR
		S.loop(function()
			if not mL.Parent then
				return false
			end
			local C = P + UP * (4.2 + st.y)
			local Rb = 1.4 * st.spread * sz
			local prev = nil
			for i = 0, NB do
				local th = math.pi * i / NB
				local q = C + side * math.cos(th) * Rb + UP * math.sin(th) * (Rb + st.stretch)
				if prev then
					local s = band[i]
					s.Size = Vector3.new(0.6 * sz, 0.6 * sz, (q - prev).Magnitude + 0.3)
					s.CFrame = CFrame.lookAt((q + prev) / 2, q, d)
				end
				prev = q
			end
			mL.CFrame = CFrame.new(C - side * Rb)
			mR.CFrame = CFrame.new(C + side * Rb)
			return true
		end, 3.2)
		S.warn(P, 4 * sz, 1.1, c)
		S.say(P + UP * 10, "SSST... SILENZIO!", c1, 1)
		S.anim(0.8, function(a)
			st.y = 16 * (1 - S.ease.out(a))
		end)
		S.seq({
			{ 0.85, function()
				S.anim(0.2, function(a)
					st.spread = 2.4 - 1.5 * a
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FLUFF!", c = c2, size = 1.2 })
				S.show("glyphs", P + UP * 6, { tx = "?", c = c1, n = 5 })
				local _, list = S.hit(u, P, 4 * sz, 6 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 1.5, 1, u)
					S.say(list[n].u.model or P, "EH? COSA?", c1, 1)
				end
				S.warn(P, 3.5 * sz, 0.9, c)
				S.anim(0.85, function(a)
					st.spread = 0.9 + 0.15 * math.sin(a * math.pi * 6)
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "BOIOING!", c = c1, size = 1.3 })
				S.hit(u, P, 3.5 * sz, 7 * k, { knock = 6, up = 38, fx = item.fx, bag = bag })
				S.anim(0.35, function(a)
					st.stretch = 9 * S.ease.back(a)
				end)
				S.anim(0.5, function(a)
					st.y = 7 * a
				end)
			end },
			{ 2.55, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			muffs(ps, item)
		end,
	}
end
