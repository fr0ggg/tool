-- ANEMOMETRO (stella I, melee): le coppette che girano e fanno volare restano. Al primo colpo e poi ogni
-- quarto, sul nemico si pianta un anemometro gigante: le tre coppe prendono velocita' e la barra del vento
-- sale ("BREZZA..." "VENTO..." "BURRASCA!"), col cerchio d'avviso a terra. Al massimo "FORZA 12!": una
-- colonna d'aria solleva tutti e le tre coppe si staccano e volano via a spirale, colpendo chi trovano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local SKY = Color3.fromRGB(150, 220, 255)

	local function gust(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SKY)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 5 * sz
		local H = 7 * sz
		local P = S.ground(G.pos(e))
		local cupC = item.colors[1] or STEEL
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.5, 0.5), color = item.colors[2] or STEEL, mat = "Metal", life = 2.8 })
		local hub = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cupC, mat = "Metal", life = 2.8 })
		local arms, cups = {}, {}
		for i = 1, 3 do
			arms[i] = S.part({ size = Vector3.new(0.25, 0.25, 2.2 * sz), color = STEEL, mat = "Metal", life = 2.8 })
			cups[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = cupC, mat = "Metal", life = 3.4 })
		end
		local st = { rise = 0, ang = 0, speed = 2, free = false, rad = 2.2 * sz, drop = 0 }
		local seen = {}
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			st.ang = st.ang + dt * st.speed
			local top = P + UP * (H * st.rise)
			pole.CFrame = CFrame.new(P + UP * (H * st.rise - H / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			hub.CFrame = CFrame.new(top)
			for i = 1, 3 do
				local a = st.ang + (i - 1) * math.pi * 2 / 3
				local v = Vector3.new(math.cos(a), 0, math.sin(a))
				if not st.free then
					arms[i].CFrame = CFrame.lookAt(top + v * st.rad / 2, top + v * st.rad)
					cups[i].CFrame = CFrame.new(top + v * st.rad)
				elseif cups[i].Parent then
					local prev = cups[i].Position
					local p = P + v * st.rad + UP * math.max(1.5, H - st.drop)
					cups[i].CFrame = CFrame.new(p)
					if u.alive then
						S.sweep(u, prev, p, 1.2 * sz, 3 * k, { knock = 22, fx = item.fx, bag = w }, seen)
					end
				end
			end
			return t < 3.3
		end, 3.4)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, R, 1.5, c)
		S.show("meter", P + UP * (H + 2), { tx = "VENTO", c = c, dur = 1.3 })
		local words = { "BREZZA...", "VENTO...", "BURRASCA!" }
		for i = 1, 3 do
			G.after(0.25 + (i - 1) * 0.42, function()
				if hub.Parent then
					st.speed = 4 + i * 7
					S.say(hub, words[i], c, 0.45)
					S.show("smoke", P + UP * H, { c = Color3.new(1, 1, 1), n = 2 + i })
				end
			end, "anemometro vento")
		end
		G.after(1.55, function()
			if not (u.alive and hub.Parent) then
				return
			end
			S.show("label", P + UP * (H + 3), { tx = "FORZA 12!", c = c, size = 1.3 })
			S.fx("vortex", { c = c, pos = P, r = R, time = 0.8 })
			S.shake(P, 0.6)
			S.hit(u, P, R, 7 * k, { knock = 8, up = 24, fx = item.fx, bag = w })
			st.free = true
			for i = 1, 3 do
				S.fade(arms[i], 0.2)
			end
			S.anim(0.9, function(a)
				st.rad = 2.2 * sz + (R + 5) * a
				st.drop = (H - 1.5) * a
				st.speed = 24 - 14 * a
			end, function()
				for i = 1, 3 do
					S.fade(cups[i], 0.3)
				end
				S.fade(pole, 0.3)
				S.fade(hub, 0.3)
			end)
		end, "anemometro raffica")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			gust(ps, item, w)
		end,
	}
end
