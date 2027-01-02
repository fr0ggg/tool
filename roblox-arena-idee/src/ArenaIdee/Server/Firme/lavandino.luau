-- LAVANDINO (stella J, shoot): il getto del rubinetto resta. Al primo colpo e poi ogni sesto, attorno al
-- nemico spunta un LAVANDINO GIGANTE col rubinetto a leva sopra la sua testa. La leva va sul blu: "FREDDA!",
-- un getto gelido che rallenta. Poi scatta sul rosso: "BOLLENTE!", acqua fumante che scotta. Intanto il
-- lavandino si riempie fino all'orlo... e "TRABOCCA!": un'onda circolare spazza via chi c'e' dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local COLD = Color3.fromRGB(80, 170, 255)
	local HOT = Color3.fromRGB(255, 90, 60)

	local function sink(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = 4.5 * sz
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local cBasin = item.colors[1] or WHITE
		local cMetal = item.colors[2] or STEEL
		local life = 3.4
		-- la vasca: fondo e sei sponde, che salgono da terra
		local floor = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cBasin, life = life })
		local rim = {}
		for i = 1, 6 do
			rim[i] = S.part({ size = Vector3.new(R * 1.1, 1.6, 0.5), color = cBasin, mat = "Marble", life = life })
		end
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 1.9, R * 1.9), color = COLD, transp = 0.4, life = life })
		-- il rubinetto: colonna dietro, becco sopra il nemico, leva
		local B = P - d * (R + 0.6)
		local pillar = S.part({ size = Vector3.new(0.9, 9, 0.9), cf = CFrame.new(B + UP * 4.5), color = cMetal, mat = "Metal", life = life })
		local spout = S.part({ size = Vector3.new(0.8, 0.8, R + 0.6), cf = S.face(B + d * (R + 0.6) / 2 + UP * 8.6, d), color = cMetal, mat = "Metal", life = life })
		local lever = S.part({ size = Vector3.new(0.4, 0.4, 2.4), color = cMetal, mat = "Metal", life = life })
		local stream = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.9, 0.9), color = COLD, transp = 0.3, neon = true, life = life })
		stream.Transparency = 1
		local st = { rise = 0, lev = 0, lvl = 0 }
		S.loop(function(dt, t)
			if not floor.Parent then
				return false
			end
			local y = -1.4 + 1.4 * st.rise
			floor.CFrame = CFrame.new(P + UP * (0.15 + y)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 6 do
				local a = (i - 0.5) * math.pi / 3
				rim[i].CFrame = CFrame.new(P + UP * (0.8 + y)) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, R * 0.95)
			end
			water.Size = Vector3.new(0.1 + st.lvl * 1.5, R * 1.9, R * 1.9)
			water.CFrame = CFrame.new(P + UP * (0.3 + st.lvl * 0.75 + y)) * CFrame.Angles(0, 0, math.pi / 2)
			lever.CFrame = S.face(B + UP * 9.3, d) * CFrame.Angles(0, st.lev * 0.9, 0) * CFrame.new(0, 0, 1)
			return t < life
		end, life)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(pillar, "APRO L'ACQUA!", COLD, 0.8)
		S.warn(P, R, 0.9, COLD)
		local function pour(col, txt, dmg, opts)
			stream.Color = col
			stream.Transparency = 0.3
			stream.CFrame = CFrame.new(P + UP * 4.4) * CFrame.Angles(0, 0, math.pi / 2)
			S.show("label", P + UP * 7, { tx = txt, c = col, size = 1.1 })
			S.fx("geyser", { c = col, pos = P, r = 2 })
			if u.alive then
				S.hit(u, P, R, dmg * k, opts)
			end
		end
		S.seq({
			{ 0.2, function()
				S.anim(0.25, function(a) st.lev = a end)
			end },
			{ 0.9, function()
				pour(COLD, "FREDDA!", 3, { knock = 0, slow = 2, fx = item.fx, bag = w })
				S.anim(1.6, function(a) st.lvl = a end)
			end },
			{ 1.2, function()
				stream.Transparency = 1
				S.anim(0.25, function(a) st.lev = 1 - 2 * a end)
				S.warn(P, R, 0.8, HOT)
			end },
			{ 2.0, function()
				pour(HOT, "BOLLENTE!", 5, { knock = 4, burn = 1, fx = item.fx, bag = w })
				water.Color = HOT:Lerp(COLD, 0.5)
				S.show("smoke", P + UP * 3, { c = WHITE, n = 8 })
				S.warn(P, R + 3, 0.7, COLD)
			end },
			{ 2.7, function()
				stream.Transparency = 1
				S.show("label", P + UP * 8, { tx = "TRABOCCA!", c = COLD, size = 1.4 })
				S.show("ring", P + UP * 0.5, { c = COLD, r = R + 3, dur = 0.5 })
				S.fx("nova", { c = COLD, pos = P, r = R + 3 })
				if u.alive then
					S.hit(u, P, R + 3, 8 * k, { knock = 40, up = 10, fx = item.fx, bag = w })
				end
				S.fade(water, 0.4)
				S.fade(floor, 0.5)
				S.fade(pillar, 0.5)
				S.fade(spout, 0.5)
				S.fade(lever, 0.5)
				for i = 1, 6 do
					S.fade(rim[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			sink(ps, item, w)
		end,
	}
end
