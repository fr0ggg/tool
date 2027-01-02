-- SFERA CON LA NEVE (stella H, aura): la bufera attorno a te resta. In piu' sotto il nemico si accende
-- un cerchio azzurro e una sfera di vetro con la neve gli cresce attorno come una bolla: lui ci resta
-- dentro. Una mano invisibile la SCUOTE tre volte: la sfera salta di lato trascinandolo con se' e la neve
-- turbina sempre piu' forte. Alla fine si capovolge: "GELO!", la bolla scoppia e lui resta congelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local SNOW = Color3.fromRGB(250, 252, 255)

	local function globe(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local c = G.fxColor(item.fx, Color3.fromRGB(140, 210, 255))
		local wood = item.colors[2] or Color3.fromRGB(150, 95, 55)
		local R = 6 * sz
		local P = S.ground(G.pos(e))
		local st = { c = P, grow = 0, swirl = 2, flip = 0 }
		S.warn(P, R, 0.9, c)
		S.say(u.model, "SCUOTI!", c, 0.8)
		local dome = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GLASS, transp = 0.75, mat = "Glass", life = 3.6 })
		local base = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1, 1), color = wood, mat = "Wood", life = 3.6 })
		local flakes = {}
		for i = 1, 8 do
			flakes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SNOW, neon = true, life = 3.6 })
		end
		S.loop(function(dt, t)
			if not dome.Parent then
				return false
			end
			local g = st.grow
			local D = 2 * R * g + 0.1
			dome.Size = Vector3.new(D, D, D)
			dome.CFrame = CFrame.new(st.c + UP * (R * 0.55 * g))
			base.Size = Vector3.new(1.2, D * 0.95, D * 0.95)
			base.CFrame = CFrame.new(st.c + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, #flakes do
				local a = t * st.swirl + i * (math.pi * 2 / #flakes)
				local rr = R * g * (0.35 + 0.5 * ((i % 3) / 3))
				local y = (1 + math.sin(t * 2 + i)) * R * 0.5 * g
				if st.flip > 0 then
					y = y * (1 - st.flip)
				end
				flakes[i].CFrame = CFrame.new(st.c + Vector3.new(math.cos(a) * rr, 0.5 + y, math.sin(a) * rr))
			end
			return t < 3.5
		end, 3.6)
		-- la bolla cresce e lo chiude dentro
		G.after(0.6, function()
			S.anim(0.3, function(a)
				st.grow = S.ease.back(a)
			end)
		end, "globo cresce")
		G.after(0.9, function()
			if not (u.alive and dome.Parent) then
				return
			end
			S.show("label", P + UP * (R + 2), { tx = "BLOP!", c = GLASS, size = 1 })
			S.hit(u, P, R, 5 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
		end, "globo chiude")
		-- tre scossoni: la sfera salta di lato e trascina chi e' dentro
		for i = 1, 3 do
			G.after(1.2 + (i - 1) * 0.5, function()
				if not (u.alive and dome.Parent) then
					return
				end
				local side = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 3 * sz
				local from, to = st.c, S.ground(st.c + side)
				st.swirl = st.swirl + 3
				S.show("label", to + UP * (R + 2), { tx = "SCUOTI!", c = c, size = 0.8 + i * 0.15 })
				S.shake(to, 0.6)
				S.anim(0.15, function(a)
					st.c = from:Lerp(to, a)
				end)
				local _, list = S.hit(u, from, R, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				for j = 1, #list do
					G.pull(list[j].u, to - from)
				end
			end, "globo scossa")
		end
		-- si capovolge: GELO!
		G.after(2.4, function()
			if dome.Parent then
				S.warn(st.c, R, 0.55, SNOW)
				S.anim(0.5, function(a)
					st.flip = a
				end)
			end
		end, "globo capovolto")
		G.after(2.95, function()
			if not (u.alive and dome.Parent) then
				return
			end
			S.show("label", st.c + UP * (R + 2), { tx = "GELO!", c = SNOW, size = 1.4 })
			S.fx("poof", { c = SNOW, pos = st.c + UP * 2, r = R })
			S.hit(u, st.c, R, 6 * k, { knock = 10, up = 25, freeze = 1.2, fx = item.fx, bag = bag })
			S.fade(dome, 0.3)
			S.fade(base, 0.4)
		end, "globo gelo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			globe(ps, item)
		end,
	}
end
