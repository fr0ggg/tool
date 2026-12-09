-- SPECCHIO APPANNATO (stella N, aura): la nebbiolina che fa sbagliare strada resta. In piu' accanto al
-- nemico spunta uno specchio tutto appannato dal vapore, e sul vetro tre GOCCE di condensa fanno la gara a
-- chi scende prima: "PRONTI... VIA!", zig-zag giu' per il vetro. Le due perdenti saltano giu' e schizzano,
-- "PLIC!" "PLOC!", ognuna nel suo cerchietto; la vincitrice grida "HO VINTO!", si gonfia come una biglia
-- d'acqua gigante, rotola fino al nemico e gli scoppia addosso: "SPLASH!", e tutti girano confusi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(245, 245, 250)
	local FOG = Color3.fromRGB(230, 236, 240)
	local DROP = Color3.fromRGB(120, 200, 255)
	-- velocita' di ogni goccia (la seconda vince) e posizione sul vetro
	local SPEED = { 0.8, 1, 0.65 }
	local XS = { -1.4, 0, 1.4 }

	local function race(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(200, 225, 240)
		local c = G.fxColor(item.fx, DROP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = S.ground(P - d * 4.5 + side * 2)
		local face = CFrame.lookAt(M + UP * 4, M + UP * 4 - d)
		local L = 3.4
		local frame = S.part({ size = Vector3.new(5, 7, 0.4), color = FRAME, life = L, cf = face })
		local glass = S.part({ size = Vector3.new(4.4, 6.4, 0.1), color = cG, mat = "Glass", life = L, cf = face * CFrame.new(0, 0, -0.22) })
		local fog = S.part({ size = Vector3.new(4.4, 6.4, 0.1), color = FOG, transp = 0.25, life = L, cf = face * CFrame.new(0, 0, -0.3) })
		local drops = {}
		for i = 1, 3 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.7, 0.6), color = DROP, mat = "Glass", transp = 0.1, life = L })
		end
		local st = { y = { 2.8, 2.8, 2.8 }, gone = {} }
		S.loop(function(dt, t)
			if not frame.Parent then
				return false
			end
			for i = 1, 3 do
				if not st.gone[i] then
					local x = XS[i] + math.sin(st.y[i] * 4 + i) * 0.35
					drops[i].CFrame = face * CFrame.new(x, st.y[i], -0.5)
				end
			end
			return true
		end, L)
		S.say(frame, "PRONTI... VIA!", c, 0.7)
		S.show("smoke", M + UP * 6, { c = FOG, n = 5, r = 2 })
		-- la gara: le gocce scendono a strattoni
		S.anim(1.2, function(a, dt)
			for i = 1, 3 do
				local v = SPEED[i] * (0.6 + math.max(0, math.sin(a * 30 + i * 2)) * 1.4)
				st.y[i] = math.max(-2.8, st.y[i] - dt * 4.3 * v)
			end
		end)
		local spots = { S.ground(P + side * 2), nil, S.ground(P - side * 2) }
		local loseT = { 1.05, nil, 1.35 }
		for _, i in ipairs({ 1, 3 }) do
			G.after(loseT[i] - 0.6, function()
				S.warn(spots[i], 3, 0.6, c)
			end, "specchio avviso")
			G.after(loseT[i] - 0.25, function()
				st.gone[i] = true
				S.fly(drops[i], drops[i].Position, spots[i] + UP * 0.4, 0.25, 2)
			end, "specchio salto")
			G.after(loseT[i], function()
				if not u.alive then
					return
				end
				S.show("label", spots[i] + UP * 4, { tx = (i == 1) and "PLIC!" or "PLOC!", c = DROP, size = 0.8 })
				S.fx("pop", { c = c, pos = spots[i] + UP * 0.5, r = 2 })
				S.remove(drops[i])
				local _, list = S.hit(u, spots[i], 3, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 0.6, 1, u)
				end
			end, "specchio plic")
		end
		-- la vincitrice si gonfia e rotola fino al nemico
		G.after(1.35, function()
			if not u.alive then
				return
			end
			st.gone[2] = true
			local from = drops[2].Position
			local base = S.ground(M - d * 0.5) + UP * 1.3
			S.say(base + UP * 2, "HO VINTO!", DROP, 0.7)
			S.warn(P, 4, 0.95, c)
			S.anim(0.4, function(a)
				local s = 0.6 + a * 2
				drops[2].Size = Vector3.new(s, s, s)
				drops[2].CFrame = CFrame.new(from:Lerp(base, a))
			end, function()
				S.anim(0.5, function(a)
					if drops[2].Parent then
						drops[2].CFrame = CFrame.new(base:Lerp(P + UP * 1.3, a)) * CFrame.Angles(a * 12, 0, 0)
					end
				end)
			end)
		end, "specchio vince")
		G.after(2.3, function()
			if not u.alive then
				return
			end
			S.remove(drops[2])
			S.show("label", P + UP * 6, { tx = "SPLASH!", c = DROP, size = 1.4 })
			S.fx("pop", { c = c, pos = P + UP, r = 4 })
			S.show("props", P + UP * 2, { mode = "ball", c = DROP, c2 = FOG, n = 12, size = 0.4 })
			local _, list = S.hit(u, P, 4, 7 * k, { knock = 18, up = 6, fx = item.fx, bag = bag })
			for j = 1, #(list or {}) do
				S.status(list[j].u, "confuse", 1.5, 1, u)
				S.show("glyphs", list[j].u, { tx = "?", c = DROP, n = 4, mode = "spin" })
			end
			S.anim(0.4, function(a)
				if fog.Parent then
					fog.Transparency = 0.25 + a * 0.75
				end
			end, function()
				S.show("sparkle", M + UP * 4, { c = FRAME, n = 8 })
				S.fade(frame, 0.4)
				S.fade(glass, 0.4)
				S.remove(fog)
			end)
		end, "specchio splash")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				race(ps, item)
			end, "specchio appannato")
		end,
	}
end
