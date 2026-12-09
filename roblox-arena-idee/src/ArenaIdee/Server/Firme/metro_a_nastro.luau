-- METRO A NASTRO (stella Q, melee): le frustate lunghe restano. Al primo colpo e poi ogni quarto il metro tira
-- fuori il nastro giallo dritto in orizzontale, sopra il nemico e oltre: "ANCORA UN PO'... UN ALTRO PO'...". Piu'
-- si allunga piu' si incurva e trema (il cerchio e' l'avviso) finche' "CRIC!": il nastro cede, la parte in punta si
-- piega e gli si abbatte addosso, "FLAP!". Poi si riavvolge di colpo, "ZZZIP!", e il gancetto lo frusta ripassando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 205, 40)
	local BLK = Color3.fromRGB(35, 35, 40)
	local N = 10

	local function tape(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.nastroT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLK
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u)) + d * 1.5 + UP * 3.2
		local dist = math.max(5, (P - A).Magnitude)
		local full = dist + 4
		local kinkS = math.clamp((dist - 3) / full, 0.3, 0.85)
		local life = 2.7
		local case = S.part({ size = Vector3.new(2.6, 2.6, 1.6), color = cY, life = life, cf = S.face(A - d * 1, d) })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.7, 1.8, 1.8), color = cB, life = life, cf = S.face(A - d * 1, d) })
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.9, 0.1, 1), color = cY, transp = 1, life = life })
		end
		local hook = S.part({ size = Vector3.new(1, 0.7, 0.2), color = cB, mat = "Metal", life = life })
		-- len: nastro fuori; sag: quanto si incurva; fold: piega della punta (0 dritta, 1 a terra); wob: tremito
		local st = { len = 0, sag = 0, fold = 0, wob = 0 }
		local function at(s, t)
			local kS = math.min(s, kinkS)
			local p = A + d * (st.len * kS) - UP * (st.sag * kS * kS + math.sin(t * 16) * st.wob * kS)
			if s > kinkS then
				local Lf = st.len * (s - kinkS)
				local h = math.max(0.5, p.Y - P.Y)
				local th = st.fold * math.asin(math.min(1, h / math.max(0.5, st.len * (1 - kinkS))))
				p = p + d * (Lf * math.cos(th)) - UP * (Lf * math.sin(th) + st.sag * (s - kinkS) * 0.5)
			end
			return p
		end
		S.loop(function(dt, t)
			if not case.Parent then
				return false
			end
			local prevP = at(0, t)
			for i = 1, N do
				local q = at(i / N, t)
				local seg = segs[i]
				seg.Transparency = (st.len > 0.2) and 0 or 1
				seg.Size = Vector3.new(0.9, 0.1, math.max(0.1, (q - prevP).Magnitude + 0.05))
				seg.CFrame = CFrame.lookAt((prevP + q) / 2, q)
				prevP = q
			end
			hook.CFrame = S.face(prevP, d)
			return true
		end, life)
		S.say(case, "ANCORA UN PO'...", cB, 0.5)
		S.warn(P, 3.4, 1.3, c)
		S.anim(1, function(a)
			st.len = full * S.ease.out(a)
			st.sag = 1.6 * a * a
			st.wob = 0.25 * a
		end)
		S.seq({
			{ 0.55, function()
				S.say(case, "UN ALTRO PO'...", cB, 0.5)
			end },
			{ 1.3, function()
				if not (u.alive and case.Parent) then
					return
				end
				st.wob = 0
				S.show("label", at(kinkS, 0) + UP * 2, { tx = "CRIC!", c = cB, size = 1 })
				S.anim(0.18, function(a)
					st.fold = a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "FLAP!", c = cY, size = 1.3 })
					S.fx("poof", { c = cY, pos = P + UP, r = 2.5 })
					S.hit(u, P, 3.4, 6 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
				end)
				S.warn(P, 3, 0.6, c)
			end },
			{ 2.05, function()
				if not (u.alive and case.Parent) then
					return
				end
				S.say(case, "ZZZIP!", cY, 0.5)
				local seen = {}
				local L0 = st.len
				local prev = at(1, 0)
				S.anim(0.22, function(a)
					st.len = L0 * (1 - a)
					local now = at(1, 0)
					S.sweep(u, prev, now, 2.6, 5 * k, { knock = 14, up = 4, fx = item.fx, bag = bag }, seen)
					prev = now
				end, function()
					S.show("label", A + UP * 2, { tx = "SCHIOCC!", c = cY, size = 1.1 })
				end)
			end },
			{ 2.4, function()
				S.fade(case, 0.25)
				S.fade(ring, 0.25)
				S.fade(hook, 0.25)
				for i = 1, N do
					S.fade(segs[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.nastroT or 0) then
				return
			end
			tape(ps, item, w)
		end,
	}
end
