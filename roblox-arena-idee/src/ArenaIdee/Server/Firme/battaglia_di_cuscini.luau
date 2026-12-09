-- BATTAGLIA DI CUSCINI (stella R, melee): le cuscinate a raffica che fanno volare via restano. Al primo
-- colpo e poi ogni quattro, "TORRE DI CUSCINI!": dal cielo cadono quattro cuscini uno sopra l'altro proprio
-- sul nemico, "PUF! PUF! PUF! PUF!", e lui sparisce sotto la pila morbida (il cerchio avvisa). Poi arriva
-- il CUSCINONE gigante, lentissimo... atterra in cima, la torre si schiaccia come una molla e "BOING!":
-- lo sbalza in aria, i cuscini volano via da tutte le parti e piovono piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(248, 248, 252)
	local SKY = Color3.fromRGB(150, 205, 245)
	local N = 4

	local function tower(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 2.7
		local pil, y, yaw = {}, {}, {}
		for i = 1, N + 1 do
			local big = i == N + 1
			pil[i] = S.part({ size = big and Vector3.new(5.5, 1.8, 4.2) or Vector3.new(3.4, 1, 2.4), color = (i % 2 == 0) and cB or cW, mat = "Fabric", transp = 1, life = L })
			y[i] = 20
			yaw[i] = math.random() * math.pi
		end
		local st = { squash = 1, on = true }
		S.loop(function(dt, t)
			if not (st.on and pil[1].Parent) then
				return false
			end
			for i = 1, N + 1 do
				local h = (i == N + 1) and 1.8 or 1
				pil[i].Size = Vector3.new(pil[i].Size.X, h * st.squash, pil[i].Size.Z)
				pil[i].CFrame = CFrame.new(P + UP * (y[i] * st.squash + h * st.squash / 2)) * CFrame.Angles(0, yaw[i], math.sin(t * 5 + i) * 0.04)
			end
			return true
		end, L)
		S.say(P + UP * 9, "TORRE DI CUSCINI!", cB, 0.8)
		S.warn(P, 3.5, 0.9, c)
		for i = 1, N do
			G.after(0.15 + (i - 1) * 0.17, function()
				pil[i].Transparency = 0
				local land = (i - 1) * 1
				S.anim(0.35, function(a)
					y[i] = 16 + (land - 16) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (land + 4), { tx = "PUF!", c = cW, size = 0.6 + i * 0.1 })
					S.hit(u, P, 3.5, 1.3 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
				end)
			end, "cuscino cade")
		end
		S.seq({
			{ 1.0, function()
				pil[N + 1].Transparency = 0
				S.say(P + UP * 12, "E ORA... IL CUSCINONE!", cW, 0.8)
				S.warn(P, 4.5, 0.7, c)
				S.anim(0.6, function(a)
					y[N + 1] = 18 + (N - 18) * a
				end)
			end },
			{ 1.6, function()
				S.anim(0.12, function(a)
					st.squash = 1 - 0.5 * a
				end, function()
					S.anim(0.15, function(a)
						st.squash = 0.5 + 0.6 * a
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = "BOING!", c = cB, size = 1.4 })
					S.show("props", P + UP * 3, { c = cW, c2 = cB, n = 12, mode = "wedge" })
					S.hit(u, P, 4.5, 8 * k, { knock = 6, up = 22, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.95, function()
				st.on = false
				for i = 1, N + 1 do
					local a = i * math.pi * 2 / (N + 1)
					local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 8) + UP * 0.5
					S.fly(pil[i], pil[i].Position, to, 0.5, 5, nil, 1)
					S.fade(pil[i], 0.6)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				tower(ps, item)
			end, "battaglia_di_cuscini")
		end,
	}
end
