-- FAGIOLI SALTERINI (stella P, move): ti metti in tasca i fagioli e balzi altissimo come sempre. In piu'
-- tre FAGIOLONI con gli occhietti, che non stanno fermi un attimo, giocano alla CAVALLINA fino al nemico:
-- quello in fondo salta sopra gli altri due, "HOP!", "HIP!", "HOP!". Arrivati vicino si arrampicano uno
-- sull'altro in una torre traballante, "TORRE!", che oscilla sopra di lui (il cerchio e' l'avviso) e poi
-- crolla: "CROLLO!". I fagioloni rimbalzano via ridacchiando: "ANCORA! ANCORA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(150, 95, 55)
	local BEIGE = Color3.fromRGB(215, 185, 140)
	local INK = Color3.fromRGB(25, 25, 25)
	local HOPS = 4

	local function play(ps, item)
		S.fx("coins", { pos = Vector3.new() })
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		for q = 1, 12 do
			G.after(q * 0.25, function()
				local hh = G.pos(e).Y - S.ground(G.pos(e)).Y
				local dd2 = (G.pos(e) - P).Magnitude
				if hh > 6 then S.fx("drop", { pos = Vector3.new() }) end
				if dd2 > 5 then S.fx("heal", { pos = Vector3.new() }) end
			end, "dbg")
		end
		local bag = { item = item }
		local c1 = item.colors[1] or BROWN
		local c2 = item.colors[2] or BEIGE
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = S.ground(G.pos(u) + d * 2)
		local dist = math.min(40, math.max(6, (P - A).Magnitude - 2.5))
		local sp = dist / (HOPS + 2)
		local L = 3.5
		local beans = {}
		for i = 1, 3 do
			beans[i] = {
				p = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.7, 1.7), color = (i == 2) and c2 or c1, mat = "SmoothPlastic", life = L }),
				e1 = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = INK, life = L }),
				e2 = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = INK, life = L }),
				pos = A + d * ((i - 1) * sp), y = 0,
			}
		end
		local st = { tower = false, tilt = 0, base = nil, d = d }
		S.loop(function(dt, t)
			if not beans[1].p.Parent then
				return false
			end
			for i = 1, 3 do
				local b = beans[i]
				local pos = b.pos + UP * (0.85 + b.y)
				if st.tower and b.lvl then
					pos = st.base + (UP * math.cos(st.tilt) + st.d * math.sin(st.tilt)) * (0.85 + 1.6 * b.lvl)
				end
				local F = S.face(pos, st.d) * CFrame.Angles(0, 0, math.sin(t * 30 + i * 2) * 0.12)
				b.p.CFrame = F * CFrame.Angles(0, math.pi / 2, 0)
				b.e1.CFrame = F * CFrame.new(-0.35, 0.55, -0.95)
				b.e2.CFrame = F * CFrame.new(0.35, 0.55, -0.95)
			end
			return u.alive
		end, L)
		S.say(A + UP * 4, "PRONTI?", c1, 0.4)
		local order = { 1, 2, 3 }
		for h = 1, HOPS do
			S.seq({ { 0.3 + (h - 1) * 0.3, function()
				if not u.alive then
					return
				end
				local back = table.remove(order, 1)
				local b = beans[back]
				local from = b.pos
				local front = beans[order[2]].pos
				local E = e.alive and S.ground(G.pos(e)) or P
				local dd = G.flatDir(front, E)
				if dd.Magnitude < 0.1 then
					dd = st.d
				end
				st.d = dd
				local gap = (Vector3.new(E.X, 0, E.Z) - Vector3.new(front.X, 0, front.Z)).Magnitude - 2.5
				local to = S.ground(front + dd * math.clamp(gap / (HOPS - h + 1), 0.8, 12))
				order[#order + 1] = back
				S.anim(0.26, function(a)
					b.pos = from:Lerp(to, a)
					b.y = (2.5 + sp * 0.3) * math.sin(a * math.pi)
				end)
				S.show("label", to + UP * 4, { tx = (h % 2 == 0) and "HIP!" or "HOP!", c = c2, size = 0.6 })
			end } })
		end
		S.seq({
			{ 1.5, function()
				st.base = S.ground(beans[order[3]].pos)
				if e.alive then
					P = S.ground(G.pos(e))
				end
				local dd = G.flatDir(st.base, P)
				if dd.Magnitude > 0.1 then
					st.d = dd
				end
				beans[order[3]].lvl = 0
				for j = 2, 1, -1 do
					local b = beans[order[j]]
					b.lvl = 3 - j
				end
				st.tower = true
				S.fx("jump", { c = c2, pos = st.base })
				S.say(st.base + UP * 6.5, "TORRE!", c1, 0.6)
				S.warn(P, 3.6, 0.85, c)
			end },
			{ 1.9, function()
				S.anim(0.45, function(a)
					st.tilt = math.sin(a * math.pi * 3) * 0.25
				end)
			end },
			{ 2.35, function()
				S.anim(0.22, function(a)
					st.tilt = 1.45 * a * a
				end)
			end },
			{ 2.57, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CROLLO!", c = c1, size = 1.2 })
				S.fx("thud", { pos = P, r = 3.6 })
				S.hit(u, P, 3.6, 10 * k, { knock = 12, up = 8, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				st.tower = false
				for i = 1, 3 do
					local b = beans[i]
					local a = i * 2.1
					local from = S.ground(P)
					local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6)
					S.anim(0.4, function(x)
						b.pos = from:Lerp(to, x)
						b.y = 3 * math.sin(x * math.pi)
					end)
				end
				S.say(P + UP * 4, "ANCORA! ANCORA!", c2, 0.6)
			end },
			{ 3.15, function()
				for i = 1, 3 do
					S.fade(beans[i].p, 0.3)
					S.fade(beans[i].e1, 0.3)
					S.fade(beans[i].e2, 0.3)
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
			G.after(0.1, function()
				play(ps, item)
			end, "fagioli_salterini")
		end,
	}
end
