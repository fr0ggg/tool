-- SPRAY FILANTE (stella R, shoot): il getto di fili colorati che impacchetta resta. Ogni tanto la bomboletta
-- fa "FIUUUH!" e spara un FILO LUNGHISSIMO tutto a riccioli che arriva fino al nemico e gli si arrotola
-- attorno alle gambe in tanti giri colorati: "IMPACCHETTATO!" (il cerchio avvisa). Il filo si tende come
-- una lenza, "E ORA... TIRA!", e lui viene strattonato verso di te, inciampa e finisce a gambe all'aria
-- davanti ai tuoi piedi: "PATAPUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(240, 60, 170), Color3.fromRGB(160, 230, 60), Color3.fromRGB(70, 190, 245) }
	local NS, NC = 9, 7

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function lasso(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.filT = G.now() + 5
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], item.colors[3] or COLS[3] }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local segs, coil = {}, {}
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cols[(i % 3) + 1], neon = true, transp = 1, life = L })
		end
		for i = 1, NC do
			coil[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = cols[((i + 1) % 3) + 1], neon = true, transp = 1, life = L })
		end
		local st = { len = 0, amp = 1.2, coilR = 3, wrap = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and segs[1].Parent) then
				return false
			end
			local A = (u.alive and u.root) and (G.pos(u) + d * 1.5 + UP * 0.5) or (P - d * 10 + UP * 3)
			local B = (st.wrap > 0 and e.alive) and (G.pos(e) - UP * 1.5) or (P + UP * 1.5)
			local prev = A
			for i = 1, NS do
				local f = i / NS
				local q = A:Lerp(B, f * st.len) + (side * math.sin(f * 14 + t * 6) + UP * math.cos(f * 14 + t * 6) * 0.6) * st.amp * math.sin(f * math.pi)
				segs[i].Transparency = (f <= st.len + 0.01) and 0 or 1
				bar(segs[i], prev, q, 0.25)
				prev = q
			end
			if st.wrap > 0 then
				local cprev
				for i = 0, NC do
					local a = i * 1.9 + t * 8
					local q = B + Vector3.new(math.cos(a), 0, math.sin(a)) * st.coilR + UP * (0.15 + i * 0.35)
					if cprev then
						coil[i].Transparency = (i / NC <= st.wrap) and 0 or 1
						bar(coil[i], cprev, q, 0.3)
					end
					cprev = q
				end
			end
			return true
		end, L)
		S.say(G.pos(u) + UP * 6, "FIUUUH!", cols[2], 0.6)
		S.warn(P, 3, 0.9, c)
		S.anim(0.4, function(a)
			st.len = a
		end)
		S.seq({
			{ 0.4, function()
				S.anim(0.45, function(a)
					st.wrap = a
					st.coilR = 3 - 1.8 * a
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "IMPACCHETTATO!", c = cols[1], size = 1.1 })
				local _, list = S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2)
				end
			end },
			{ 1.0, function()
				S.say(P + UP * 9, "E ORA... TIRA!", cols[3], 0.7)
				S.warn(e.alive and S.ground(G.pos(e)) or P, 3.5, 0.65, c)
				S.anim(0.6, function(a)
					st.amp = 1.2 * (1 - a) + math.sin(a * 40) * 0.1
				end)
			end },
			{ 1.65, function()
				if not (u.alive and e.alive) then
					return
				end
				local Q = S.ground(G.pos(e))
				S.show("label", Q + UP * 7, { tx = "TIRA!", c = cols[2], size = 1.3 })
				-- il centro sta dietro di lui: la spinta lo porta verso di te
				S.hit(u, Q + d * 2.5, 4.5, 7 * k, { knock = 42, up = 10, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.len = 1 - a
					st.wrap = 1 - a
				end)
				local F = S.ground(G.pos(u) + d * 5)
				st.F = F
				S.warn(F, 3.5, 0.6, c)
			end },
			{ 2.25, function()
				if not (u.alive and st.F) then
					return
				end
				S.show("label", st.F + UP * 6, { tx = "PATAPUM!", c = cols[1], size = 1.2 })
				S.show("confetti", st.F + UP * 2, { c = cols[1], c2 = cols[3], n = 10 })
				S.hit(u, st.F, 3.5, 4 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				st.on = false
				for i = 1, NS do
					S.fade(segs[i], 0.3)
				end
				for i = 1, NC do
					S.fade(coil[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.filT or 0) then
				return
			end
			w.filT = G.now() + 5
			G.after(0.1, function()
				lasso(ps, item, w)
			end, "spray_filante")
		end,
	}
end
