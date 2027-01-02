-- BIGIOTTERIA (stella T, shoot): le perline colorate che schizzano a ventaglio restano. Al primo colpo e poi
-- ogni quarto le perline di plastica si agganciano una all'altra al volo, "CLIC! CLIC! CLIC!", in un lungo
-- SERPENTONE di perle fucsia, azzurre e gialle. Il serpentone striscia per terra a zig-zag fino al nemico,
-- gli fa il girotondo attorno e si chiude ad anello come una collana (il cerchio e' l'avviso):
-- "COLLANA ALLACCIATA!". La perla di testa si alza a guardarlo... e "POP-POP-POP!": le perle si sganciano una dopo
-- l'altra e saltano via rimbalzando come palline matte, colpendolo da ogni parte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(255, 60, 170), Color3.fromRGB(80, 190, 255), Color3.fromRGB(255, 220, 50) }
	local NB = 10
	local LAG = 0.07
	local T1 = 0.7
	local T2 = 0.55

	local function snake(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], item.colors[3] or COLS[3] }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local S0 = S.ground(G.pos(u))
		local d = G.flatDir(S0, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 2.6
		local E0 = P - d * R
		local dist = (E0 - S0).Magnitude
		local beads = {}
		for i = 1, NB do
			local s = (i == 1) and 1.3 or 0.95
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cols[(i % 3) + 1], mat = "Glass", life = 3 })
		end
		-- la strada della testa: zig-zag fino al nemico, poi girotondo attorno a lui
		local function path(tau)
			if tau <= T1 then
				local a = math.max(0, tau) / T1
				return S0:Lerp(E0, a) + side * math.sin(a * math.pi * 3) * math.min(3, dist * 0.2) * (1 - a)
			end
			local an = (tau - T1) / T2 * math.pi * 2
			return P - d * (R * math.cos(an)) + side * (R * math.sin(an))
		end
		-- tau = tempo della testa, rr = raggio dell'anello, head = alzata della testa, free = perle sganciate
		local st = { tau = 0, rr = R, head = 0, free = false }
		S.loop(function(dt, t)
			if st.free or not beads[1].Parent then
				return false
			end
			st.tau = st.tau + dt
			for i = 1, NB do
				local bt = st.tau - (i - 1) * LAG
				local p = path(bt)
				if bt > T1 then
					p = P + (p - P) * (st.rr / R)
				end
				local y = 0.6 + math.abs(math.sin(t * 10 + i)) * 0.25
				if i == 1 then
					y = y + st.head
				end
				beads[i].CFrame = CFrame.new(p + UP * y)
			end
			return true
		end, 3)
		S.show("bubble", u, { tx = "CLIC! CLIC! CLIC!", c = cols[1] })
		S.warn(P, R + 0.8, 1.25, c)
		S.seq({
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.rr = R - 0.8 * a
				end)
				S.show("label", P + UP * 6, { tx = "COLLANA ALLACCIATA!", c = cols[2], size = 1 })
				local _, list = S.hit(u, P, R + 0.8, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "glue", 0.9, 1, u)
				end
			end },
			{ 1.45, function()
				S.anim(0.4, function(a)
					st.head = 2.5 * S.ease.back(a)
				end)
				S.warn(P, 4, 0.7, c)
				S.say(P + UP * 6, "...?", cols[3], 0.4)
			end },
			{ 2.15, function()
				st.free = true
				for i = 1, NB do
					G.after((i - 1) * 0.03, function()
						local b = beads[i]
						if not b.Parent then
							return
						end
						local an = i * math.pi * 2 / NB
						local to = S.ground(P + Vector3.new(math.cos(an), 0, math.sin(an)) * (5 + (i % 3))) + UP * 0.5
						S.fly(b, b.Position, to, 0.45, 3, function()
							S.fly(b, to, to + Vector3.new(math.cos(an), 0, math.sin(an)) * 2, 0.25, 1, function()
								S.fade(b, 0.2)
							end)
						end)
					end, "bigiotteria pop")
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "POP-POP-POP!", c = cols[1], size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = cols[2], n = 10 })
				S.hit(u, P, 4, 7 * k, { knock = 16, up = 8, stun = 0.4, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			snake(ps, item, w)
		end,
	}
end
