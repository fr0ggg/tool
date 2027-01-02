-- RULLANTE (stella I, shoot): la raffica di sei colpi resta. Al primo colpo e poi ogni quarto, sotto il nemico
-- si stende la PELLE di un rullante gigante, cosparsa di sabbia bianca: "LA SABBIA BALLA!". Le bacchette
-- battono sul bordo e a ogni colpo i granelli saltano e si mettono in fila: prima una croce, poi una stella
-- che si accende (il cerchio e' l'avviso). Al rullo finale, "TRRR-TAN!", i raggi della stella sparano in
-- aria fontane di sabbia e chi ci sta sopra vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 242, 232)
	local SILVER = Color3.fromRGB(190, 195, 205)
	local SAND = Color3.fromRGB(250, 235, 190)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local R = 5

	local function sand(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or SILVER)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local skin = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = item.colors[1] or WHITE, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 2 + 0.8, R * 2 + 0.8), color = c, mat = "Metal", cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local grains, gp = {}, {}
		for i = 1, 12 do
			local a, r = math.random() * math.pi * 2, math.random() * (R - 0.8)
			gp[i] = P + Vector3.new(math.cos(a) * r, 0.45, math.sin(a) * r)
			grains[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SAND, cf = CFrame.new(gp[i]), life = L })
		end
		local bars = {}
		for i = 1, 3 do
			bars[i] = S.part({ size = Vector3.new(0.35, 0.08, R * 2 - 0.6), color = c, neon = true, transp = 1, life = L })
		end
		local sticks, st = {}, { raise = 1 }
		for i = 1, 2 do
			sticks[i] = S.part({ size = Vector3.new(0.25, 0.25, 3), color = WOOD, mat = "Wood", life = L })
		end
		S.loop(function(dt)
			if not skin.Parent then
				return false
			end
			st.raise = math.min(1, st.raise + dt * 4)
			for i = 1, 2 do
				local tip = P + Vector3.new((i == 1) and -R or R, 0.6 + st.raise * 1.6, 0)
				sticks[i].CFrame = CFrame.lookAt(tip + Vector3.new(0, 1.4, 2.4), tip) * CFrame.new(0, 0, -1.5)
			end
			return true
		end, L)
		-- un colpo sul bordo: i granelli saltano verso la figura (n bracci, raggi dei granelli)
		local function beat(arms, radii, word)
			st.raise = 0
			S.show("label", P + UP * 6, { tx = word, c = c, size = 0.8 })
			for i = 1, 12 do
				local arm = (i - 1) % arms
				local ri = radii[math.floor((i - 1) / arms) % #radii + 1]
				local a = arm * math.pi * 2 / arms
				local from, to = gp[i], P + Vector3.new(math.cos(a) * ri, 0.45, math.sin(a) * ri)
				gp[i] = to
				S.fly(grains[i], from, to, 0.3, 1.5)
			end
			for i = 1, 3 do
				local on = i <= arms / 2
				bars[i].Transparency = on and 0.3 or 1
				bars[i].CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, (i - 1) * math.pi * 2 / arms, 0)
			end
		end
		S.say(u.model, "LA SABBIA BALLA!", SAND, 0.8)
		S.warn(P, R, 0.65, c)
		S.seq({
			{ 0.45, function()
				beat(4, { 1.3, 2.6, 3.9 }, "TUM!")
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				beat(6, { 2, 3.9 }, "TUM-TUM!")
				S.hit(u, P, R, 2.5 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
				S.warn(P, R, 0.75, c)
			end },
			{ 1.5, function()
				S.show("glyphs", P + UP * 2, { tx = "trrr", c = c, n = 5, mode = "burst", dur = 0.4 })
				S.anim(0.35, function(a)
					st.raise = (math.floor(a * 10) % 2 == 0) and 0 or 1
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TRRR-TAN!", c = SAND, size = 1.3 })
				for i = 1, 6 do
					local a = (i - 1) * math.pi / 3
					local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3
					S.fx("geyser", { c = SAND, pos = q, r = 1.2 })
				end
				for i = 1, 12 do
					local g = grains[i]
					S.fly(g, gp[i], gp[i] + UP * 7 + (gp[i] - P) * 0.6, 0.5, 2, function()
						S.fade(g, 0.2)
					end)
				end
				S.hit(u, P, R, 8 * k, { knock = 10, up = 18, fx = item.fx, bag = w })
			end },
			{ 2.4, function()
				S.fade(skin, 0.4)
				S.fade(rim, 0.4)
				for i = 1, 3 do
					S.fade(bars[i], 0.3)
				end
				for i = 1, 2 do
					S.fade(sticks[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.rulloT or -10) < 3 then
				return
			end
			w.rulloT = G.now()
			sand(ps, item, w)
		end,
	}
end
