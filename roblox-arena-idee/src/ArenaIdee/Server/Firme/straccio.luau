-- STRACCIO (stella N, melee): le tre strofinate rapidissime che rallentano restano. Al primo colpo e poi
-- ogni quarto i due stracci vecchi volano sotto i piedi del nemico come le PATTINE per lucidare il
-- pavimento della nonna: "METTI LE PATTINE!". Lui e' costretto a pattinare: "ZIG!" di qua, "ZAG!" di la'
-- (i cerchi a terra avvisano), finche' il pavimento brilla troppo e "SCIVOLONE!": parte a gambe all'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(175, 175, 180)
	local SHINE = Color3.fromRGB(240, 250, 255)

	-- colpisce chi e' nel cerchio (center, r) ma lo spinge come se il colpo venisse da "from"
	local function push(u, center, r, from, dmg, opts)
		local R = (center - from).Magnitude + r
		local skip = {}
		local list = S.targets(u.team, from, R)
		for i = 1, #list do
			local t = list[i].u
			local tp = G.pos(t)
			if Vector3.new(tp.X - center.X, 0, tp.Z - center.Z).Magnitude - (t.radius or 0) > r then
				skip[t] = true
			end
		end
		opts.skip = skip
		S.hit(u, from, R, dmg, opts)
	end

	local function skate(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.pattineT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or GREY
		local cB = item.colors[2] or Color3.fromRGB(70, 110, 200)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.7
		local pads = {
			S.part({ size = Vector3.new(1.4, 0.25, 2.4), color = cA, mat = "Fabric", life = L }),
			S.part({ size = Vector3.new(1.4, 0.25, 2.4), color = cA, mat = "Fabric", life = L }),
		}
		local hem = {
			S.part({ size = Vector3.new(1.5, 0.27, 0.3), color = cB, life = L }),
			S.part({ size = Vector3.new(1.5, 0.27, 0.3), color = cB, life = L }),
		}
		-- pos = dove stanno le pattine; stride = passo avanti/indietro delle due pattine
		local st = { pos = G.pos(u) + UP * 2, stride = 0, fly = true }
		S.loop(function(dt, t)
			if st.done or not pads[1].Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local p = st.pos + side * 0.9 * s + d * st.stride * s
				local cf = CFrame.lookAt(p, p + d)
				if st.fly then
					cf = cf * CFrame.Angles(0, t * 12 * s, 0)
				end
				pads[i].CFrame = cf
				hem[i].CFrame = cf * CFrame.new(0, 0, -1.1)
			end
			return true
		end, L)
		S.say(u.model, "METTI LE PATTINE!", cB, 0.7)
		S.warn(P, 4.5, 0.65, c)
		local from = st.pos
		S.anim(0.6, function(a)
			st.pos = from:Lerp(P + UP * 0.15, a) + UP * 5 * math.sin(a * math.pi)
		end, function()
			st.fly = false
		end)
		-- tre passi: centro del colpo, dove va la spinta, testo, danno
		local P2 = P + side * 3
		local steps = {
			{ 0.65, P, P - side * 3, "ZIG!", 3, 0.55, P2, 4.5 },
			{ 1.25, P2, P2 + side * 3, "ZAG!", 3, 0.65, P, 5.5 },
		}
		for i = 1, 2 do
			local s = steps[i]
			S.seq({ { s[1], function()
				if not (u.alive and pads[1].Parent) then
					return
				end
				S.show("label", s[2] + UP * 5, { tx = s[4], c = cB, size = 0.9 })
				S.show("sparkle", s[2] + UP, { c = SHINE, n = 6 })
				push(u, s[2], 4.5, s[3], s[5] * k, { knock = 9, slow = 1.5, fx = item.fx, bag = bag })
				S.warn(s[7], s[8], s[6], c)
				local a0 = st.pos
				S.anim(0.4, function(a)
					st.pos = a0:Lerp(s[7] + UP * 0.15, a)
					st.stride = math.sin(a * math.pi * 2) * 0.8
				end)
			end } })
		end
		S.seq({
			{ 1.9, function()
				if not (u.alive and pads[1].Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SCIVOLONE!", c = cB, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = SHINE, n = 14 })
				push(u, P, 5.5, P - d * 4, 6 * k, { knock = 24, up = 12, stun = 0.7, slow = 2, fx = item.fx, bag = bag })
				st.done = true
				for i = 1, 2 do
					local p = pads[i]
					S.fly(p, p.Position, S.ground(P + d * 7 + side * (i == 1 and 3 or -3)) + UP * 0.2, 0.5, 5)
					S.fade(p, 0.6)
					S.fade(hem[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.pattineT or 0) then
				return
			end
			skate(ps, item, w)
		end,
	}
end
