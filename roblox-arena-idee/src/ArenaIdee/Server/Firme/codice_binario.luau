-- CODICE BINARIO (stella O, beam): il fiume di 0 e 1 che fulmina resta. Al primo raggio e poi ogni due
-- saltano fuori uno ZERO e un UNO giganti, fatti di cubetti verdi. Lo zero rotola come un cerchione fino
-- al nemico e gli cade attorno come al tiro agli anelli: "0 = SPENTO" (l'anello e' l'avviso). Poi l'uno
-- gli piomba in mezzo dal cielo come un palo: "1 = ACCESO!", scossa verde. I due numeri fanno "CLIC!"
-- come un interruttore e si sbriciolano in cifre.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 255, 120)
	local DARK = Color3.fromRGB(20, 40, 25)
	local NZ = 12

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, cG)
		local L = 3
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local zero = {}
		for i = 1, NZ do
			zero[i] = S.part({ size = Vector3.new(1.1, 1.1, 1.1), color = cG, neon = true, life = L })
		end
		local one = {
			S.part({ size = Vector3.new(1.4, 7, 1.4), color = cG, neon = true, life = L }),
			S.part({ size = Vector3.new(1.4, 1.4, 2.4), color = cG, neon = true, life = L }),
			S.part({ size = Vector3.new(1.4, 1, 3.8), color = DARK, life = L }),
		}
		-- lo zero: pos (centro a terra), ang (rotola), tilt (0 in piedi, 1 sdraiato attorno al nemico)
		local st = { pos = A + d * 3, ang = 0, spd = 0, tilt = 0, oneY = 40 }
		S.loop(function(dt)
			if not zero[1].Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local axB = UP:Lerp(side, st.tilt)
			axB = axB.Magnitude > 0.01 and axB.Unit or UP
			local rx, ry = 2.6 + 1.4 * st.tilt, 4
			local center = st.pos + UP * (4.6 * (1 - st.tilt) + 0.6 * st.tilt)
			for i = 1, NZ do
				local a = st.ang + i * 2 * math.pi / NZ
				zero[i].CFrame = CFrame.new(center + d * math.cos(a) * rx + axB * math.sin(a) * ry)
			end
			local top = CFrame.lookAt(P + UP * st.oneY, P + UP * st.oneY + side)
			one[1].CFrame = top * CFrame.new(0, 3.5, 0)
			one[2].CFrame = top * CFrame.new(0, 6.3, 1.2) * CFrame.Angles(-0.6, 0, 0)
			one[3].CFrame = top * CFrame.new(0, 0.5, 0)
			return true
		end, L)
		S.show("glyphs", A + UP * 4, { tx = "01", c = cG, n = 8, mode = "burst" })
		S.say(A + UP * 7, "ZERO... UNO!", cG, 0.7)
		st.spd = -8
		local from = st.pos
		S.anim(0.7, function(a)
			st.pos = from:Lerp(P, a)
		end)
		S.seq({
			{ 0.7, function()
				st.spd = 0
				S.anim(0.25, function(a)
					st.tilt = S.ease.bounce(a)
				end)
				S.warn(P, 4, 0.95, c)
				S.show("label", P + UP * 5, { tx = "0 = SPENTO", c = DARK, size = 1 })
			end },
			{ 1.0, function()
				st.oneY = 22
				S.anim(0.6, function(a)
					st.oneY = 22 - 22 * a * a
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.oneY = 0
				S.show("label", P + UP * 8, { tx = "1 = ACCESO!", c = cG, size = 1.3 })
				S.show("bolt", P, { c = c })
				S.fx("pulse", { c = c, pos = P, r = 4 })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 9 * k, { knock = 10, stun = 0.7, fx = item.fx, bag = w })
			end },
			{ 1.95, function()
				S.say(P + UP * 9, "CLIC!", cG, 0.6)
			end },
			{ 2.3, function()
				S.show("glyphs", P + UP * 2, { tx = "0101", c = cG, n = 10, mode = "rise" })
				for i = 1, NZ do
					S.fade(zero[i], 0.4)
				end
				for i = 1, 3 do
					S.fade(one[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() - (w.binT or -10) < 3 then
				return
			end
			w.binT = G.now()
			play(ps, item, w)
		end,
	}
end
