-- CAPPELLINO CON L'ELICA (stella Q, buff): gira l'elica e voli via sopra a tutti, come sempre. In piu' tiri la
-- CORDICELLA del cappellino: "ZZZIIING!", l'elica si stacca e va a ronzare sopra il nemico. Il vento che soffia
-- giu' fa girare le foglie attorno a lui e lo schiaccia a terra (il cerchio e' l'avviso). Poi l'elica si piega
-- di lato e la folata lo spazza via: "FFFUUUM!". Alla fine l'elica torna sul tuo cappellino: "CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local YELLOW = Color3.fromRGB(255, 215, 60)
	local LEAF = { Color3.fromRGB(110, 190, 80), Color3.fromRGB(235, 150, 50), Color3.fromRGB(200, 90, 50) }

	local function prop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local L = 3.2
		local hub = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c1, life = L })
		local bA = S.part({ size = Vector3.new(6, 0.15, 1), color = c2, life = L })
		local bB = S.part({ size = Vector3.new(6, 0.15, 1), color = c1, life = L })
		local leaves = {}
		for i = 1, 6 do
			leaves[i] = S.part({ size = Vector3.new(0.9, 0.1, 0.6), color = LEAF[(i - 1) % 3 + 1], transp = 1, life = L })
		end
		-- pos: dove ronza l'elica; tilt: quanto e' piegata di lato; wind: foglie attive; r: raggio delle foglie
		local st = { pos = G.pos(u) + UP * 3, spin = 0, rate = 10, tilt = 0, wind = false, r = 6, push = 0 }
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			st.spin = st.spin + st.rate * dt
			local tc = CFrame.new(st.pos) * CFrame.fromAxisAngle(Vector3.new(-d.Z, 0, d.X), st.tilt)
			hub.CFrame = tc
			bA.CFrame = tc * CFrame.Angles(0, st.spin, 0)
			bB.CFrame = tc * CFrame.Angles(0, st.spin + math.pi / 2, 0)
			for i = 1, 6 do
				if st.wind and leaves[i].Parent then
					local a = t * 7 + i * math.pi / 3
					leaves[i].CFrame = CFrame.new(P + d * st.push * (1 + i * 0.4) + Vector3.new(math.cos(a) * st.r, 0.6 + math.sin(t * 9 + i) * 0.4, math.sin(a) * st.r)) * CFrame.Angles(t * 5, a, 0)
				end
			end
			return u.alive
		end, L)
		S.say(u.model, "TIRA LA CORDICELLA!", c2, 0.6)
		S.show("label", st.pos + UP * 2, { tx = "ZZZIIING!", c = c2, size = 0.9 })
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(P + UP * 7, S.ease.out(a)) + UP * math.sin(a * math.pi) * 5
			st.rate = 10 + 30 * a
		end)
		S.seq({
			{ 0.5, function()
				S.warn(P, 4.5, 0.65, c)
				st.wind = true
				for i = 1, 6 do
					leaves[i].Transparency = 0
				end
				S.anim(0.6, function(a)
					st.r = 6 - 3 * a
					st.pos = P + UP * (7 - 2 * a)
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "GIU'!", c = c1, size = 1 })
				S.show("ring", P + UP * 0.3, { c = c, r = 4.5 })
				S.hit(u, P, 4.5, 4 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
				S.say(hub, "E ORA... DI LATO!", c2, 0.6)
				S.warn(P + d * 2, 5, 0.7, c)
				S.anim(0.5, function(a)
					st.tilt = 1.2 * S.ease.inOut(a)
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5 + d * 3, { tx = "FFFUUUM!", c = c2, size = 1.3 })
				S.fx("cone", { c = Color3.fromRGB(230, 240, 255), dir = d, from = P - d * 3 + UP, range = 14 })
				S.hit(u, P - d * 2, 5.5, 8 * k, { knock = 32, up = 8, fx = item.fx, bag = bag })
				S.anim(0.6, function(a)
					st.push = 8 * a
				end)
			end },
			{ 2.45, function()
				st.wind = false
				for i = 1, 6 do
					S.fade(leaves[i], 0.3)
				end
				local p0 = st.pos
				local t0 = st.tilt
				S.anim(0.5, function(a)
					st.tilt = t0 * (1 - a)
					st.pos = p0:Lerp(G.pos(u) + UP * 3, a) + UP * math.sin(a * math.pi) * 3
					st.rate = 40 - 30 * a
				end, function()
					if u.alive then
						S.show("label", G.pos(u) + UP * 5, { tx = "CLIC!", c = c1, size = 0.7 })
					end
					S.remove(hub)
					S.remove(bA)
					S.remove(bB)
				end)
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
				prop(ps, item)
			end, "cappellino_elica")
		end,
	}
end
