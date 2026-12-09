-- TASTIERA MECCANICA (stella O, shoot): i tasti sparati a raffica restano. Al primo colpo e poi ogni cinque
-- secondi di raffica la tastiera si illumina di tutti i colori: "MACRO!". Da te al nemico i tasti spuntano da
-- terra uno dopo l'altro in un'onda arcobaleno, "CLACK-CLACK-CLACK", e sotto il nemico si accende il cerchio:
-- e' la BARRA SPAZIATRICE gigante, che scatta su con la sua molla e lo spara in aria: "SPAZIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8

	local function macro(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.macroT = G.now() + 5
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or Color3.fromRGB(25, 25, 30)
		local cN = item.colors[2] or Color3.fromRGB(255, 50, 60)
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + d * 3)
		local stop = P - d * 3.5
		local L = 2.3
		S.say(u.model, "MACRO!", cN, 0.7)
		S.show("rainbow", G.pos(u) + UP * 3, { r = 3, dur = 0.8 })
		S.warn(P, 3.6, 1.2, c)
		local face = CFrame.lookAt(Vector3.new(), d)
		-- l'onda di tasti arcobaleno
		local skip = {}
		for i = 1, N do
			local f = (i - 1) / (N - 1)
			local g = A:Lerp(stop, f)
			local col = Color3.fromHSV(f * 0.8, 0.85, 1)
			local cap = S.part({ size = Vector3.new(1.6, 1, 1.6), color = cK, cf = CFrame.new(g - UP * 1.2) * face, life = L })
			local top = S.part({ size = Vector3.new(1.3, 0.25, 1.3), color = col, neon = true, cf = CFrame.new(g - UP * 0.6) * face, life = L })
			G.after(0.25 + (i - 1) * 0.09, function()
				if not (u.alive and cap.Parent) then
					return
				end
				S.anim(0.3, function(a)
					local y = math.sin(a * math.pi) * 1.6 - 1.2 + 0.4 * a
					if cap.Parent then
						cap.CFrame = CFrame.new(g + UP * y) * face
						top.CFrame = CFrame.new(g + UP * (y + 0.62)) * face
					end
				end)
				if i % 2 == 1 then
					S.show("label", g + UP * 3, { tx = "CLACK!", c = col, size = 0.55 })
				end
				local _, list = S.hit(u, g, 1.8, 1.5 * k, { knock = 4, fx = item.fx, bag = bag, skip = skip })
				for n = 1, #(list or {}) do
					skip[list[n].u] = true
				end
			end, "macro tasto")
		end
		-- la barra spaziatrice con la molla
		local bar = S.part({ size = Vector3.new(6.5, 0.9, 2), color = cK, cf = CFrame.new(P - UP * 1.2) * face * CFrame.Angles(0, math.pi / 2, 0), life = L })
		local glow = S.part({ size = Vector3.new(6.1, 0.2, 1.6), color = cN, neon = true, cf = CFrame.new(P - UP * 0.7) * face * CFrame.Angles(0, math.pi / 2, 0), life = L })
		local spring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
		local rot = face * CFrame.Angles(0, math.pi / 2, 0)
		S.seq({
			{ 0.9, function()
				S.show("label", P + UP * 4, { tx = "SPAZIO...", c = cN, size = 0.7 })
			end },
			{ 1.25, function()
				if not (u.alive and bar.Parent) then
					return
				end
				S.anim(0.18, function(a)
					local y = -1.2 + 3.6 * S.ease.back(a)
					if bar.Parent then
						bar.CFrame = CFrame.new(P + UP * y) * rot
						glow.CFrame = CFrame.new(P + UP * (y + 0.5)) * rot
						spring.Size = Vector3.new(math.max(0.3, y + 1.2), 1, 1)
						spring.CFrame = CFrame.new(P + UP * ((y - 0.6) / 2 - 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
				S.show("label", P + UP * 7, { tx = "SPAZIO!", c = cN, size = 1.4 })
				S.show("sparkle", P + UP * 2, { c = cN, n = 10 })
				S.hit(u, P, 3.6, 8 * k, { knock = 6, up = 34, fx = item.fx, bag = bag })
			end },
			{ 1.8, function()
				for _, p in ipairs({ bar, glow, spring }) do
					if p.Parent then
						S.fade(p, 0.4)
					end
				end
			end },
		})
		S.loop(function(dt, t)
			if not glow.Parent then
				return false
			end
			glow.Color = Color3.fromHSV((t * 1.5) % 1, 0.8, 1)
			return u.alive
		end, L)
		local _ = side
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.macroT or 0) then
				return
			end
			macro(ps, item, w)
		end,
	}
end
