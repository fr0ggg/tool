-- LIQUEFARSI (stella T, transform): diventi una pozza d'acqua che scivola ovunque, come sempre. In piu' un
-- rigagnolo di te corre fino al nemico e gli si allarga sotto i piedi in una POZZANGHERA dall'aria innocua (il
-- cerchio e' l'avviso), con una barchetta di carta che ci gira sopra: "SEMBRA BASSA...". "...E INVECE E'
-- PROFONDA!": "PLUF!", il nemico ci sprofonda fino alla vita e resta incastrato. Poi la pozza fa "BLOB" e lo
-- risputa in alto come un tappo: "PLOP!". Il rigagnolo torna da te: "TORNO A CASA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 170, 240)
	local PAPER = Color3.fromRGB(250, 250, 240)

	local function puddle(ps, item)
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
		local cW = item.colors[1] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local stream = S.part({ size = Vector3.new(1.2, 0.12, 0.1), color = cW, mat = "Glass", transp = 0.25, life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.5, 0.5), color = cW, mat = "Glass", transp = 0.2, life = L })
		local hull = S.part({ size = Vector3.new(0.9, 0.35, 1.6), color = PAPER, mat = "Fabric", life = L })
		local sail = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1, 1), color = PAPER, mat = "Fabric", life = L })
		local st = { len = 0, r = 0.5, boat = 0, wob = 0, back = 0 }
		S.loop(function(dt, t)
			if not (stream.Parent and u.alive) then
				return false
			end
			local A = S.ground(G.pos(u)) + UP * 0.08
			local B = P + UP * 0.08
			local tip = A:Lerp(B, st.len)
			local tail = A:Lerp(B, st.back)
			local m = (tip - tail).Magnitude
			stream.Size = Vector3.new(1.2, 0.12, math.max(0.1, m))
			if m > 0.05 then
				stream.CFrame = CFrame.lookAt((tip + tail) / 2, tip)
			end
			local r = st.r * (1 + math.sin(t * 9) * 0.05 * st.wob)
			pool.Size = Vector3.new(0.15, r * 2, r * 2)
			pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			st.boat = st.boat + dt * 1.6
			local bp = P + Vector3.new(math.cos(st.boat), 0, math.sin(st.boat)) * math.max(0.1, r - 1) + UP * (0.35 + math.sin(t * 6) * 0.1)
			local bcf = CFrame.lookAt(bp, bp + Vector3.new(-math.sin(st.boat), 0, math.cos(st.boat)))
			hull.CFrame = bcf
			sail.CFrame = bcf * CFrame.new(0, 0.6, 0)
			return true
		end, L)
		-- il rigagnolo corre fino al nemico, poi la pozza si allarga
		S.anim(0.4, function(a)
			st.len = a
		end, function()
			S.anim(0.3, function(a)
				st.r = 0.5 + 3.5 * S.ease.out(a)
			end)
		end)
		S.warn(P, 4, 1.1, c)
		S.seq({
			{ 0.5, function()
				S.say(P + UP * 5, "SEMBRA BASSA...", cW, 0.6)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "...E INVECE E' PROFONDA!", cW, 0.8)
				S.show("label", P + UP * 4, { tx = "PLUF!", c = cW, size = 1.1 })
				S.show("props", P + UP, { c = cW, c2 = PAPER, n = 6, mode = "ball", size = 0.4 })
				local n, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.1)
				end
				st.wob = 1
				S.warn(P, 4, 1, c)
			end },
			{ 1.7, function()
				S.show("label", P + UP * 3, { tx = "BLOB...", c = cW, size = 0.8 })
				S.anim(0.4, function(a)
					st.r = 4 - a * 1.2
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				st.wob = 0
				st.r = 4.5
				S.show("label", P + UP * 7, { tx = "PLOP!", c = c, size = 1.4 })
				S.fx("geyser", { c = cW, pos = P, r = 3 })
				S.hit(u, P, 4, 7 * k, { knock = 8, up = 34, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				if u.alive then
					S.say(u.model, "TORNO A CASA!", cW, 0.7)
				end
				S.anim(0.5, function(a)
					st.r = 4.5 * (1 - a) + 0.1
					st.len = 1 - a
				end)
				S.fade(hull, 0.5)
				S.fade(sail, 0.5)
			end },
			{ 3.1, function()
				S.fade(pool, 0.3)
				S.fade(stream, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			puddle(ps, item)
		end,
	}
end
