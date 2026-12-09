-- MIMOSA (stella Q, shoot): le palline gialle di polline che fanno sbandare restano. Al primo colpo e poi
-- ogni quattro, da terra davanti a te si stende un lungo RAMETTO DI MIMOSA fino al nemico, con le coppie
-- di foglioline aperte come mani e i pompon gialli (la striscia accesa e' l'avviso). Ma la mimosa e'
-- TIMIDA: "NON TOCCARMI!", e le foglioline si chiudono a catena una coppia dopo l'altra, "CLAP CLAP
-- CLAP!", correndo verso di lui. L'ultima coppia, gigante, gli si chiude addosso: "TIMIDISSIMA!", in uno
-- sbuffo di polline che lo fa starnutire e sbandare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local LEAF = Color3.fromRGB(120, 170, 110)
	local N = 5

	local function branch(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cY = item.colors[1] or YELLOW
		local cL = item.colors[2] or LEAF
		local c = G.fxColor(item.fx, cY)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(6, (P - A).Magnitude)
		local span = dist - 2
		local L = 3
		local st = { grow = 0, shut = {}, on = true }
		local twig = S.part({ size = Vector3.new(0.35, 0.35, 1), color = Color3.fromRGB(110, 90, 60), life = L })
		local lefts, rights, poms = {}, {}, {}
		for i = 1, N do
			local big = i == N
			local s = big and 2.4 or 1
			lefts[i] = S.part({ size = Vector3.new(2.2 * s, 0.15, 0.9 * s), color = cL, mat = "Grass", life = L })
			rights[i] = S.part({ size = Vector3.new(2.2 * s, 0.15, 0.9 * s), color = cL, mat = "Grass", life = L })
			poms[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * s, color = cY, mat = "Pebble", life = L })
			st.shut[i] = 0
		end
		S.loop(function(dt, t)
			if not (st.on and twig.Parent) then
				return false
			end
			local len = span * st.grow
			twig.Size = Vector3.new(0.35, 0.35, math.max(0.2, len))
			twig.CFrame = CFrame.lookAt(A + d * (2 + len / 2) + UP * 0.3, A + d * (3 + len) + UP * 0.3)
			for i = 1, N do
				local big = i == N
				local Q = A + d * (2 + span * i / N * st.grow) + UP * 0.4
				local s = big and 2.4 or 1
				local ang = 1.45 * st.shut[i] + 0.05 * math.sin(t * 4 + i)
				local base = CFrame.lookAt(Q, Q + d)
				lefts[i].CFrame = base * CFrame.Angles(0, 0, ang) * CFrame.new(-1.1 * s, 0, 0)
				rights[i].CFrame = base * CFrame.Angles(0, 0, -ang) * CFrame.new(1.1 * s, 0, 0)
				poms[i].CFrame = CFrame.new(Q + UP * (0.5 * s + 0.3 * st.shut[i]))
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.grow = S.ease.out(a)
		end)
		local lane = S.part({ size = Vector3.new(2.6, 0.12, span), color = c, neon = true, transp = 0.5, life = 1.6 })
		lane.CFrame = CFrame.lookAt(A + d * (2 + span / 2) + UP * 0.08, A + d * (3 + span / 2) + UP * 0.08)
		S.warn(P, 3.2, 1.5, c)
		S.say(poms[1], "NON TOCCARMI!", cY, 0.8)
		local seen = {}
		for i = 1, N - 1 do
			G.after(0.6 + i * 0.13, function()
				S.anim(0.1, function(a)
					st.shut[i] = a
				end)
				local Q = A + d * (2 + span * i / N)
				S.show("label", Q + UP * 3, { tx = "CLAP!", c = cL, size = 0.6 })
				if u.alive and w.item == item then
					S.sweep(u, Q - d * 1.5, Q + d * 1.5, 1.6, 2 * k, { knock = 4, fx = item.fx, bag = w }, seen)
				end
			end, "mimosa clap")
		end
		S.seq({
			{ 1.5, function()
				S.anim(0.12, function(a)
					st.shut[N] = S.ease.back(a)
				end)
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TIMIDISSIMA!", c = cY, size = 1.2 })
				S.show("smoke", P + UP * 2, { c = cY, n = 8, r = 3 })
				local _, list = S.hit(u, P, 3.2, 8 * k, { knock = 14, up = 8, fx = item.fx, bag = w })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.5)
					S.show("label", list[j].u, { tx = "CHE TIMIDA!", c = cY, size = 0.8 })
				end
			end },
			{ 2.3, function()
				st.on = false
				S.fade(twig, 0.4)
				for i = 1, N do
					S.fade(lefts[i], 0.4)
					S.fade(rights[i], 0.4)
					S.fade(poms[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			branch(ps, item, w)
		end,
	}
end
