-- BANJO (stella I, sparo): le tre note a ventaglio restano. Al primo tiro e poi ogni quinto, la PELLE
-- TONDA del banjo, grande come una piattaforma, scivola per terra fino sotto il nemico (cerchio d'avviso),
-- con il cerchio di legno e le viti tutt'intorno. Tre pizzichi veloci, "TWANG! TWANG! TWANG!": la pelle
-- vibra e lo fa saltellare come su un tamburo. Poi l'ultimo accordo, "TWAAANG!", e la pelle lo spara in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HEAD = Color3.fromRGB(245, 235, 210)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local METAL = Color3.fromRGB(200, 200, 210)
	local N = 8

	local function drum(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local head = item.colors[1] or HEAD
		local wood = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
		local P = S.ground(G.pos(e))
		local R = 4.5 * sz
		local skin = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = head, mat = "Fabric", life = 3 })
		local rim, bolts = {}, {}
		for i = 1, N do
			rim[i] = S.part({ size = Vector3.new(0.6, 0.7, 2 * R * math.sin(math.pi / N) + 0.3), color = wood, mat = "Wood", life = 3 })
			bolts[i] = S.part({ size = Vector3.new(0.25, 0.9, 0.25), color = METAL, mat = "Metal", life = 3 })
		end
		local st = { c = S.ground(G.pos(u)), dip = 0 }
		local function draw()
			local C = st.c + UP * 0.3
			skin.CFrame = CFrame.new(C - UP * st.dip) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, N do
				local a0, a1 = (i - 1) * math.pi * 2 / N, i * math.pi * 2 / N
				local A = C + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R
				local B = C + Vector3.new(math.cos(a1), 0, math.sin(a1)) * R
				rim[i].CFrame = CFrame.lookAt((A + B) / 2, B)
				bolts[i].CFrame = CFrame.new(A + (A - C).Unit * 0.4 - UP * 0.1)
			end
		end
		draw()
		S.say(u.model, "ACCORDIAMO!", c, 0.7)
		S.warn(P, R, 1.9, c)
		local from = st.c
		S.anim(0.35, function(a)
			st.c = from:Lerp(P, S.ease.out(a))
			draw()
		end)
		local function pluck(word, dmg, up, big)
			if not (u.alive and skin.Parent) then
				return
			end
			S.show("label", P + UP * (big and 7 or 5), { tx = word, c = c, size = big and 1.3 or 0.8 })
			S.show("glyphs", P + UP * 1.5, { tx = "♪", c = c, n = big and 8 or 3, mode = "rise" })
			S.anim(big and 0.5 or 0.3, function(a)
				st.dip = math.sin(a * math.pi * 3) * (1 - a) * (big and 1.2 or 0.5)
				draw()
			end)
			S.hit(u, P, R, dmg * k, { knock = big and 8 or 0, up = up, stun = big and 0.5 or nil, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.7, function()
				pluck("TWANG!", 2, 12, false)
			end },
			{ 1.05, function()
				pluck("TWANG!", 2, 12, false)
			end },
			{ 1.4, function()
				pluck("TWANG!", 2, 14, false)
				if u.alive then
					S.warn(P, R, 0.55, head)
				end
			end },
			{ 1.95, function()
				pluck("TWAAANG!", 8, 55, true)
				if u.alive then
					S.show("ring", P, { c = c, r = R + 2, dur = 0.5 })
					S.shake(P, 0.3)
				end
			end },
			{ 2.5, function()
				S.fade(skin, 0.4)
				for i = 1, N do
					S.fade(rim[i], 0.4)
					S.fade(bolts[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.pelleT or -10) < 3 then
				return
			end
			w.pelleT = G.now()
			drum(ps, item, w)
		end,
	}
end
