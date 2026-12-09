-- POZIONE DI FORZA (stella H, potere): bevi e colpisci molto piu' forte, come sempre. In piu' dietro di te
-- si alza la tua SAGOMA MUSCOLOSA, gigante e luminosa, che fa le pose da campione di culturismo: "BICIPITE!",
-- "PETTORALI!" e "DOPPIO BICIPITE!". Ogni posa e' cosi' potente che manda un'onda di forza lungo il terreno
-- fino al nemico (il cerchio avvisa prima di ogni onda): due spintarelle e poi, con la posa finale, un'onda
-- enorme che lo fa volare: "CHE FORZA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function poses(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 140, 40))
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.1
		local function glow(size, shape)
			return S.part({ size = size, shape = shape, color = c, neon = true, transp = 0.55, life = L })
		end
		local torso = glow(Vector3.new(4, 4, 1.8))
		local head = glow(Vector3.new(2, 2, 2), "Ball")
		local arm = {}
		for i = 1, 2 do
			arm[i] = { up = glow(Vector3.new(1, 1, 2.2)), lo = glow(Vector3.new(0.9, 0.9, 2)), fist = glow(Vector3.new(1.3, 1.3, 1.3), "Ball"), bic = glow(Vector3.new(1.3, 1.3, 1.3), "Ball"), sh = 0.3, el = 0.2 }
		end
		local st = { grow = 0, chest = 0, flex = 0 }
		local function bar(p, a, b)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
		S.loop(function()
			if not (torso.Parent and u.alive and u.root) then
				return false
			end
			local g = st.grow
			local base = S.face(S.ground(G.pos(u)) - d * 2, d)
			torso.Size = Vector3.new(4 + st.chest * 1.5, 4, 1.8) * g
			torso.CFrame = base * CFrame.new(0, 5 * g, 0)
			head.CFrame = base * CFrame.new(0, 8 * g, 0)
			for i = 1, 2 do
				local a, s = arm[i], (i == 1) and -1 or 1
				local S0 = base * Vector3.new(s * 2.6 * g, 6.5 * g, 0)
				local du = base:VectorToWorldSpace(Vector3.new(s * math.sin(a.sh), -math.cos(a.sh), 0))
				local df = base:VectorToWorldSpace(Vector3.new(s * math.sin(a.sh + a.el), -math.cos(a.sh + a.el), 0))
				local E = S0 + du * 2.2 * g
				local F = E + df * 2 * g
				bar(a.up, S0, E)
				bar(a.lo, E, F)
				a.fist.CFrame = CFrame.new(F)
				local b = (1 + st.flex) * g
				a.bic.Size = Vector3.new(1.3, 1.3, 1.3) * b
				a.bic.CFrame = CFrame.new(S0:Lerp(E, 0.6) + UP * 0.4 * st.flex)
			end
			return true
		end, L)
		S.say(u.model, "UN SORSO... MUSCOLI!", c, 0.7)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		-- una posa: braccia nella posizione (sinistro, destro), poi l'onda di forza fino al nemico
		local function pose(word, l, r, chest, dmg, opts, big)
			if not (u.alive and torso.Parent) then
				return
			end
			local from = { arm[1].sh, arm[1].el, arm[2].sh, arm[2].el, st.chest }
			S.anim(0.2, function(a)
				arm[1].sh = from[1] + (l[1] - from[1]) * a
				arm[1].el = from[2] + (l[2] - from[2]) * a
				arm[2].sh = from[3] + (r[1] - from[3]) * a
				arm[2].el = from[4] + (r[2] - from[4]) * a
				st.chest = from[5] + (chest - from[5]) * a
				st.flex = math.sin(a * math.pi) * 0.6
			end)
			S.say(head, word, c, 0.6)
			local A = S.ground(G.pos(u))
			local wave = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = c, neon = true, transp = 0.3, life = 0.8 })
			S.anim(0.4, function(a)
				local q = A:Lerp(P, a) + UP * 0.4
				local w = (big and 3 or 2) + a * (big and 5 or 2)
				wave.Size = Vector3.new(0.3, w, w)
				wave.CFrame = CFrame.lookAt(q, q + d) * CFrame.Angles(0, math.pi / 2, 0)
			end, function()
				S.fade(wave, 0.15)
				if not u.alive then
					return
				end
				S.fx(big and "quake" or "pulse", { c = c, pos = P, r = big and 4.5 or 3.5 })
				S.hit(u, P, big and 4.5 or 3.5, dmg * k, opts)
			end)
		end
		S.seq({
			{ 0.2, function() S.warn(P, 3.5, 0.7, c) end },
			{ 0.5, function() pose("BICIPITE!", { math.pi / 2, math.pi / 2 }, { 0.3, 0.2 }, 0, 3, { knock = 6, fx = item.fx, bag = bag }) end },
			{ 1.0, function() S.warn(P, 3.5, 0.65, c) end },
			{ 1.25, function() pose("PETTORALI!", { 0.6, 1.9 }, { 0.6, 1.9 }, 1, 3, { knock = 6, fx = item.fx, bag = bag }) end },
			{ 1.8, function() S.warn(P, 4.5, 0.7, c) end },
			{ 2.1, function()
				pose("DOPPIO BICIPITE!", { math.pi / 2, math.pi / 2 }, { math.pi / 2, math.pi / 2 }, 0.4, 8, { knock = 20, up = 14, stun = 0.5, fx = item.fx, bag = bag }, true)
			end },
			{ 2.55, function()
				if u.alive then
					S.show("label", P + UP * 7, { tx = "CHE FORZA!", c = c, size = 1.3 })
				end
			end },
			{ 2.7, function()
				for _, p in ipairs({ torso, head }) do
					S.fade(p, 0.35)
				end
				for i = 1, 2 do
					for _, p in ipairs({ arm[i].up, arm[i].lo, arm[i].fist, arm[i].bic }) do
						S.fade(p, 0.35)
					end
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
			poses(ps, item)
		end,
	}
end
