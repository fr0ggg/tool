-- SPANDICONCIME (stella Q, shoot): i ventagli di semini restano. Al primo colpo e poi ogni quarto il
-- CARRELLINO SEMINATORE scappa da solo e fa un giro tondo attorno al nemico col disco che gira, "SEMINA IN
-- CORSO!", spruzzandolo di semini (il cerchio e' l'avviso). Dietro di lui spunta un'aiuola tonda di
-- tulipani. Quando il giro si chiude, "AIUOLA FINITA!", i tulipani si piegano verso il centro e sbocciano
-- tutti insieme: "POF!", una nuvola di petali che lancia il nemico in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(240, 130, 40)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local STEM = Color3.fromRGB(70, 170, 70)
	local PETALS = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(255, 220, 70), Color3.fromRGB(190, 110, 255) }
	local NF = 8
	local R = 5.5

	local function spread(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.cartT = G.now() + 2.5
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, PETALS[1])
		local P = S.ground(G.pos(e))
		local a0 = math.atan2(G.pos(u).Z - P.Z, G.pos(u).X - P.X)
		local L = 2.4
		local hopper = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.2, 2.2), color = cO, life = L })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.8, 1.8), color = cB, life = L })
		local wl = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = cB, life = L })
		local wr = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = cB, life = L })
		local flowers = {}
		local st = { ang = a0, spin = 0 }
		S.loop(function(dt)
			if not hopper.Parent then
				return false
			end
			st.spin = st.spin + dt * 25
			local out = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local fwd = Vector3.new(-out.Z, 0, out.X)
			local q = P + out * R + UP * 1.6
			local cf = CFrame.lookAt(q, q + fwd)
			hopper.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			disc.CFrame = cf * CFrame.new(0, -1.1, 0) * CFrame.Angles(0, st.spin, math.pi / 2)
			wl.CFrame = cf * CFrame.new(-1.2, -1, 0) * CFrame.Angles(st.spin * 0.5, 0, 0)
			wr.CFrame = cf * CFrame.new(1.2, -1, 0) * CFrame.Angles(st.spin * 0.5, 0, 0)
			return u.alive
		end, L)
		S.say(hopper, "SEMINA IN CORSO!", cO, 0.8)
		S.warn(P, R, 1.05, c)
		-- un tulipano: gambo + bocciolo che crescono dove passa il carrello
		local function sprout(i)
			local ang = a0 + (i / NF) * math.pi * 2
			local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
			local f = {
				out = out,
				stem = S.part({ size = Vector3.new(0.25, 0.2, 0.25), color = STEM, life = L - 0.2 }),
				bud = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.2, 0.9), color = PETALS[(i % 3) + 1], life = L - 0.2 }),
				h = 0,
				lean = 0,
			}
			flowers[i] = f
			S.anim(0.3, function(a)
				f.h = 2.2 * S.ease.back(a)
			end)
		end
		S.loop(function()
			if not hopper.Parent then
				return false
			end
			for i = 1, NF do
				local f = flowers[i]
				if f and f.stem.Parent then
					local base = P + f.out * (R + 0.6)
					local top = base + UP * f.h - f.out * (f.lean * 2)
					f.stem.Size = Vector3.new(0.25, math.max(0.2, (top - base).Magnitude), 0.25)
					f.stem.CFrame = CFrame.lookAt((base + top) / 2, top) * CFrame.Angles(math.pi / 2, 0, 0)
					f.bud.CFrame = CFrame.new(top + UP * 0.4)
				end
			end
			return u.alive
		end, L)
		local done = 0
		S.anim(1, function(a)
			st.ang = a0 + a * math.pi * 2
			local n = math.floor(a * NF)
			while done < n do
				done = done + 1
				sprout(done)
			end
		end)
		G.after(0.6, function()
			if not u.alive then
				return
			end
			S.show("props", P + UP * 2, { mode = "ball", c = Color3.fromRGB(230, 200, 140), n = 10, size = 0.25 })
			S.hit(u, P, R, 3 * k, { slow = 1.5, knock = 2, fx = item.fx, bag = bag })
		end, "spandiconcime semini")
		G.after(1.05, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 7, "AIUOLA FINITA!", STEM, 0.6)
			S.warn(P, R, 0.55, c)
			S.anim(0.4, function(a)
				for i = 1, NF do
					if flowers[i] then
						flowers[i].lean = a
					end
				end
			end)
		end, "spandiconcime inchino")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			for i = 1, NF do
				local f = flowers[i]
				if f then
					f.bud.Size = Vector3.new(2, 0.6, 2)
				end
			end
			S.show("label", P + UP * 6, { tx = "POF!", c = c, size = 1.3 })
			S.show("confetti", P + UP * 2, { c = PETALS[1], c2 = PETALS[2], n = 30, r = 4 })
			S.hit(u, P, R, 8 * k, { up = 15, knock = 4, fx = item.fx, bag = bag })
		end, "spandiconcime pof")
		G.after(2.1, function()
			for _, p in ipairs({ hopper, disc, wl, wr }) do
				S.fade(p, 0.3)
			end
			for i = 1, NF do
				if flowers[i] then
					S.fade(flowers[i].stem, 0.25)
					S.fade(flowers[i].bud, 0.25)
				end
			end
		end, "spandiconcime fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cartT or 0) then
				return
			end
			G.after(0.1, function()
				spread(ps, item, w)
			end, "spandiconcime")
		end,
	}
end
