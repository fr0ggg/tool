-- PAELLERA (stella T, melee): le padellate a 360 gradi che spargono riso restano. Al primo colpo e poi ogni
-- quattro la paellera ti scappa di mano, plana e si posa larga e piatta sotto il nemico, piena di riso giallo,
-- gamberi e piselli: "PAELLA PER TUTTI!" (il cerchio avvisa), "CLANG!". Poi comincia a girare come una
-- giostra, "GIRA, GIRA!", sempre piu' veloce, e a lui gira la testa. Quando va a tutta, "CENTRIFUGA!": riso,
-- gamberi, piselli e nemico schizzano fuori dal bordo tutti insieme (secondo cerchio, piu' largo).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local RICE = Color3.fromRGB(245, 195, 60)
	local SHRIMP = Color3.fromRGB(250, 130, 100)
	local PEA = Color3.fromRGB(110, 190, 70)
	local R = 4.6

	local function spin(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RICE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.7, R * 2, R * 2), color = cS, mat = "Metal", life = L })
		local rice = S.part({ shape = "Cylinder", size = Vector3.new(0.75, R * 2 - 0.6, R * 2 - 0.6), color = cR, mat = "Sand", life = L })
		local handles, bits = {}, {}
		for i = 1, 2 do
			handles[i] = S.part({ size = Vector3.new(1.6, 0.3, 1.2), color = cS, mat = "Metal", life = L })
		end
		for i = 1, 6 do
			local shrimp = (i % 2 == 1)
			bits[i] = {
				p = S.part({ shape = shrimp and "Block" or "Ball", size = shrimp and Vector3.new(1.4, 0.5, 0.6) or Vector3.new(0.6, 0.6, 0.6), color = shrimp and SHRIMP or PEA, life = L }),
				r = 1.4 + (i % 3) * 1.0,
				an = i * 1.05,
			}
		end
		-- pos = centro della paellera, ang = rotazione, vel = velocita' della giostra, free = pezzi in volo
		local st = { pos = G.pos(u) + UP * 3, ang = 0, vel = 0, tilt = 0.6, free = false }
		S.loop(function(dt, t)
			if not rim.Parent then
				return false
			end
			st.ang = st.ang + st.vel * dt
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.tilt, st.ang, 0)
			rim.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			rice.CFrame = cf * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, 0, math.pi / 2)
			handles[1].CFrame = cf * CFrame.new(R + 0.6, 0.2, 0)
			handles[2].CFrame = cf * CFrame.new(-R - 0.6, 0.2, 0)
			if not st.free then
				for i = 1, #bits do
					local b = bits[i]
					b.p.CFrame = cf * CFrame.Angles(0, b.an, 0) * CFrame.new(b.r, 0.55, 0)
				end
			end
			return u.alive
		end, L)
		S.say(P + UP * 7, "PAELLA PER TUTTI!", cR, 0.7)
		S.warn(P, R, 0.75, c)
		local from = st.pos
		S.anim(0.7, function(a)
			st.pos = from:Lerp(P + UP * 0.4, a) + UP * (5 * 4 * a * (1 - a))
			st.tilt = 0.6 * (1 - a)
			st.vel = 6 * (1 - a)
		end)
		S.seq({
			{ 0.75, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLANG!", c = cS, size = 1 })
				S.shake(P, 0.3)
				local _, list = S.hit(u, P, R, 4 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.4, 1, u)
				end
				S.say(P + UP * 7, "GIRA, GIRA!", cR, 0.6)
				S.anim(1.3, function(a)
					st.vel = 2 + 20 * a * a
				end)
			end },
			{ 1.4, function()
				S.show("props", P + UP * 1, { c = cR, n = 6, mode = "ball" })
			end },
			{ 1.45, function()
				S.show("label", P + UP * 7, { tx = "CENTRIFUGA!", c = cR, size = 1.1 })
				S.warn(P, R + 1.6, 0.65, c)
			end },
			{ 2.1, function()
				st.free = true
				for i = 1, #bits do
					local b = bits[i]
					local dir = (b.p.Position - P)
					dir = Vector3.new(dir.X, 0, dir.Z)
					dir = dir.Magnitude > 0.1 and dir.Unit or Vector3.new(1, 0, 0)
					S.fly(b.p, b.p.Position, S.ground(P + dir * 10) + UP * 0.3, 0.5, 3, nil, 2)
					S.fade(b.p, 0.6)
				end
				S.anim(0.7, function(a)
					st.vel = 22 * (1 - a)
				end)
				if not (u.alive and w.item == item) then
					return
				end
				S.show("props", P + UP * 1.5, { c = cR, c2 = SHRIMP, n = 14, mode = "ball" })
				S.hit(u, P, R + 1.6, 8 * k, { knock = 34, up = 8, fx = item.fx, bag = w })
			end },
			{ 2.75, function()
				S.fade(rim, 0.35)
				S.fade(rice, 0.35)
				S.fade(handles[1], 0.35)
				S.fade(handles[2], 0.35)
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
				spin(ps, item, w)
			end, "paellera")
		end,
	}
end
