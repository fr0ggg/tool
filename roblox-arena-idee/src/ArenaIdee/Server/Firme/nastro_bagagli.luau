-- NASTRO BAGAGLI (stella P, force): il vortice che fa girare in tondo resta. In piu' attorno al nemico spunta
-- da terra il nastro del ritiro bagagli, con la lucina gialla che lampeggia: "NASTRO 3!". Sopra gira una sola
-- valigia rosa che nessuno ritira: "DI CHI E'?". A ogni giro salta giu' dal nastro e va a chiederlo al nemico
-- ("TUA?", tonfo), poi torna su. Alla fine il nastro accelera e la scaraventa al centro: "NESSUNO LA RITIRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BELT = Color3.fromRGB(35, 35, 40)
	local PINK = Color3.fromRGB(255, 120, 190)
	local AMBER = Color3.fromRGB(255, 200, 40)
	local N = 8
	local R = 5.5

	local function carousel(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.nastroT = G.now() + 5
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BELT
		local cS = item.colors[2] or Color3.fromRGB(190, 195, 205)
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local slats = {}
		for i = 1, N do
			slats[i] = S.part({ size = Vector3.new(3.6, 0.5, 2.2), color = (i % 2 == 0) and cB or cS, mat = "Metal", life = L })
		end
		local post = S.part({ size = Vector3.new(0.4, 4, 0.4), color = cS, mat = "Metal", life = L })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = AMBER, neon = true, life = L })
		local case = S.part({ size = Vector3.new(2.4, 1.7, 1), color = c, life = L })
		local handle = S.part({ size = Vector3.new(1, 0.25, 0.25), color = Color3.fromRGB(60, 60, 60), life = L })
		-- st.rise: il nastro esce da terra; st.ang: giro del nastro; st.hop: 0 = sul nastro, 1 = sul nemico
		local st = { rise = 0, ang = 0, speed = 2.2, hop = 0 }
		S.loop(function(dt, t)
			if not case.Parent then
				return false
			end
			st.ang = st.ang + st.speed * dt
			local y = -1 + 1.6 * st.rise
			for i = 1, N do
				local a = st.ang + (i - 1) * math.pi * 2 / N
				local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * y
				slats[i].CFrame = CFrame.lookAt(p, P + UP * y) * CFrame.Angles(0.25, 0, 0)
			end
			post.CFrame = CFrame.new(P + Vector3.new(R + 2.5, 2 * st.rise - 1, 0))
			lamp.CFrame = CFrame.new(P + Vector3.new(R + 2.5, 4.2 * st.rise - 1, 0))
			lamp.Transparency = (math.floor(t * 6) % 2 == 0) and 0 or 0.7
			local a = st.ang + 0.4
			local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * (y + 1.1)
			local hp = math.sin(st.hop * math.pi) * 3
			local pos = ring:Lerp(P + UP * 1.4, st.hop) + UP * hp
			case.CFrame = CFrame.lookAt(pos, pos + Vector3.new(-math.sin(a), 0, math.cos(a)))
			handle.CFrame = case.CFrame * CFrame.new(0, 1, 0)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.show("label", P + UP * 6, { tx = "NASTRO 3!", c = AMBER, size = 1 })
		S.say(case, "DI CHI E'?", c, 0.8)
		S.warn(P, 3.5, 1.0, c)
		local function hop(t0, text, dmg, opts)
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					S.anim(0.3, function(a)
						st.hop = a
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = text, c = c, size = 1 })
						S.hit(u, P, 3.5, dmg, opts)
						S.anim(0.3, function(a)
							st.hop = 1 - a
						end)
					end)
				end },
			})
		end
		hop(0.75, "TUA?", 4 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
		S.seq({
			{ 1.4, function()
				S.warn(P, 4, 1.1, c)
				S.say(case, "DI CHI E'?!", c, 0.6)
				S.anim(1, function(a)
					st.speed = 2.2 + 7 * a
				end)
			end },
		})
		hop(2.25, "NESSUNO LA RITIRA!", 8 * k, { knock = 20, up = 8, fx = item.fx, bag = bag })
		S.seq({
			{ 2.6, function()
				S.show("props", P + UP * 2, { c = c, n = 8, mode = "cube" })
				S.fx("pulse", { c = AMBER, pos = P, r = 5 })
			end },
			{ 3.0, function()
				for i = 1, N do
					S.fade(slats[i], 0.4)
				end
				for _, p in ipairs({ post, lamp, case, handle }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.nastroT or 0) then
				return
			end
			G.after(0.15, function()
				carousel(ps, item, w)
			end, "nastro_bagagli")
		end,
	}
end
