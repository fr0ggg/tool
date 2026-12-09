-- LUCCIOLE IN BARATTOLO (stella N, shoot): le lucciole che inseguono i nemici escono come sempre. Al primo
-- colpo e poi ogni quattro pero' si gioca AL CONTRARIO: sei lucciole fanno un girotondo di luci attorno al
-- nemico (il cerchio e' l'avviso) e dal cielo scende un BARATTOLO GIGANTE capovolto: "PRESO!". Dentro le
-- lucciole lampeggiano sempre piu' forte, "BLINK!" "BLINK!", poi il barattolo si alza e loro schizzano
-- fuori tutte insieme in un lampo di luce: "BUONANOTTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(255, 240, 120)
	local GLASS = Color3.fromRGB(200, 235, 245)
	local LID = Color3.fromRGB(190, 60, 50)
	local N = 6

	local function jar(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GLOW
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local R = 3.4
		local st = { r = R, blink = 0, rise = 14, on = true }
		local flies = {}
		local from = u.root.Position + UP
		for i = 1, N do
			flies[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cG, neon = true, life = 3 })
		end
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(6, R * 2.2, R * 2.2), color = GLASS, mat = "Glass", transp = 0.65, life = 3 })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 2.3, R * 2.3), color = LID, mat = "Metal", life = 3 })
		S.loop(function(dt, tt)
			if not glass.Parent then
				return false
			end
			for i = 1, N do
				if flies[i].Parent then
					local an = i * math.pi * 2 / N + tt * 4
					local ring = P + Vector3.new(math.cos(an) * st.r, 2 + math.sin(tt * 7 + i) * 0.6, math.sin(an) * st.r)
					flies[i].Position = from:Lerp(ring, S.ease.out(math.clamp(tt * 2, 0, 1)))
					flies[i].Transparency = (st.blink > 0 and math.sin(tt * st.blink + i) > 0.3) and 0.8 or 0
				end
			end
			glass.CFrame = CFrame.new(P + UP * (3 + st.rise)) * CFrame.Angles(0, 0, math.pi / 2)
			lid.CFrame = CFrame.new(P + UP * (6.3 + st.rise)) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, 3)
		S.warn(P, R, 0.75, c)
		S.show("label", P + UP * 5, { tx = "GIROTONDO!", c = cG, size = 0.8 })
		local function alive()
			return u.alive and w.item == item
		end
		-- il barattolo cade: PRESO!
		G.after(0.75, function()
			if not alive() then
				return
			end
			S.anim(0.18, function(a)
				st.rise = 14 * (1 - a * a)
				st.r = R - a * 1.2
			end, function()
				S.show("label", P + UP * 8, { tx = "PRESO!", c = LID, size = 1.2 })
				S.fx("thud", { pos = P, r = R })
				S.hit(u, P, R, 4 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = w })
				st.blink = 12
			end)
		end, "barattolo cade")
		for j = 1, 2 do
			G.after(1.15 + j * 0.45, function()
				if not alive() then
					return
				end
				st.blink = 12 + j * 10
				S.show("label", P + UP * (5 + j), { tx = "BLINK!", c = cG, size = 0.8 })
				S.flash(P + UP * 2, cG, R)
				S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = w })
			end, "barattolo lampi")
		end
		-- si alza e le lucciole schizzano fuori
		G.after(2.3, function()
			if not alive() then
				return
			end
			st.blink = 0
			S.anim(0.35, function(a)
				st.rise = 12 * a
				st.r = (R - 1.2) + a * 6
			end)
			S.show("label", P + UP * 6, { tx = "BUONANOTTE!", c = cG, size = 1.2 })
			S.show("sparkle", P + UP * 2, { c = cG, n = 12 })
			S.show("flash", P, { c = cG, r = 10 })
			S.hit(u, P, R + 0.6, 4 * k, { knock = 26, up = 6, fx = item.fx, bag = w })
		end, "barattolo apre")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			jar(ps, item, w)
		end,
	}
end
