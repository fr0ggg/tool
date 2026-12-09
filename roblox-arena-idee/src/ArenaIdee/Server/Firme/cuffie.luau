-- CUFFIE (stella G, scudo): la bolla che isola resta. In piu' ti spuntano in testa due cuffie enormi,
-- "VOLUME AL MASSIMO!". Poi i due padiglioni si staccano, volano ai lati del nemico piu' vicino e diventano
-- casse; fra loro si alza un equalizzatore di barre luminose che saltano a tempo (il cerchio d'avviso).
-- Tre colpi di basso: "BUM!", "BUM!", "BUM-TSS!", l'ultimo lo fa saltare in aria. Poi "FINE TRACCIA".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local RED = Color3.fromRGB(230, 40, 50)
	local BARS = { Color3.fromRGB(60, 230, 120), Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 70, 70) }

	local function music(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local cb = item.colors[1] or BLACK
		local cr = item.colors[2] or RED
		local c = G.fxColor(item.fx, cr)
		local bag = { item = item }
		local band = S.part({ size = Vector3.new(3.2, 0.35, 0.6), color = cb, life = 3.4 })
		local cups = {}
		for i = 1, 2 do
			cups[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.6, 1.6), color = cr, life = 3.4 })
		end
		local st = { onHead = true }
		S.loop(function()
			if not (st.onHead and u.alive and u.root and band.Parent) then
				return false
			end
			local cf = u.root.CFrame
			band.CFrame = cf * CFrame.new(0, 2.6, 0)
			cups[1].CFrame = cf * CFrame.new(-1.5, 1.6, 0)
			cups[2].CFrame = cf * CFrame.new(1.5, 1.6, 0)
			return true
		end, 1)
		S.say(u.model, "VOLUME AL MASSIMO!", cr, 1)
		S.show("glyphs", u, { tx = "♪♫", c = cr, n = 6, dur = 1 })
		S.seq({ { 0.5, function()
			st.onHead = false
			S.fade(band, 0.3)
			local e = u.alive and S.enemy(u, 45)
			if not e then
				for i = 1, 2 do
					S.fade(cups[i], 0.3)
				end
				return
			end
			local P = S.ground(G.pos(e))
			local f = G.flatDir(G.pos(u), P)
			local s = Vector3.new(-f.Z, 0, f.X)
			S.warn(P, 6, 1.9, c)
			for i = 1, 2 do
				local to = P + s * (i * 2 - 3) * 6.5 + UP * 1.6
				cups[i].Size = Vector3.new(1.4, 3.2, 3.2)
				S.fly(cups[i], cups[i].Position, to, 0.5, 4)
			end
			-- l'equalizzatore: sette barre fra le casse
			local bars = {}
			for j = 1, 7 do
				bars[j] = S.part({ size = Vector3.new(0.9, 1, 0.9), color = BARS[1], neon = true, transp = 0.2, life = 2.3 })
			end
			S.loop(function(dt, t)
				if not bars[1].Parent then
					return false
				end
				for j = 1, 7 do
					local h = 1 + math.abs(math.sin(t * 7 + j * 1.3)) * 5 * (0.5 + 0.5 * math.sin(t * 2.5 + j))
					bars[j].Size = Vector3.new(0.9, h, 0.9)
					bars[j].Color = BARS[math.min(3, math.floor(h / 2.2) + 1)]
					bars[j].CFrame = S.face(P + s * (j - 4) * 1.4 + UP * h / 2, s)
				end
				return true
			end, 2.4)
			local words = { "BUM!", "BUM!", "BUM-TSS!" }
			for n = 1, 3 do
				G.after(0.8 + (n - 1) * 0.5, function()
					if not u.alive then
						return
					end
					for i = 1, 2 do
						if cups[i].Parent then
							S.fx("pulse", { c = c, pos = cups[i].Position, r = 3 })
						end
					end
					S.fx("pulse", { c = c, pos = P + UP, r = 6 })
					S.show("label", P + UP * (5 + n), { tx = words[n], c = cr, size = 0.7 + n * 0.2 })
					S.hit(u, P, 6, 4 * k, { knock = 18, up = (n == 3) and 25 or nil, fx = item.fx, bag = bag })
				end, "cuffie")
			end
			G.after(2.3, function()
				S.say(P + UP * 4, "FINE TRACCIA", cr, 0.9)
				for i = 1, 2 do
					if cups[i].Parent then
						S.fade(cups[i], 0.5)
					end
				end
			end, "cuffie")
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			music(ps, item)
		end,
	}
end
