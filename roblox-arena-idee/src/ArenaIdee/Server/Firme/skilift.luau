-- SKILIFT (stella K, force): l'ancora che aggancia e trascina resta. Al primo colpo e poi ogni tre, dal cielo
-- scende un'ancora rossa appesa al suo cavo d'acciaio, "DLIN DLON!", e si abbassa dietro le ginocchia del
-- nemico (cerchio d'avviso). "SI SALE, TIENITI!": la molla lo tira su in alto come in partenza sulla pista, lui
-- penzola un attimo... "FINE CORSA!": l'ancora si sgancia, scatta via e lui ricade nella neve, "POF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 35, 35)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local SNOW = Color3.fromRGB(240, 248, 255)

	local function anchor(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local life = 2.8
		local cable = S.part({ size = Vector3.new(0.12, 1, 0.12), color = cS, mat = "Metal", life = life })
		local spring = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = cS, mat = "Metal", life = life })
		local pole = S.part({ size = Vector3.new(0.3, 3.2, 0.3), color = cR, life = life })
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(2.8, 0.35, 0.35), color = cR, life = life })
		-- il cavo parte da un punto alto, un po' oltre il nemico (verso la "cima" della pista)
		local TOP = P + d * 12 + UP * 34
		local st = { pos = P + d * 6 + UP * 22, swing = 0 }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local bottom = st.pos
			local topOfPole = bottom + UP * 3.2 + d * math.sin(t * 7) * st.swing
			local L = (TOP - topOfPole).Magnitude
			cable.Size = Vector3.new(0.12, 0.12, L)
			cable.CFrame = CFrame.lookAt((TOP + topOfPole) / 2, TOP)
			spring.CFrame = CFrame.lookAt(topOfPole, TOP) * CFrame.Angles(0, math.pi / 2, 0)
			local mid = (bottom + topOfPole) / 2
			pole.CFrame = CFrame.lookAt(mid, topOfPole) * CFrame.Angles(math.pi / 2, 0, 0)
			bar.CFrame = S.face(bottom, d)
			return t < life
		end, life)
		S.show("label", P + UP * 7, { tx = "DLIN DLON!", c = cS, size = 0.9 })
		S.warn(P, 3.2, 0.9, c)
		local from = st.pos
		S.anim(0.8, function(a)
			st.pos = from:Lerp(P - d * 0.6 + UP * 1.6, S.ease.inOut(a))
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SI SALE, TIENITI!", c = cR, size = 1 })
				S.hit(u, P, 3.2, 3 * k, { knock = 0, up = 34, stun = 0.5, fx = item.fx, bag = w })
				local a0 = st.pos
				S.anim(0.5, function(a)
					st.pos = a0:Lerp(P + UP * 10, S.ease.out(a))
					st.swing = 0.6 * a
				end)
			end },
			{ 1.4, function()
				S.say(pole, "FINE CORSA!", cR, 0.6)
				S.warn(P, 4, 0.7, SNOW)
			end },
			{ 1.6, function()
				-- l'ancora si sgancia e scatta via verso l'alto
				st.swing = 1.2
				local a0 = st.pos
				S.anim(0.4, function(a)
					st.pos = a0:Lerp(TOP - UP * 4, a * a)
				end, function()
					S.fade(pole, 0.2)
					S.fade(bar, 0.2)
					S.fade(spring, 0.2)
					S.fade(cable, 0.2)
				end)
				S.show("label", P + UP * 11, { tx = "TWANG!", c = cS, size = 0.8 })
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "POF!", c = SNOW, size = 1.4 })
				S.show("smoke", P + UP, { c = SNOW, n = 8, r = 4 })
				S.show("props", P + UP, { c = SNOW, c2 = SNOW, n = 8, mode = "ball" })
				S.hit(u, P, 4, 7 * k, { knock = 16, slow = 1.5, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			anchor(ps, item, w)
		end,
	}
end
