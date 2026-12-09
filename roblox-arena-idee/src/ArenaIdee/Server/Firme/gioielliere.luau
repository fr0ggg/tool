-- GIOIELLIERE (stella K, shield): la vetrina blindata che rimanda i colpi resta. In piu' sul nemico cade un
-- ANELLO d'oro gigante, che gli si posa attorno ai piedi girando (cerchio d'avviso). Dall'anello si alzano
-- quattro griffe e si chiudono su di lui come su una pietra: "CLIC! INCASTONATO!". Sopra gli si posa una
-- gemma celeste che gira, si accende tutta e lampeggia: "BLING!", un lampo di luce che sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local GEM = Color3.fromRGB(140, 210, 255)

	local function setStone(ps, item)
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
		local cG = item.colors[2] or GOLD
		local gemC = G.fxColor(item.fx, item.colors[1] or GEM)
		local P = S.ground(G.pos(e))
		local R = 3.4
		local T = 3.2
		local st = { y = 14, spin = 0, lean = -0.5, prong = 0, gy = 16 }
		local segs, prongs = {}, {}
		for i = 1, 10 do
			segs[i] = S.part({ size = Vector3.new(0.7, 0.8, 2.3), color = cG, mat = "Metal", life = T })
		end
		for i = 1, 4 do
			prongs[i] = S.part({ size = Vector3.new(0.5, 4, 0.5), color = cG, mat = "Metal", life = T })
		end
		local gem = S.part({ size = Vector3.new(2.2, 2.2, 2.2), color = gemC, mat = "Glass", transp = 0.15, life = T })
		S.loop(function(dt, t)
			if not gem.Parent then
				return false
			end
			local O = P + UP * (0.4 + st.y)
			for i = 1, 10 do
				local a = st.spin + i * math.pi * 2 / 10
				local q = O + Vector3.new(math.cos(a), 0, math.sin(a)) * R
				segs[i].CFrame = CFrame.lookAt(q, q + Vector3.new(-math.sin(a), 0, math.cos(a)))
			end
			for i = 1, 4 do
				local a = st.spin + i * math.pi / 2
				local q = O + Vector3.new(math.cos(a), 0, math.sin(a)) * R
				local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
				local h = 4 * st.prong
				prongs[i].Size = Vector3.new(0.5, math.max(0.1, h), 0.5)
				prongs[i].CFrame = CFrame.fromMatrix(q, tang, UP) * CFrame.Angles(st.lean, 0, 0) * CFrame.new(0, h / 2, 0)
			end
			gem.CFrame = CFrame.new(P + UP * st.gy) * CFrame.Angles(math.pi / 4, t * 3, math.pi / 4)
			return true
		end, T)
		S.say(P + UP * 9, "UN GIOIELLO!", cG, 0.8)
		S.warn(P, R + 0.4, 1.2, cG)
		S.anim(0.5, function(a)
			st.y = 14 * (1 - S.ease.bounce(a))
			st.spin = a * 6
		end)
		S.seq({
			{ 0.55, function()
				S.fx("thud", { pos = P, r = R })
				S.anim(0.4, function(a)
					st.prong = S.ease.back(a)
				end)
			end },
			{ 1.0, function()
				S.anim(0.2, function(a)
					st.lean = -0.5 + 0.95 * a
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLIC! INCASTONATO!", c = cG, size = 1 })
				S.hit(u, P, R + 0.4, 7 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = bag })
				S.warn(P, R + 1.6, 1.1, gemC)
				S.anim(0.5, function(a)
					st.gy = 16 - 9.5 * S.ease.out(a)
				end)
			end },
			{ 1.8, function()
				gem.Material = Enum.Material.Neon
				S.show("sparkle", P + UP * 6.5, { c = gemC, n = 14 })
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "BLING!", c = gemC, size = 1.4 })
				S.flash(P + UP * 5, gemC, 10)
				S.fx("nova", { c = gemC, pos = P + UP, r = R + 1.6 })
				S.hit(u, P, R + 1.6, 5 * k, { knock = 26, up = 12, fx = item.fx, bag = bag })
				S.anim(0.2, function(a)
					st.lean = 0.45 - 0.95 * a
				end)
			end },
			{ 2.6, function()
				for i = 1, 10 do
					S.fade(segs[i], 0.4)
				end
				for i = 1, 4 do
					S.fade(prongs[i], 0.4)
				end
				S.fade(gem, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			setStone(ps, item)
		end,
	}
end
