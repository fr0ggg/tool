-- ECLISSI LUNARE (stella P, aura): il buio che acceca i nemici e ti rende piu' forte resta. In piu' per terra,
-- da te fino al nemico, si posano quattro LUNE PIENE in fila. L'ombra della Terra le copre una dopo l'altra,
-- luna... mezza... spicchio... e il buio corre verso di lui (e' l'avviso). Quando copre l'ultima, proprio sotto
-- i suoi piedi, "TOTALE!": buio. Poi la luna si accende rosso rame e si alza in piedi, sbalzandolo: "LUNA DI RAME!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(235, 238, 250)
	local COPPER = Color3.fromRGB(200, 80, 45)
	local DARK = Color3.fromRGB(30, 22, 40)
	local NM = 4

	local function phases(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or COPPER
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 3.2 * math.clamp(item.size or 1, 0.8, 1.3)
		local L = 3.4
		local moons, shades, at, rr = {}, {}, {}, {}
		for i = 1, NM do
			local f = 0.25 + 0.75 * (i - 1) / (NM - 1)
			at[i] = S.ground(O:Lerp(P, f))
			rr[i] = (i == NM) and R or (1.2 + i * 0.3)
			moons[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = WHITE, mat = "Slate", life = L })
			shades[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.22, rr[i] * 2, rr[i] * 2), color = cD, transp = 1, life = L })
		end
		-- grow: lune che appaiono; cover[i]: ombra (0 fuori, 1 coperta); red: rame; rise: luna finale in piedi (0..1)
		local st = { grow = 0, cover = { 0, 0, 0, 0 }, red = 0, rise = 0 }
		S.loop(function()
			if not moons[1].Parent then
				return false
			end
			for i = 1, NM do
				local r = rr[i] * st.grow
				local base = CFrame.new(at[i] + UP * 0.12)
				if i == NM then
					base = CFrame.lookAt(at[i] + UP * (0.12 + R * st.rise), at[i] + UP * (0.12 + R * st.rise) + d) * CFrame.Angles(math.pi / 2 * st.rise, 0, 0)
						* CFrame.lookAt(Vector3.new(), d):Inverse() * CFrame.new()
					base = CFrame.new(at[i] + UP * (0.12 + R * st.rise)) * CFrame.fromEulerAnglesYXZ(0, 0, 0)
				end
				moons[i].Size = Vector3.new(0.2, r * 2 + 0.05, r * 2 + 0.05)
				moons[i].Color = WHITE:Lerp(cR, (i == NM) and st.red or 0)
				local tilt = (i == NM) and (math.pi / 2 * st.rise) or 0
				local M = CFrame.lookAt(base.Position, base.Position + side) * CFrame.Angles(tilt, 0, 0)
				moons[i].CFrame = M * CFrame.Angles(0, 0, math.pi / 2)
				local cv = st.cover[i]
				shades[i].Transparency = (cv > 0.01 and st.red < 0.05) and 0.1 or 1
				shades[i].CFrame = M * CFrame.new(0, 0.05, -(1 - cv) * rr[i] * 2) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(P + UP * 6, "LUNA... MEZZA... SPICCHIO...", WHITE, 1)
		S.warn(P, R + 0.5, 1.3, c)
		for i = 1, NM do
			G.after(0.3 + (i - 1) * 0.3, function()
				S.anim(0.3, function(a)
					st.cover[i] = a
				end)
				if i < NM then
					S.show("smoke", at[i] + UP * 0.5, { c = cD, n = 2, r = rr[i] })
				end
			end, "eclissi fase")
		end
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOTALE!", c = cD, size = 1.3 })
				S.show("tint", P, { c = cD, dur = 0.5 })
				local _, list = S.hit(u, P, R + 0.5, 5 * k, { knock = 0, slow = 1.5, stun = 0.4, fx = item.fx, bag = bag })
				S.warn(P, R + 0.8, 0.75, c)
			end },
			{ 1.8, function()
				S.anim(0.4, function(a)
					st.red = a
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.rise = S.ease.back(a)
				end)
				S.show("label", P + UP * 8, { tx = "LUNA DI RAME!", c = cR, size = 1.3 })
				S.show("ring", P + UP * 0.5, { c = cR, r = R + 3, n = 2, dur = 0.5 })
				S.hit(u, P, R + 0.8, 9 * k, { knock = 12, up = 22, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				for i = 1, NM do
					S.fade(moons[i], 0.3)
					S.fade(shades[i], 0.3)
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
			G.after(0.15, function()
				phases(ps, item)
			end, "eclissi_lunare")
		end,
	}
end
