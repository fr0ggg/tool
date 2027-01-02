-- HANDPAN (stella K, shield): la cupola d'acciaio che para (e fa ding! a ogni colpo) resta. In piu' sopra
-- la tua testa galleggia un handpan grande come un tavolino: un dito batte le sue fossette, "DING...",
-- "DANG...", "DONG...", e ogni nota stacca un'onda d'acciaio che scivola per terra verso il nemico, ognuna
-- da un lato diverso. Le tre onde si incontrano proprio su di lui (il cerchio avvisa): "ARMONIA!", tutto
-- vibra e lui resta intontito; poi l'eco rimbalza fuori e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 160, 170)
	local BRONZE = Color3.fromRGB(205, 140, 70)
	local NOTE = { "DING...", "DANG...", "DONG..." }

	local function song(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[2] or BRONZE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local pan = S.part({ shape = "Ball", size = Vector3.new(6, 1.8, 6), color = item.colors[1] or STEEL, mat = "Metal", life = 3.4 })
		local ding = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.8, 1.6), color = c, mat = "Metal", life = 3.4 })
		local dimp = {}
		for i = 1, 3 do
			dimp[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 0.5, 1.3), color = c, mat = "Metal", life = 3.4 })
		end
		local finger = S.part({ size = Vector3.new(0.5, 1.4, 0.5), color = Color3.fromRGB(235, 190, 150), life = 3.4 })
		local st = { tap = 1, push = 0, glow = 0 }
		S.loop(function(dt, t)
			if not pan.Parent then
				return false
			end
			if not u.alive then
				return false
			end
			local f = CFrame.new(G.pos(u) + UP * (5.5 + math.sin(t * 2) * 0.3)) * CFrame.Angles(0, t * 0.6, 0)
			pan.CFrame = f
			ding.CFrame = f * CFrame.new(0, 0.75, 0)
			for i = 1, 3 do
				local a = (i - 1) * math.pi * 2 / 3
				dimp[i].CFrame = f * CFrame.new(math.cos(a) * 1.9, 0.55, math.sin(a) * 1.9)
				dimp[i].Material = (i == st.tap and st.glow > 0.3) and Enum.Material.Neon or Enum.Material.Metal
			end
			st.glow = st.glow * 0.9
			local tp = dimp[st.tap].Position
			finger.CFrame = CFrame.new(tp + UP * (1.3 - st.push * 0.6))
			return true
		end, 3.4)
		-- tre onde da tre lati, arrivano tutte insieme a 2,1 s
		local base = math.atan2(-d.Z, -d.X)
		local function wave(i, at)
			S.seq({ { at, function()
				if not u.alive then
					return
				end
				st.tap = i
				st.glow = 1
				S.anim(0.16, function(a)
					st.push = math.sin(a * math.pi)
				end)
				S.say(dimp[i], NOTE[i], c, 0.6)
				local a = base + (i - 2) * math.rad(120)
				local from = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 13
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), color = c, neon = true, transp = 0.35, life = 2.5 })
				S.anim(2.1 - at, function(x)
					if ring.Parent then
						local p = from:Lerp(P, x) + UP * 0.3
						local r = 5 - 2 * x + math.sin(x * 30) * 0.3
						ring.Size = Vector3.new(0.3, r, r)
						ring.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.remove(ring)
				end)
			end } })
		end
		wave(1, 0.3)
		wave(2, 0.65)
		wave(3, 1.0)
		S.seq({
			{ 0.9, function()
				S.warn(P, 4, 1.2, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ARMONIA!", c = c, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = c, c2 = STEEL, n = 12 })
				S.shake(P, 0.3)
				S.hit(u, P, 4, 8 * k, { knock = 2, stun = 0.6, slow = 2, fx = item.fx, bag = bag })
				S.warn(P, 7, 0.6, c)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.show("ring", P + UP * 0.3, { c = c, r = 7 })
				S.hit(u, P, 7, 3 * k, { knock = 28, up = 6, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.fade(pan, 0.4)
				S.fade(ding, 0.4)
				S.fade(finger, 0.3)
				for i = 1, 3 do
					S.fade(dimp[i], 0.4)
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
			song(ps, item)
		end,
	}
end
