-- GYOZA (stella S, summon): i cinque ravioli saltellanti ti balzano sui nemici come sempre. In piu' ogni
-- tanto il primo raviolo stende sotto il nemico un DISCO DI PASTA gigante (il cerchio e' l'avviso) e il bordo
-- comincia a fare le pieghette da solo, una dopo l'altra: "PIEGA... PIEGA... PIEGA...". Il ripieno e' lui!
-- All'ultima pieghetta il raviolo si chiude a borsellino, "PIZZICATO!", e lo strizza; poi si riapre di
-- scatto con uno sbuffo di vapore tiepido che lo fa volare via: "PUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(240, 225, 190)
	local CRISP = Color3.fromRGB(205, 150, 80)
	local N = 8
	local R = 4.2

	local function pleat(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or DOUGH
		local c2 = item.colors[2] or CRISP
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(t))
		local L = 3
		S.hold(me, 3)
		S.say(me.model, "TI FACCIO RIPIENO!", c2, 0.8)
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = c1, life = L })
		local pl = {}
		for i = 1, N do
			local an = (i - 1) * math.pi * 2 / N
			local o = Vector3.new(math.cos(an), 0, math.sin(an))
			pl[i] = { o = o, tg = Vector3.new(-o.Z, 0, o.X), th = 0, p = S.part({ size = Vector3.new(3.3, 4, 0.3), color = (i % 2 == 0) and c2 or c1, transp = 1, life = L }) }
		end
		local st = { s = 0.1 }
		S.loop(function()
			if not disc.Parent then
				return false
			end
			local D = R * 2.1 * st.s
			disc.Size = Vector3.new(0.3, D, D)
			disc.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, N do
				local q = pl[i]
				local v = q.o * math.cos(q.th) + UP * math.sin(q.th)
				local base = P + q.o * R * st.s + UP * 0.2
				q.p.CFrame = CFrame.fromMatrix(base + v * 2, q.tg, v)
				q.p.Transparency = (st.s < 0.9) and 1 or 0
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.s = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.warn(P, R, 1.5, c)
		local function lift(i, to, time)
			local q = pl[i]
			local from = q.th
			S.anim(time, function(a)
				q.th = from + (to - from) * a
			end)
		end
		for i = 1, N do
			G.after(0.3 + i * 0.1, function()
				lift(i, math.pi / 2, 0.15)
			end, "gyoza pieghetta")
		end
		local words = { "PIEGA...", "PIEGA...", "PIEGA..." }
		for i = 1, 3 do
			G.after(0.35 + i * 0.25, function()
				S.show("label", P + UP * (4 + i * 0.6), { tx = words[i], c = c2, size = 0.7 })
			end, "gyoza parole")
		end
		S.seq({
			{ 0.8, function()
				if S.alive(rec) and me.alive then
					S.hit(me, P, R, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				end
			end },
			{ 1.3, function()
				for i = 1, N do
					lift(i, 2.5, 0.2)
				end
			end },
			{ 1.5, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PIZZICATO!", c = c2, size = 1.2 })
				S.hit(me, P, R, 6 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
				S.warn(P, R, 0.6, c)
			end },
			{ 2.1, function()
				for i = 1, N do
					lift(i, 0.15, 0.15)
				end
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("smoke", P + UP * 2, { c = Color3.fromRGB(250, 250, 250), n = 6 })
				S.show("label", P + UP * 6, { tx = "PUFF!", c = c1, size = 1.3 })
				S.hit(me, P, R, 7 * k, { knock = 14, up = 16, fx = item.fx, bag = rec })
			end },
			{ 2.5, function()
				S.fade(disc, 0.4)
				for i = 1, N do
					S.fade(pl[i].p, 0.4)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- le pieghette le fa solo il primo raviolo (gli altri saltellano come sempre)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 26,
				pause = 2.8,
				fn = function(me, t)
					return pleat(me, t, rec)
				end,
			}
		end,
	}
end
