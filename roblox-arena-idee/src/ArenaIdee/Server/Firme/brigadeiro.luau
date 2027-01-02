-- BRIGADEIRO (stella P, shoot): le palline di cioccolato che cercano il bersaglio restano. Al primo colpo e
-- poi ogni sesto, sei palline si mettono IN ORBITA attorno al nemico come piccoli satelliti, ognuna nel suo
-- pirottino di carta colorato: "IN ORBITA!". Girano sempre piu' strette e veloci (il cerchio si accende),
-- poi tutte insieme gli piombano addosso: "SPLAT DI GRANELLA!", e piove granella colorata dappertutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOC = Color3.fromRGB(80, 45, 25)
	local CUPS = { Color3.fromRGB(255, 120, 170), Color3.fromRGB(110, 200, 255), Color3.fromRGB(255, 220, 80) }

	local function orbit(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.orbT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CHOC
		local c = G.fxColor(item.fx, CUPS[1])
		local L = 2.8
		local N = 6
		local balls, cups = {}, {}
		for i = 1, N do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cC, mat = "Sand", life = L })
			cups[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.5, 1.5), color = CUPS[(i - 1) % 3 + 1], mat = "Fabric", life = L })
		end
		local start = G.pos(u) + UP * 3
		-- st.P = centro dell'orbita (segue il nemico finche' non parte l'avviso), r = raggio, h = altezza
		local st = { P = S.ground(G.pos(e)), r = 7, h = 4, ang = 0, spd = 3, gather = 0, lock = false }
		S.loop(function(dt, t)
			if not balls[1].Parent then
				return false
			end
			if not st.lock and e.alive then
				st.P = st.P:Lerp(S.ground(G.pos(e)), math.min(1, dt * 6))
			end
			st.ang = st.ang + dt * st.spd
			for i = 1, N do
				if balls[i].Parent then
					local a = st.ang + i * math.pi * 2 / N
					local ring = st.P + UP * (st.h + math.sin(t * 5 + i) * 0.4) + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
					local q = start:Lerp(ring, st.gather)
					balls[i].CFrame = CFrame.new(q + UP * 0.4)
					cups[i].CFrame = CFrame.new(q - UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.gather = S.ease.out(a)
		end)
		S.say(st.P + UP * 8, "IN ORBITA!", CUPS[2], 0.7)
		S.seq({
			{ 0.5, function()
				st.lock = true
				S.warn(st.P, 3.5, 1.05, c)
				S.anim(0.9, function(a)
					st.r = 7 - 3.5 * a
					st.spd = 3 + 9 * a
				end)
				S.show("ring", st.P + UP * 0.5, { c = c, n = 2, r = 4 })
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.r = 3.5 * (1 - a)
					st.h = 4 - 2.5 * a
				end)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				for i = 1, N do
					S.fade(balls[i], 0.15)
					S.fade(cups[i], 0.15)
				end
				S.show("label", st.P + UP * 6, { tx = "SPLAT DI GRANELLA!", c = CUPS[1], size = 1.3 })
				S.show("confetti", st.P + UP * 3, { c = CUPS[2], c2 = CUPS[3], n = 22 })
				S.show("props", st.P + UP * 2, { mode = "cyl", c = CUPS[1], c2 = CUPS[3], n = 8, size = 0.3 })
				S.hit(u, st.P, 3.5, 9 * k, { knock = 8, up = 6, slow = 1.5, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() < (w.orbT or 0) then
				return
			end
			orbit(ps, item, w)
		end,
	}
end
