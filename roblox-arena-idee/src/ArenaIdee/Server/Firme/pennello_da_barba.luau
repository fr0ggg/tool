-- PENNELLO DA BARBA (stella N, melee): le pennellate a giro che insaponano e incollano restano. Al primo
-- colpo e poi ogni quattro il pennello salta accanto al nemico, si tuffa nella sua tazza ("SPLUC!") ed esce
-- con le setole gonfie di schiuma... e si SCROLLA come un cagnolino bagnato: "SCROLLA SCROLLA!", tre
-- spruzzi a cerchio sempre piu' larghi (ognuno col suo cerchio prima). Alla fine "FRRRRR!", una scrollata
-- gigante che lascia tutti insaponati e incollati per terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUG = Color3.fromRGB(240, 240, 235)
	local KNOT = Color3.fromRGB(200, 170, 90)

	local function shake(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(110, 70, 40)
		local cF = item.colors[2] or Color3.fromRGB(250, 250, 250)
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 220, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P - d * 2.5)
		local M = B + side * 2.6
		local L = 3.3
		local mug = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.2, 2.2), color = MUG, life = L, cf = CFrame.new(M + UP) * CFrame.Angles(0, 0, math.pi / 2) })
		local ear = S.part({ size = Vector3.new(0.3, 1.2, 0.9), color = MUG, life = L, cf = CFrame.new(M + UP + side * 1.25) })
		local froth = S.part({ shape = "Ball", size = Vector3.new(2, 1, 2), color = cF, life = L, cf = CFrame.new(M + UP * 2) })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1, 1), color = cW, mat = "Wood", life = L })
		local knot = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.15, 1.15), color = KNOT, mat = "Metal", life = L })
		local hair = S.part({ shape = "Ball", size = Vector3.new(1.5, 2, 1.5), color = cF, life = L })
		local st = { pos = M + UP * 6, wig = 0, puff = 1 }
		S.loop(function(dt, t)
			if not handle.Parent then
				return false
			end
			local base = CFrame.new(st.pos) * CFrame.Angles(0, t * 2, math.sin(t * 38) * 0.55 * st.wig)
			hair.Size = Vector3.new(1.5, 2, 1.5) * st.puff
			hair.CFrame = base
			knot.CFrame = base * CFrame.new(0, 1.1 * st.puff, 0) * CFrame.Angles(0, 0, math.pi / 2)
			handle.CFrame = base * CFrame.new(0, 1.1 * st.puff + 1.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		-- si tuffa nella tazza ed esce gonfio di schiuma
		S.anim(0.3, function(a)
			st.pos = (M + UP * 6):Lerp(M + UP * 2.2, a * a)
		end, function()
			S.say(mug, "SPLUC!", cF, 0.5)
			S.show("props", M + UP * 2, { mode = "ball", c = cF, n = 5, size = 0.35 })
			S.anim(0.3, function(a)
				st.pos = (M + UP * 2.2):Lerp(B + UP * 2.2, a) + UP * math.sin(a * math.pi) * 2
				st.puff = 1 + a * 0.6
			end)
		end)
		local RINGS = { 3.5, 4.5, 5.5 }
		for i = 1, 3 do
			local t0 = 0.9 + (i - 1) * 0.45
			G.after(t0 - 0.6, function()
				S.warn(B, RINGS[i], 0.6, c)
			end, "pennello avviso")
			G.after(t0, function()
				if not (u.alive and w.item == item) then
					return
				end
				st.wig = 1
				S.anim(0.3, function(a)
					st.wig = 1 - a
				end)
				if i ~= 2 then
					S.show("label", B + UP * 5, { tx = "SCROLLA SCROLLA!", c = cF, size = 0.9 })
				end
				S.show("ring", B + UP * 2, { c = cF, r = RINGS[i] })
				S.show("props", B + UP * 2.5, { mode = "ball", c = cF, c2 = c, n = 6, size = 0.4 })
				S.hit(u, B, RINGS[i], 3 * k, { knock = 8, slow = 0.8, fx = item.fx, bag = w })
			end, "pennello scrollata")
		end
		G.after(2.0, function()
			S.warn(B, 6.5, 0.7, c)
			S.say(hair, "...", cF, 0.5)
			S.anim(0.6, function(a)
				st.puff = 1.6 + a * 0.8
			end)
		end, "pennello carica")
		G.after(2.7, function()
			if not (u.alive and w.item == item) then
				return
			end
			st.wig = 1.6
			S.show("label", B + UP * 6, { tx = "FRRRRR!", c = cF, size = 1.4 })
			S.fx("poof", { c = cF, pos = B + UP * 2, r = 6 })
			S.show("props", B + UP * 3, { mode = "ball", c = cF, c2 = c, n = 16, size = 0.5 })
			local _, list = S.hit(u, B, 6.5, 6 * k, { knock = 14, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.2, 1, u)
			end
			S.fade(hair, 0.4)
			S.fade(knot, 0.4)
			S.fade(handle, 0.4)
			S.fade(mug, 0.4)
			S.fade(ear, 0.4)
			S.fade(froth, 0.4)
		end, "pennello frrr")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			shake(ps, item, w)
		end,
	}
end
