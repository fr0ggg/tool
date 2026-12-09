-- CARTA DI RISO (stella T, move): il foglio trasparente che ti fa planare leggero resta. In piu' un foglio di
-- carta di riso secco plana ondeggiando come una foglia e si posa per terra sotto il nemico (il cerchio avvisa).
-- Una nuvoletta ci fa sopra due gocce, "SPRUZZ!": il foglio diventa molle e APPICCICOSO e lui resta incollato.
-- Poi spunta il sole, "SOLE!", il foglio si asciuga in un attimo, si secca tutto storto e i bordi si
-- arricciano di scatto verso l'alto, "CRRRICK!", e lo fanno schizzare via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 240, 225)
	local CREAM = Color3.fromRGB(240, 225, 185)
	local CLOUD = Color3.fromRGB(235, 240, 250)
	local SUN = Color3.fromRGB(255, 210, 60)
	local DROP = Color3.fromRGB(120, 190, 255)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local cC = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, SUN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		local mid = S.part({ size = Vector3.new(2, 0.1, 5), color = cP, transp = 0.3, life = L })
		local flapL = S.part({ size = Vector3.new(1.8, 0.1, 5), color = cP, transp = 0.3, life = L })
		local flapR = S.part({ size = Vector3.new(1.8, 0.1, 5), color = cP, transp = 0.3, life = L })
		local sheet = { mid, flapL, flapR }
		-- pos = centro del foglio, sway = ondeggio in volo, ang = bordi arricciati, wob = foglio molle
		local st = { pos = G.pos(u) + UP * 5, sway = 0, ang = 0.15, wob = 0 }
		S.loop(function(dt, t)
			if not mid.Parent then
				return false
			end
			local w = math.sin(t * 14) * st.wob
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, st.sway)
			mid.CFrame = cf
			flapL.CFrame = cf * CFrame.new(-1, 0, 0) * CFrame.Angles(0, 0, -(st.ang + w)) * CFrame.new(-0.9, 0, 0)
			flapR.CFrame = cf * CFrame.new(1, 0, 0) * CFrame.Angles(0, 0, st.ang + w) * CFrame.new(0.9, 0, 0)
			return u.alive
		end, L)
		S.say(u.model, "PLANA, FOGLIETTO!", cC, 0.6)
		-- il volo: scende ondeggiando di qua e di la' come una foglia
		local from = st.pos
		local land = P + UP * 0.12
		local side = Vector3.new(-d.Z, 0, d.X)
		S.anim(0.75, function(a)
			st.pos = from:Lerp(land, a) + side * math.sin(a * math.pi * 3) * 1.5 * (1 - a)
			st.sway = math.sin(a * math.pi * 3) * 0.5 * (1 - a)
		end, function()
			st.sway = 0
			st.ang = 0
		end)
		local cloud, drops, sun = {}, {}, nil
		S.seq({
			{ 0.3, function()
				S.warn(P, 3.2, 0.75, cC)
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				for i = 1, 3 do
					cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.6, 2.2) * (i == 2 and 1.3 or 1), color = CLOUD, life = 1.2, cf = CFrame.new(P + UP * 8 + side * ((i - 2) * 1.6)) })
				end
				S.say(P + UP * 10, "UN GOCCINO...", CLOUD, 0.5)
				for i = 1, 4 do
					drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.6, 0.4), color = DROP, life = 0.5 })
					S.fly(drops[i], P + UP * 7 + side * ((i - 2.5) * 1.2), P + UP * 0.3 + side * ((i - 2.5) * 0.8), 0.3, 0, function()
						S.remove(drops[i])
					end)
				end
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				-- bagnato: molle, lucido e appiccicoso
				for i = 1, 3 do
					sheet[i].Transparency = 0.5
					sheet[i].Color = Color3.new(1, 1, 1)
				end
				st.wob = 0.12
				S.show("label", P + UP * 5, { tx = "SPRUZZ! APPICCICOSA!", c = DROP, size = 0.9 })
				local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "glue", 1.3)
				end
				for i = 1, 3 do
					S.fade(cloud[i], 0.3)
				end
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SUN, neon = true, life = 1.6, cf = CFrame.new(P + UP * 11 - d * 3) })
				S.show("label", P + UP * 14, { tx = "SOLE!", c = SUN, size = 1.1 })
				S.warn(P, 3.8, 0.95, c)
				-- si asciuga: torna opaco e color crema, sempre piu' storto
				S.anim(0.9, function(a)
					st.wob = 0.12 * (1 - a)
					st.ang = 0.25 * a
					for i = 1, 3 do
						sheet[i].Transparency = 0.5 - 0.35 * a
					end
				end, function()
					for i = 1, 3 do
						sheet[i].Color = cC
					end
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				-- i bordi si arricciano di scatto e lo sbalzano
				S.anim(0.12, function(a)
					st.ang = 0.25 + 1.6 * a
				end)
				S.show("label", P + UP * 6, { tx = "CRRRICK!", c = cC, size = 1.4 })
				S.show("sparkle", P + UP * 2, { c = cC, n = 8 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.8, 9 * k, { knock = 14, up = 18, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, 3 do
					S.fade(sheet[i], 0.4)
				end
				if sun and sun.Parent then
					S.fade(sun, 0.4)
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
			end, "carta_di_riso")
		end,
	}
end
