-- MURETTO A SECCO (stella S, shield): ti ripari dietro il muretto di sassi, come sempre. In piu' ai tuoi
-- piedi si mette in fila un secondo muretto, quello del CONFINE, e si mette a CAMMINARE verso il nemico:
-- l'ultimo sasso salta in testa alla fila, "UN PASSO!", poi il prossimo, "DUE PASSI!"... Il terzo sasso
-- atterra proprio sui suoi piedi (il cerchio e' l'avviso): "TOC!". Poi il muretto si offende: "QUESTO E'
-- IL MIO CONFINE!", e tutta la fila avanza di colpo, spingendolo via: "CONFINE SPOSTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 145, 135)
	local STONE2 = Color3.fromRGB(105, 100, 95)
	local MOSS = Color3.fromRGB(95, 140, 60)
	local GAP = 1.6
	local N = 7

	local function walk(ps, item)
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
		local cA = item.colors[1] or STONE
		local cB = item.colors[2] or STONE2
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- la fila: il sasso j sta a base + d * GAP * j; il primo davanti e' a P - d * 4.8
		local base = P - d * (4.8 + GAP * (N - 1))
		local L = 3.6
		local stones = {}
		for i = 1, N do
			local s = 1.5 + (i % 3) * 0.25
			stones[i] = {
				j = i - 1, hop = 0, from = 0,
				p = S.part({ size = Vector3.new(s * 1.1, s * 0.8, s), color = (i % 2 == 0) and cB or cA, mat = "Slate", life = L }),
				tilt = (i % 3 - 1) * 0.15,
			}
		end
		local moss = S.part({ size = Vector3.new(1, 0.25, 1.2), color = MOSS, mat = "Grass", life = L })
		local st = { push = 0, y = -2 }
		S.loop(function(dt, t)
			if not moss.Parent then
				return false
			end
			for i = 1, N do
				local s = stones[i]
				local jj = s.from + (s.j - s.from) * s.hop
				local pos = base + d * (GAP * jj + st.push) + UP * (0.7 + st.y + math.sin(s.hop * math.pi) * 4)
				s.p.CFrame = S.face(pos, d) * CFrame.Angles(s.tilt, s.hop * math.pi * 2, 0)
			end
			moss.CFrame = stones[4].p.CFrame * CFrame.new(0, 0.7, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -2 * (1 - S.ease.out(a))
		end)
		S.say(stones[N].p, "IN MARCIA!", cA, 0.5)
		local front = N - 1
		local calls = { "UN PASSO!", "DUE PASSI!", "TRE!" }
		local function hop(n, last)
			local best = stones[1]
			for i = 2, N do
				if stones[i].j < best.j then
					best = stones[i]
				end
			end
			front = front + 1
			best.from = best.j
			best.j = front
			best.hop = 0
			S.say(best.p, calls[n], cA, 0.35)
			S.anim(0.35, function(a)
				best.hop = a
			end, function()
				best.from = best.j
				S.fx("thud", { pos = base + d * (GAP * best.j), r = 2 })
				if last and u.alive then
					S.show("label", P + UP * 5, { tx = "TOC!", c = cB, size = 1.1 })
					S.hit(u, P, 2.6, 5 * k, { knock = 4, fx = item.fx, bag = bag })
				end
			end)
		end
		G.after(0.35, function()
			hop(1)
		end, "muretto passo")
		G.after(0.8, function()
			hop(2)
			S.warn(P, 2.6, 0.9, c)
		end, "muretto passo")
		G.after(1.35, function()
			hop(3, true)
		end, "muretto passo")
		G.after(1.75, function()
			S.say(stones[3].p, "QUESTO E' IL MIO CONFINE!", cB, 0.7)
			S.warn(P + d * 1, 3.6, 0.75, c)
			S.show("spot", P, { c = cA, dur = 0.7 })
		end, "muretto offeso")
		G.after(2.5, function()
			if not u.alive then
				return
			end
			S.anim(0.2, function(a)
				st.push = 3 * S.ease.out(a)
			end)
			S.show("label", P + UP * 6, { tx = "CONFINE SPOSTATO!", c = cA, size = 1.2 })
			S.shake(P, 0.4)
			S.hit(u, P - d * 1.5, 4.2, 9 * k, { knock = 28, up = 6, fx = item.fx, bag = bag })
		end, "muretto spinta")
		G.after(3.05, function()
			for i = 1, N do
				S.fade(stones[i].p, 0.4)
			end
			S.fade(moss, 0.4)
		end, "muretto fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				walk(ps, item)
			end, "muretto_secco")
		end,
	}
end
