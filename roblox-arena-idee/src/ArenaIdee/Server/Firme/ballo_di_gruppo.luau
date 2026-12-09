-- BALLO DI GRUPPO (stella P, aura): tutti a ballare e i nemici non capiscono piu' nulla, come sempre. In piu'
-- parte il ballo inventato del villaggio, "L'ONDA LUNGA!": sei ballerini spuntano in fila da te fino al
-- nemico e alzano le braccia uno dopo l'altro, un'onda che corre lungo la fila (il cerchio e' l'avviso)
-- finche' l'ultimo gli da' un colpetto d'anca: "BUM!". Poi tutti gli fanno il girotondo attorno, "E
-- BATTI LE MANI!", e al battimani finale "CLAP!" lui salta in aria tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(240, 60, 170)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local SKIN = Color3.fromRGB(240, 200, 160)
	local N = 6

	local function dance(ps, item)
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
		local c1 = item.colors[1] or FUCHSIA
		local c2 = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = O + d * 3
		local Z = P - d * 2.6
		local L = 3.8
		local dn = {}
		for i = 1, N do
			local col = (i % 2 == 0) and c2 or c1
			dn[i] = {
				body = S.part({ size = Vector3.new(1.3, 2, 0.8), color = col, life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = SKIN, life = L }),
				armL = S.part({ size = Vector3.new(0.35, 1.5, 0.35), color = col, life = L }),
				armR = S.part({ size = Vector3.new(0.35, 1.5, 0.35), color = col, life = L }),
				pos = A:Lerp(Z, (i - 1) / (N - 1)),
				face = d,
				hop = 0,
				arms = 0,
				lean = 0,
				grow = 0,
			}
		end
		local st = { clap = 0 }
		S.loop(function(dt, t)
			if not dn[1].body.Parent then
				return false
			end
			for i = 1, N do
				local x = dn[i]
				local g = x.grow
				local cf = CFrame.lookAt(x.pos + UP * (2 * g + x.hop), x.pos + UP * (2 * g + x.hop) + x.face) * CFrame.Angles(0, 0, x.lean + math.sin(t * 8 + i) * 0.08)
				x.body.Size = Vector3.new(1.3, 2, 0.8) * math.max(0.05, g)
				x.body.CFrame = cf
				x.head.CFrame = cf * CFrame.new(0, 1.6 * g, 0)
				local ang = x.arms * 2.6 + st.clap * math.abs(math.sin(t * 14)) * 0.5
				x.armL.CFrame = cf * CFrame.new(-0.85, 0.8, 0) * CFrame.Angles(0, 0, -ang) * CFrame.new(0, -0.7, 0)
				x.armR.CFrame = cf * CFrame.new(0.85, 0.8, 0) * CFrame.Angles(0, 0, ang) * CFrame.new(0, -0.7, 0)
			end
			return u.alive
		end, L)
		for i = 1, N do
			G.after(0.05 * i, function()
				S.anim(0.25, function(a)
					dn[i].grow = S.ease.back(a)
				end)
			end)
		end
		S.say(A + UP * 5, "L'ONDA LUNGA!", c2, 0.8)
		S.warn(P, 3.6, 1.1, c)
		-- l'onda: ognuno salta e alza le braccia dopo il vicino
		for i = 1, N do
			G.after(0.55 + i * 0.12, function()
				S.anim(0.3, function(a)
					dn[i].hop = math.sin(a * math.pi) * 1.4
					dn[i].arms = math.sin(a * math.pi)
				end)
			end)
		end
		local Q = P
		S.seq({
			{ 1.3, function()
				S.anim(0.2, function(a)
					dn[N].lean = -0.6 * math.sin(a * math.pi)
					dn[N].pos = Z + d * 1.2 * math.sin(a * math.pi)
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BUM!", c = c1, size = 1.3 })
				local _, list = S.hit(u, P, 3.6, 6 * k, { knock = 12, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1)
				end
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				local e2 = S.enemy(u, 50)
				Q = S.ground(e2 and G.pos(e2) or P)
				S.warn(Q, 5.5, 1.2, c)
				S.say(Q + UP * 6, "E BATTI LE MANI!", c2, 0.9)
				local from = {}
				for i = 1, N do
					from[i] = dn[i].pos
				end
				S.anim(1.1, function(a)
					for i = 1, N do
						local ang = i * 2 * math.pi / N + a * 4
						local ring = Q + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 5
						local p = from[i]:Lerp(ring, math.min(1, a * 2.5))
						dn[i].pos = p
						local f = G.flatDir(p, Q)
						if f.Magnitude > 0.1 then
							dn[i].face = f
						end
					end
				end)
				st.clap = 1
			end },
			{ 2.9, function()
				st.clap = 0
				for i = 1, N do
					dn[i].arms = 1
				end
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 6, { tx = "CLAP!", c = c2, size = 1.5 })
				S.show("confetti", Q + UP * 3, { c = c1, c2 = c2, n = 18 })
				S.hit(u, Q, 5.5, 7 * k, { knock = 4, up = 20, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 3.3, function()
				for i = 1, N do
					S.fade(dn[i].body, 0.4)
					S.fade(dn[i].head, 0.4)
					S.fade(dn[i].armL, 0.4)
					S.fade(dn[i].armR, 0.4)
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
			G.after(0.15, function()
				dance(ps, item)
			end, "ballo_di_gruppo")
		end,
	}
end
