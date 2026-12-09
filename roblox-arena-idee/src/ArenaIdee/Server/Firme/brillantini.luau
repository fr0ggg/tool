-- BRILLANTINI (stella S, aura): la nuvola di brillantini che non fa vedere niente resta. In piu' sotto il
-- nemico un TUBETTO DI COLLA gigante disegna per terra il contorno di una stella, "SQUIIIZ..." (la riga di
-- colla e il cerchio sono l'avviso). Dall'alto cade una cascata di brillantini che si attacca solo alla
-- colla: la STELLA scintillante si stacca da terra come un adesivo, "STRAPP!", e lo tira su con se'. Poi
-- "FFFU!": un soffio gigante spazza via i brillantini in eccesso e lui vola via insieme alla stella.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 60, 170)
	local GOLD = Color3.fromRGB(250, 205, 70)
	local GLUE = Color3.fromRGB(245, 245, 250)
	local TUBE = Color3.fromRGB(90, 160, 240)
	local NV, RO, RI = 10, 5.5, 2.4

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		-- cardine della stella sul lato verso di te: Z locale = verso di te
		local H = CFrame.fromMatrix(P - d * RO + UP * 0.15, side, UP)
		local V = {}
		for m = 0, NV do
			local r = (m % 2 == 0) and RO or RI
			local a = math.pi / 2 + m * 2 * math.pi / NV
			V[m] = Vector3.new(r * math.cos(a), 0, -RO - r * math.sin(a))
		end
		local edges = {}
		for m = 1, NV do
			edges[m] = S.part({ size = Vector3.new(0.6, 0.2, (V[m] - V[m - 1]).Magnitude + 0.4), color = GLUE, transp = 1, life = L })
		end
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.4, 1.4), color = TUBE, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.8, 0.8), color = GLUE, life = L })
		-- ang = quanto la stella si e' staccata (radianti), off/spin = volo finale
		local st = { ang = 0, off = Vector3.new(), spin = 0, draw = 0 }
		S.loop(function(dt, t)
			if not edges[1].Parent then
				return false
			end
			local F = CFrame.new(st.off) * H * CFrame.Angles(st.ang, 0, 0)
			if st.spin ~= 0 then
				F = CFrame.new(st.off) * H * CFrame.new(0, 0, -RO) * CFrame.Angles(st.ang + st.spin, st.spin * 0.5, 0) * CFrame.new(0, 0, RO)
			end
			for m = 1, NV do
				local a, b = V[m - 1], V[m]
				edges[m].CFrame = F * CFrame.lookAt((a + b) / 2, b)
			end
			if tube.Parent then
				local s = math.min(NV, st.draw * NV)
				local i = math.min(NV - 1, math.floor(s))
				local tip = (H * CFrame.new(V[i]:Lerp(V[i + 1], s - i))).Position
				tube.CFrame = CFrame.new(tip + UP * 1.9) * CFrame.Angles(0, t * 2, 1.2)
				cap.CFrame = CFrame.new(tip + UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
				for m = 1, NV do
					if m <= s then
						edges[m].Transparency = 0
					end
				end
			end
			return u.alive
		end, L)
		S.say(P + UP * 6, "SQUIIIZ...", TUBE, 0.9)
		S.warn(P, RO, 1.3, c)
		S.anim(0.9, function(a)
			st.draw = a
		end)
		S.seq({
			{ 0.95, function()
				S.fade(tube, 0.2)
				S.fade(cap, 0.2)
				S.show("glyphs", P + UP * 9, { tx = "*", c = cP, c2 = cG, mode = "rain", n = 18, r = 6, dur = 0.6 })
				for m = 1, NV do
					S.seq({
						{ m * 0.03, function()
							edges[m].Color = (m % 2 == 0) and cG or cP
							edges[m].Material = Enum.Material.Neon
						end },
					})
				end
			end },
			{ 1.3, function()
				S.anim(0.3, function(a)
					st.ang = S.ease.out(a) * math.pi / 2
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "STRAPP!", c = cG, size = 1 })
				S.hit(u, P, RO, 5 * k, { knock = 0, up = 16, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 1.65, function()
				S.warn(P, RO, 0.65, c)
				S.say(P - d * 9 + UP * 4, "FFFU...", Color3.new(1, 1, 1), 0.6)
			end },
			{ 2.3, function()
				S.fx("cone", { c = Color3.new(1, 1, 1), dir = d, from = P - d * 8 + UP * 2, range = 18 })
				S.show("sparkle", P + UP * 4, { c = cP, n = 14 })
				S.anim(0.5, function(a)
					st.off = d * 14 * a + UP * 6 * math.sin(a * math.pi)
					st.spin = a * 5
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FFFU!", c = Color3.new(1, 1, 1), size = 1.3 })
				S.hit(u, P, RO, 8 * k, { knock = 28, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.85, function()
				for m = 1, NV do
					S.fade(edges[m], 0.35)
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
			G.after(0.2, function()
				go(ps, item)
			end, "brillantini")
		end,
	}
end
