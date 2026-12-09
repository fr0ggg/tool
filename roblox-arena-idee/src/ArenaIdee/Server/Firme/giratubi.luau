-- GIRATUBI (stella Q, melee): le morsicate che stordiscono restano. Al primo colpo e poi ogni quarto
-- sotto il nemico spunta un TUBO arrugginito (il cerchio e' l'avviso) e un giratubi gigante lo azzanna:
-- "CRIK! CRIK! CRIK!", a ogni scatto il tubo si svita verso l'alto e fa saltellare chi ci sta sopra.
-- Al quarto giro il giratubi SCIVOLA, "OPS!", e fa un giro completo come una girandola (anello d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(150, 95, 60)
	local RED = Color3.fromRGB(205, 40, 35)
	local IRON = Color3.fromRGB(110, 115, 125)

	local function twist(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.tuboT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cI = item.colors[2] or IRON
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local life = 3.1
		local pipe = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3, 3), color = RUST, mat = "Metal", life = life })
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.3, 3.3), color = cI, mat = "Metal", life = life })
		end
		local handle = S.part({ size = Vector3.new(0.8, 0.6, 6), color = cR, mat = "Metal", life = life })
		local jawA = S.part({ size = Vector3.new(0.7, 0.9, 2.6), color = cI, mat = "Metal", life = life })
		local jawB = S.part({ size = Vector3.new(0.7, 0.9, 2.2), color = cI, mat = "Metal", life = life })
		local back = S.part({ size = Vector3.new(3.4, 0.9, 0.7), color = cI, mat = "Metal", life = life })
		local nut = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1, 1), color = Color3.fromRGB(230, 200, 90), mat = "Metal", life = life })
		-- h = altezza del tubo, th = giro del giratubi, out = quanto scivola fuori, y = quota della presa
		local st = { h = 0.4, th = 0, out = 0, y = 0.6, spinNut = 0 }
		S.loop(function(dt)
			if not pipe.Parent then
				return false
			end
			pipe.Size = Vector3.new(st.h, 3, 3)
			pipe.CFrame = CFrame.new(P + UP * (st.h / 2)) * CFrame.Angles(0, st.h * 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				local y = math.min(st.h - 0.2, i * 0.9)
				rings[i].CFrame = CFrame.new(P + UP * math.max(0.15, y)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local d = Vector3.new(math.cos(st.th), 0, math.sin(st.th))
			local side = Vector3.new(-d.Z, 0, d.X)
			local C = P + UP * math.max(0.6, st.y) + d * st.out
			handle.CFrame = CFrame.lookAt(C + d * 4.6, C + d * 10)
			jawA.CFrame = CFrame.lookAt(C + side * 1.9 + d * 0.3, C + side * 1.9 + d * 5)
			jawB.CFrame = CFrame.lookAt(C - side * 1.9 + d * 0.1, C - side * 1.9 + d * 5)
			back.CFrame = CFrame.lookAt(C - d * 1.9, C + d * 5)
			st.spinNut = st.spinNut + dt * 6
			nut.CFrame = CFrame.lookAt(C + d * 1.6 + UP * 0.8, C + d * 5) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spinNut, 0, 0)
			return true
		end, life)
		S.say(u.model, "TUBO DURO? CI PENSO IO!", cR, 0.8)
		S.anim(0.3, function(a)
			st.h = 0.4 + 0.8 * S.ease.out(a)
			st.y = st.h - 0.4
		end)
		S.warn(P, 3, 0.6, c)
		for n = 1, 3 do
			local at = 0.6 + (n - 1) * 0.4
			S.seq({ { at, function()
				if not (u.alive and pipe.Parent) then
					return
				end
				local th0, h0 = st.th, st.h
				S.anim(0.16, function(a)
					st.th = th0 + (math.pi / 2) * S.ease.back(a)
					st.h = h0 + 1.1 * a
					st.y = st.h - 0.4
				end)
				S.show("label", P + UP * (st.h + 3), { tx = "CRIK!", c = cR, size = 0.7 + n * 0.1 })
				S.hit(u, P, 3, 3 * k, { knock = 0, up = 14, stun = 0.3, fx = item.fx, bag = bag })
				if n < 3 then
					S.warn(P, 3, 0.5, c)
				end
			end } })
		end
		-- lo scivolone: giro completo come una girandola
		S.seq({
			{ 1.45, function()
				if u.alive and pipe.Parent then
					S.say(pipe, "OPS! SCIVOLA!", cR, 0.6)
					S.warn(P, 6, 0.6, c)
				end
			end },
			{ 2.05, function()
				if not (u.alive and pipe.Parent) then
					return
				end
				local th0 = st.th
				S.anim(0.35, function(a)
					st.th = th0 + math.pi * 2 * a
					st.out = 1.6 * a
					st.y = st.h - 0.4 - (st.h - 0.6) * a
				end)
				S.show("label", P + UP * 6, { tx = "GIRANDOLA!", c = cR, size = 1.1 })
				S.hit(u, P, 6, 8 * k, { knock = 18, stun = 0.6, fx = item.fx, bag = bag })
				S.show("ring", P + UP * 1, { c = c, c2 = cI, r = 6, n = 2 })
			end },
			{ 2.45, function()
				S.fx("thud", { pos = P, r = 2 })
				S.say(P + UP * 3, "CLANG!", cI, 0.5)
				local h0 = st.h
				S.anim(0.4, function(a)
					st.h = math.max(0.1, h0 * (1 - a))
				end)
				S.fade(handle, 0.4)
				S.fade(jawA, 0.4)
				S.fade(jawB, 0.4)
				S.fade(back, 0.4)
				S.fade(nut, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tuboT or 0) then
				return
			end
			twist(ps, item, w)
		end,
	}
end
