-- FRECCIA DI CUPIDO (stella G, sparo): le frecce normali restano. Al primo tiro e poi ogni quinto, dietro
-- al nemico salta fuori un grande BERSAGLIO A CUORE (rosso, rosa e bianco) e a terra si accende il cerchio
-- rosa. "CENTRO!": parte una freccia d'oro gigante che lo trapassa e lo inchioda al bersaglio, tutto
-- sognante. Poi il bersaglio si gonfia e scoppia in una nuvola di cuori che lo lascia innamorato e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 170)
	local RED = Color3.fromRGB(230, 40, 70)
	local GOLD = Color3.fromRGB(255, 205, 80)

	local function bullseye(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or PINK
		local fxc = G.fxColor(item.fx, c)
		local e = S.enemy(u, 70)
		local dir = S.dir(u, ps.aim)
		local at = e and S.ground(G.pos(e)) or S.front(u, 18, ps.aim)
		if e then
			dir = G.flatDir(G.pos(u), at)
		end
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		-- il bersaglio: tre dischi uno dentro l'altro, girati verso di te
		local face = S.face(at + dir * 3 + UP * 3.5, -dir) * CFrame.Angles(0, math.pi / 2, 0)
		local rings = {}
		local cols = { RED, Color3.new(1, 1, 1), c }
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3 + i * 0.05, 6 - i * 1.6, 6 - i * 1.6), color = cols[i], life = 2.4 })
		end
		S.anim(0.3, function(a)
			for i = 1, 3 do
				if rings[i].Parent then
					rings[i].CFrame = face * CFrame.new(-i * 0.05, -4 * (1 - S.ease.back(a)), 0)
				end
			end
		end)
		S.warn(at, 3.5, 0.6, fxc)
		S.say(u.model, "MIRA AL CUORE...", c, 0.6)
		local arrow = S.part({ size = Vector3.new(0.25, 0.25, 4), color = GOLD, mat = "Metal", life = 2.2 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = RED, neon = true, life = 2.2 })
		local start = G.pos(u) + UP * 1.5 + dir * 2
		local stop = at + dir * 2.6 + UP * 3.5
		arrow.CFrame = CFrame.lookAt(start, start + dir)
		tip.CFrame = CFrame.new(start + dir * 2)
		local seen = {}
		G.after(0.6, function()
			if not u.alive then
				return
			end
			S.show("label", at + UP * 7, { tx = "CENTRO!", c = GOLD })
			local prev = start
			S.anim(0.18, function(a)
				local p = start:Lerp(stop, a)
				if arrow.Parent then
					arrow.CFrame = CFrame.lookAt(p, p + dir)
					tip.CFrame = CFrame.new(p + dir * 2)
				end
				local hits = S.sweep(u, prev, p, 1.8, 7 * k, { knock = 4, stun = 0.8, fx = item.fx, bag = w }, seen)
				for i = 1, #hits do
					S.show("glyphs", hits[i], { tx = "<3", c = c, n = 5, mode = "orbit", dur = 0.8 })
				end
				prev = p
			end)
		end, "cupido freccia")
		G.after(1.0, function()
			if u.alive then
				S.warn(at, 5, 0.6, c)
				S.say(at + UP * 8, "TU-TUM... TU-TUM...", RED, 0.6)
				for i = 1, 3 do
					if rings[i].Parent then
						S.anim(0.55, function(a)
							if rings[i].Parent then
								local s = 1 + a * 0.5 + math.sin(a * 30) * 0.05
								rings[i].Size = Vector3.new(0.3 + i * 0.05, (6 - i * 1.6) * s, (6 - i * 1.6) * s)
							end
						end)
					end
				end
			end
		end, "cupido battito")
		G.after(1.6, function()
			for i = 1, 3 do
				S.remove(rings[i])
			end
			S.fade(arrow, 0.3)
			S.fade(tip, 0.3)
			if not u.alive then
				return
			end
			S.show("label", at + UP * 6, { tx = "SMACK!", c = c, size = 1.3 })
			S.show("confetti", at + UP * 3, { c = c, c2 = RED, n = 20 })
			S.fx("pop", { c = c, pos = at + UP * 3, r = 5 })
			local _, list = S.hit(u, at, 5, 6 * k, { knock = 25, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "charm", 1.5, 1, u)
				S.status(list[i].u, "confuse", 1.5, 1, u)
			end
		end, "cupido scoppio")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return bullseye(ps, item, w)
		end,
	}
end
