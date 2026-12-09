-- PAILLETTES (stella L, aura): brilli cosi' tanto che chi ti guarda non vede piu' niente, come sempre. In
-- piu' dodici PAILLETTES GIGANTI ti volano attorno ("LUSTRINI, IN SCENA!") e si posano per terra attorno al
-- nemico come un mosaico d'argento: sono PAILLETTES REVERSIBILI! (il cerchio e' l'avviso). Una passata di
-- mano invisibile, "SWISH!": si girano tutte in fila da argento a rosa, saltando su come palette e
-- sbalzandolo. Poi "E RITORNO!": la passata torna indietro, da rosa ad argento, e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local PINK = Color3.fromRGB(255, 80, 190)
	local N = 12

	local function sequins(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or SILVER
		local c2 = item.colors[2] or PINK
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local sq, off = {}, {}
		for j = 1, N do
			sq[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.7, 1.7) * sz, color = c1, mat = "Foil", life = 3.4 })
			local inner = (j <= 4)
			local a = inner and (j * math.pi / 2 + math.pi / 4) or ((j - 4) * math.pi / 4)
			local r = (inner and 1.6 or 3.6) * sz
			off[j] = side * (math.cos(a) * r) + d * (math.sin(a) * r)
		end
		-- go = volo verso il mosaico, front = dove passa l'onda (lungo side), dirn = verso dell'onda
		local st = { go = 0, front = -99, dirn = 1, flip = {} }
		for j = 1, N do
			st.flip[j] = 0
		end
		S.loop(function(dt, t)
			if not sq[1].Parent then
				return false
			end
			local U = (u.alive and u.root) and u.root.Position or P
			for j = 1, N do
				local a = j * 2 * math.pi / N
				local o = Vector3.new(math.cos(a + t * 4), 0, math.sin(a + t * 4))
				local A = U + o * 3.2 + UP * (1 + math.sin(t * 6 + j) * 0.8)
				local B = P + off[j] + UP * 0.2
				local p = A:Lerp(B, st.go) + UP * (6 * 4 * st.go * (1 - st.go))
				-- quando l'onda passa, la paillette salta e si gira di mezzo giro
				local x = off[j]:Dot(side)
				local target = ((st.front - x) * st.dirn > 0) and ((st.dirn > 0) and 1 or 0) or st.flip[j]
				if st.flip[j] ~= target then
					st.flip[j] = st.flip[j] + math.clamp(target - st.flip[j], -dt * 7, dt * 7)
				end
				local f = st.flip[j]
				local hop = math.sin(f * math.pi) * 1.6
				local cf
				if st.go < 1 then
					cf = CFrame.new(p) * CFrame.Angles(t * 5 + j, t * 3, 0)
				else
					cf = CFrame.lookAt(p + UP * hop, p + UP * hop + d) * CFrame.Angles(0, 0, f * math.pi) * CFrame.Angles(0, 0, math.pi / 2)
				end
				sq[j].CFrame = cf
				sq[j].Color = (f > 0.5) and c2 or c1
			end
			return u.alive
		end, 3.4)
		S.say(u.model, "LUSTRINI, IN SCENA!", c2, 0.7)
		S.anim(0.5, function(a)
			st.go = S.ease.inOut(a)
		end)
		local function wave(t0, dirn, txt, dmg, opts)
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					st.dirn = dirn
					S.say(P + UP * 6, txt, (dirn > 0) and c2 or c1, 0.5)
					S.anim(0.6, function(a)
						st.front = dirn * (-6 + 12 * a) * sz
					end)
				end },
				{ t0 + 0.3, function()
					if not u.alive then
						return
					end
					S.show("sparkle", P + UP * 2, { c = (dirn > 0) and c2 or c1, n = 10 })
					S.hit(u, P, 4.6 * sz, dmg, opts)
				end },
			})
		end
		S.seq({ { 0.5, function()
			if u.alive then
				S.warn(P, 4.6 * sz, 1.0, c)
				S.show("ring", P + UP * 0.2, { c = c1, r = 4.6 * sz, dur = 0.4 })
			end
		end } })
		wave(1.2, 1, "SWISH!", 5 * k, { knock = 4, up = 14, fx = item.fx, bag = bag })
		S.seq({ { 1.8, function()
			if u.alive then
				S.warn(P, 4.6 * sz, 0.7, c1)
			end
		end } })
		wave(2.2, -1, "E RITORNO!", 7 * k, { knock = 20, up = 8, fx = item.fx, bag = bag })
		S.seq({ { 3.0, function()
			for j = 1, N do
				S.fade(sq[j], 0.3)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sequins(ps, item)
		end,
	}
end
