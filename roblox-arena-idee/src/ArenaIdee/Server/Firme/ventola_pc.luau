-- VENTOLA DEL COMPUTER (stella O, force): il vortice d'aria gelata resta. Al primo uso e poi ogni tre sotto
-- i piedi del nemico spunta dal pavimento una VENTOLA quadrata a pancia in su (il cerchio e' l'avviso). Le
-- pale girano sempre piu' forte, "1200 GIRI"... "9000 GIRI!", attorno salgono anelli di vento e "URAGANO!":
-- il nemico vola in aria. Poi la ventola tossisce, "COFF! TROPPA POLVERE!", e gli spara addosso una palla di
-- polvere grigia: "PUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local BLUE = Color3.fromRGB(70, 170, 255)
	local DUST = Color3.fromRGB(160, 155, 150)

	local function hurricane(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.fanT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or BLACK
		local cN = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local bars = {}
		for i = 1, 4 do
			bars[i] = S.part({ size = Vector3.new(6.4, 0.5, 0.5), color = cF, life = L })
		end
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6), color = cN, neon = true, life = L })
		local blades = {}
		for i = 1, 5 do
			blades[i] = S.part({ size = Vector3.new(2.5, 0.12, 1), color = cF, life = L })
		end
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 6, 6), color = c, transp = 1, life = L })
		end
		local st = { sink = 1.2, rpm = 1, ang = 0, wind = 0 }
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			st.ang = st.ang + dt * st.rpm
			local y = 0.25 - st.sink
			for i = 1, 4 do
				local a = i * math.pi / 2
				local o = Vector3.new(math.cos(a), 0, math.sin(a)) * 3
				bars[i].CFrame = CFrame.new(P + o + UP * y) * CFrame.Angles(0, -a + math.pi / 2, 0)
			end
			hub.CFrame = CFrame.new(P + UP * (y + 0.1)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 5 do
				blades[i].CFrame = CFrame.new(P + UP * (y + 0.1)) * CFrame.Angles(0, st.ang + i * math.pi * 0.4, 0) * CFrame.new(1.7, 0, 0) * CFrame.Angles(0.4, 0, 0)
			end
			for i = 1, 3 do
				local h = ((t * 4 + i * 2) % 6) + 0.5
				local s = 5.5 - h * 0.35
				rings[i].Transparency = 1 - 0.55 * st.wind
				rings[i].Size = Vector3.new(0.2, s, s)
				rings[i].CFrame = CFrame.new(P + UP * h) * CFrame.Angles(0, t * 6, math.pi / 2)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.sink = 1.2 * (1 - S.ease.back(a))
		end)
		S.warn(P, 4.5, 1.2, c)
		S.say(P + UP * 5, "VENTOLA ACCESA", cN, 0.6)
		S.anim(1.2, function(a)
			st.rpm = 1 + 44 * a * a
			st.wind = a
		end)
		local labels = { { 0.35, "1200 GIRI" }, { 0.75, "3800 GIRI" }, { 1.1, "9000 GIRI!" } }
		for i = 1, 3 do
			G.after(labels[i][1], function()
				S.show("label", P + UP * (6 + i), { tx = labels[i][2], c = cN, size = 0.6 + i * 0.15 })
			end, "ventola giri")
		end
		S.seq({
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "URAGANO!", c = c, size = 1.3 })
				S.fx("vortex", { c = c, pos = P, r = 5, time = 0.9 })
				S.hit(u, P, 4.5, 5 * k, { knock = 4, up = 26, fx = item.fx, bag = bag })
			end },
			{ 1.7, function()
				S.say(P + UP * 5, "COFF! TROPPA POLVERE!", DUST, 0.8)
				S.anim(0.4, function(a)
					st.rpm = 45 * (1 - a) + 3
					st.wind = 1 - a
				end)
				S.warn(P, 4, 0.65, DUST)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = DUST, mat = "Fabric", life = 0.9 })
				S.fly(ball, P + UP * 0.5, P + UP * 6, 0.3, 0, function()
					S.fade(ball, 0.3)
				end)
				S.show("label", P + UP * 7, { tx = "PUFF!", c = DUST, size = 1.2 })
				S.show("smoke", P + UP * 2, { c = DUST, n = 8, r = 3 })
				S.hit(u, P, 4, 7 * k, { knock = 10, stun = 0.8, slow = 1.5, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					st.sink = 1.2 * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.fanT or 0) then
				return
			end
			hurricane(ps, item, w)
		end,
	}
end
