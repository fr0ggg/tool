-- FAGIOLI SALTERINI (stella P, move): ti metti in tasca i fagioli e balzi altissimo come sempre. In piu'
-- tre FAGIOLONI con gli occhietti, che non stanno fermi un attimo, giocano alla CAVALLINA fino al nemico:
-- quello in fondo salta sopra gli altri due, "HOP!", "HIP!", "HOP!". Arrivati da lui gridano "SEI TU LA
-- CAVALLINA!" (il cerchio e' l'avviso) e gli saltano sopra uno alla volta, spingendogli giu' la schiena
-- con le manine: "HOP!", "HOP!" e per ultimo il fagiolone piu' ciccione, "HOPLA'!", che lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(150, 95, 55)
	local BEIGE = Color3.fromRGB(215, 185, 140)
	local INK = Color3.fromRGB(25, 25, 25)
	local HOPS = 4

	local function play(ps, item)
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
		local st = { d = d }
		S.loop(function(dt, t)
			if not beans[1].p.Parent then
				return false
			end
			for i = 1, 3 do
				local b = beans[i]
				local pos = b.pos + UP * (0.85 + b.y)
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
			S.seq({ { 0.2 + (h - 1) * 0.25, function()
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
				S.anim(0.22, function(a)
					b.pos = from:Lerp(to, a)
					b.y = (2.5 + sp * 0.3) * math.sin(a * math.pi)
				end)
				S.show("label", to + UP * 4, { tx = (h % 2 == 0) and "HIP!" or "HOP!", c = c2, size = 0.6 })
			end } })
		end
		S.seq({
			{ 1.2, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.say(P + UP * 6, "SEI TU LA CAVALLINA!", c1, 0.8)
				S.warn(P, 3.6, 0.75, c)
			end },
		})
		-- i tre salti sopra il nemico: il primo e' quello piu' avanti
		local WORDS = { "HOP!", "HOP!", "HOPLA'!" }
		for j = 1, 3 do
			S.seq({ { 1.7 + (j - 1) * 0.35, function()
				if not u.alive then
					return
				end
				local b = beans[order[4 - j]]
				local from = b.pos
				local E = e.alive and S.ground(G.pos(e)) or P
				local dd = G.flatDir(from, E)
				if dd.Magnitude < 0.1 then
					dd = st.d
				end
				st.d = dd
				local far = math.max(2.5, (Vector3.new(E.X, 0, E.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude)
				local to = S.ground(E + dd * far)
				if j == 3 then
					b.p.Size = Vector3.new(3.2, 2.4, 2.4)
				end
				S.anim(0.36, function(a)
					b.pos = from:Lerp(to, a)
					b.y = 5.5 * math.sin(a * math.pi)
				end)
				S.seq({ { 0.18, function()
					if not u.alive then
						return
					end
					S.show("label", E + UP * 7, { tx = WORDS[j], c = (j == 3) and c1 or c2, size = (j == 3) and 1.2 or 0.8 })
					if j < 3 then
						S.hit(u, E, 3.6, 3 * k, { knock = 3, fx = item.fx, bag = bag })
					else
						S.fx("thud", { pos = E, r = 3.6 })
						S.hit(u, E, 3.6, 7 * k, { knock = 14, up = 6, stun = 0.6, fx = item.fx, bag = bag })
					end
				end } })
			end } })
		end
		S.seq({
			{ 2.75, function()
				S.say(P + UP * 4, "ANCORA! ANCORA!", c2, 0.6)
				for i = 1, 3 do
					local b = beans[i]
					local from = b.pos
					local to = S.ground(from + st.d * 3)
					S.anim(0.3, function(x)
						b.pos = from:Lerp(to, x)
						b.y = 2.5 * math.sin(x * math.pi)
					end)
				end
			end },
			{ 3.1, function()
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
			G.after(0.05, function()
				play(ps, item)
			end, "fagioli_salterini")
		end,
	}
end
