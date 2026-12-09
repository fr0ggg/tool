-- BRACCIO ALLUNGABILE (stella M, melee): le pinzate da lontano restano. Al primo colpo e poi ogni quattro
-- il braccio a fisarmonica si allunga, "ALLUUUNGA!"... ma troppo: passa sopra il nemico e finisce dietro
-- di lui, "OPS, TROPPO!". La pinza afferra la prima cosa che trova (uno stivale, un pesce o una sveglia)
-- e torna indietro rasoterra: il nemico se la prende dritta nella schiena, "SBAM!" (il cerchio e' l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 210, 60)
	local RED = Color3.fromRGB(220, 50, 50)
	local N = 8
	local LOOT = {
		{ "shoe", "boot", "UNO STIVALE?!", Color3.fromRGB(120, 80, 50) },
		{ "fish", "fish", "UN PESCE?!", Color3.fromRGB(120, 170, 220) },
		{ "clock", "alarm", "UNA SVEGLIA?!", Color3.fromRGB(220, 60, 60) },
	}

	local function reach(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local cY = item.colors[1] or YEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local seg = {}
		for i = 1, N do
			seg[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = (i % 2 == 0) and cY or cR, mat = "Metal", life = L })
		end
		local jaws = {}
		for i = 1, 2 do
			jaws[i] = S.part({ size = Vector3.new(0.4, 0.4, 1.8), color = cR, mat = "Metal", life = L })
		end
		local loot = LOOT[math.random(1, #LOOT)]
		local prop = nil
		local st = { tip = G.pos(u) + UP * 3, open = 0.6, carry = false }
		S.loop(function(dt, t)
			if not seg[1].Parent then
				return false
			end
			if not (u.alive and u.root) then
				return false
			end
			local A = u.root.Position + d * 1.5 + UP * 0.5
			local tip = st.tip
			local len = (tip - A).Magnitude
			-- fisarmonica: piu' e' corta, piu' le stecche fanno zig-zag
			local zig = math.max(0.2, 2.4 - len * 0.1)
			local prev = A
			for i = 1, N do
				local a = i / N
				local q = A:Lerp(tip, a) + side * ((i % 2 == 0) and -zig or zig) * ((i == N) and 0 or 1)
				local p = seg[i]
				p.Size = Vector3.new(0.35, 0.35, math.max(0.2, (q - prev).Magnitude))
				p.CFrame = CFrame.lookAt(prev:Lerp(q, 0.5), q)
				prev = q
			end
			local dir = (tip - A).Magnitude > 0.1 and (tip - A).Unit or d
			local hcf = CFrame.lookAt(tip, tip + dir)
			jaws[1].CFrame = hcf * CFrame.Angles(0, st.open, 0) * CFrame.new(0, 0, -0.9)
			jaws[2].CFrame = hcf * CFrame.Angles(0, -st.open, 0) * CFrame.new(0, 0, -0.9)
			if st.carry and prop and prop.Parent then
				S.place(prop, CFrame.lookAt(tip + dir * 1.6, tip + dir * 3) * CFrame.Angles(0, t * 6, 0))
			end
			return true
		end, L)
		S.say(u.model, "ALLUUUNGA!", cY, 0.6)
		local far = P + d * 7
		S.seq({
			{ 0.05, function()
				local from = st.tip
				S.anim(0.45, function(a)
					st.tip = from:Lerp(far + UP * 2, a) + UP * math.sin(a * math.pi) * 5
				end)
			end },
			{ 0.55, function()
				S.say(far + UP * 4, "OPS, TROPPO!", cR, 0.6)
				prop = S.prop(loot[1], loot[2], { loot[4], cY }, 1.8)
				S.remove(prop, L)
				S.place(prop, CFrame.new(far + UP * 1))
				S.anim(0.2, function(a)
					st.open = 0.6 * (1 - a)
					st.tip = (far + UP * 2):Lerp(far + UP * 1.2, a)
				end)
			end },
			{ 0.8, function()
				st.carry = true
				S.say(far + UP * 5, loot[3], loot[4], 0.8)
				if e.alive then
					P = S.ground(G.pos(e))
				end
				far = P + d * 7
				S.warn(P, 4, 0.75, c)
			end },
			{ 1.2, function()
				local from = st.tip
				local to = P - d * 3 + UP * 1.2
				local hitDone = false
				S.anim(0.5, function(a)
					st.tip = from:Lerp(to, a * a)
					if not hitDone and a >= 0.7 then
						hitDone = true
						if u.alive then
							S.show("label", P + UP * 6, { tx = "SBAM!", c = cR, size = 1.3 })
							S.fx("pop", { c = loot[4], pos = P + UP * 2, r = 3 })
							S.hit(u, P + d * 1.5, 4, 9 * k, { knock = 20, up = 5, stun = 0.4, fx = item.fx, bag = w })
						end
					end
				end)
			end },
			{ 1.8, function()
				st.carry = false
				st.open = 0.6
				if prop and prop.Parent then
					S.fly(prop, S.cf(prop).Position, P + side * 6, 0.5, 4)
					S.fade(prop, 0.6)
				end
				S.say(u.model, "TIENILO, E' TUO!", cY, 0.6)
				local from = st.tip
				S.anim(0.4, function(a)
					st.tip = from:Lerp(G.pos(u) + d * 2 + UP * 3, a)
				end)
			end },
			{ 2.3, function()
				for i = 1, N do
					S.fade(seg[i], 0.3)
				end
				S.fade(jaws[1], 0.3)
				S.fade(jaws[2], 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			reach(ps, item, w)
		end,
	}
end
