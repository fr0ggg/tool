-- FORMICOLIO (stella K, aura): le formichine che pizzicano chi ti sta vicino restano. In piu' sopra il
-- nemico compare un PUNTASPILLI gigante a forma di pomodoro: "SPILLI E SPILLETTI!". Sei spilli colorati
-- schizzano fuori e si piantano a terra in cerchio attorno a lui (l'avviso). Poi "BZZZ!": scintille
-- elettriche saltano da spillo a spillo e chi e' dentro sente il formicolio: "GAMBA ADDORMENTATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local STEEL = Color3.fromRGB(205, 205, 215)
	local HEADS = { Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 210, 60), Color3.fromRGB(80, 160, 255),
		Color3.fromRGB(120, 230, 120), Color3.fromRGB(230, 120, 255), Color3.fromRGB(255, 255, 255) }

	local function cushion(ps, item)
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
		local red = item.colors[2] or Color3.fromRGB(220, 40, 40)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 120))
		local P = S.ground(G.pos(e))
		local R = 5 * sz
		local top = P + UP * 9 * sz
		local ball = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4) * sz, color = red, mat = "Fabric", life = 3 })
		local leaf = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.2, 2.2) * sz, color = LEAF, life = 3 })
		local st = { y = 6, spin = 0 }
		S.loop(function(dt, t)
			if st.done or not ball.Parent then
				return false
			end
			st.spin = st.spin + dt * 2
			local cf = CFrame.new(top + UP * st.y) * CFrame.Angles(0, st.spin, 0)
			ball.CFrame = cf
			leaf.CFrame = cf * CFrame.new(0, 1.9 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return t < 3
		end, 3)
		S.anim(0.3, function(a)
			st.y = 6 * (1 - S.ease.out(a))
		end)
		S.say(ball, "SPILLI E SPILLETTI!", red, 0.8)
		local pins = {}
		local a0 = math.random() * math.pi
		for i = 1, 6 do
			G.after(0.3 + i * 0.05, function()
				if not (u.alive and ball.Parent) then
					return
				end
				local a = a0 + i * math.pi / 3
				local spot = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.18, 0.18) * sz, color = STEEL, mat = "Metal", life = 2.6 })
				local head = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6) * sz, color = HEADS[i], life = 2.6 })
				pins[i] = { spot = spot, shaft = shaft, head = head }
				local from = top
				S.anim(0.3, function(t)
					local p = from:Lerp(spot + UP * 1.2 * sz, t) + UP * math.sin(t * math.pi) * 2
					local cf = CFrame.lookAt(p, p + (spot - from).Unit) * CFrame.Angles(0, math.pi / 2, 0)
					local stand = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
					local F = cf:Lerp(stand, t)
					shaft.CFrame = F
					head.CFrame = CFrame.new(p + UP * 1.2 * sz * t)
				end)
			end, "formicolio spillo")
		end
		S.seq({
			{ 0.4, function()
				S.warn(P, R, 1.0, c)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BZZZ!", c = c, size = 1.4 })
				for i = 1, 6 do
					local a, b = pins[i], pins[(i % 6) + 1]
					if a and b then
						S.fx("bolt", { c = c, from = a.spot + UP * 2.4 * sz, to = b.spot + UP * 2.4 * sz })
					end
				end
				S.show("sparkle", P + UP * 1.5, { c = c, n = 12 })
				local _, list = S.hit(u, P, R, 9 * k, { knock = 6, slow = 2, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.say(list[n].u.model or P, "GAMBA ADDORMENTATA!", c, 1)
				end
				S.warn(P, R, 0.6, c)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				for i = 1, 6, 2 do
					local a = pins[i]
					if a then
						S.fx("bolt", { c = c, from = a.spot + UP * 2.4 * sz, to = P + UP * 0.5 })
					end
				end
				S.show("label", P + UP * 6, { tx = "PIZZICA!", c = red, size = 1.1 })
				S.hit(u, P, R, 4 * k, { knock = 14, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				st.done = true
				S.fade(ball, 0.3)
				S.fade(leaf, 0.3)
				for i = 1, 6 do
					if pins[i] then
						S.fade(pins[i].shaft, 0.3)
						S.fade(pins[i].head, 0.3)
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
			cushion(ps, item)
		end,
	}
end
