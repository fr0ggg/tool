-- CARRUCOLA (stella I, sparo): il gancio che tira resta. Al primo colpo e poi ogni quarto, sopra il nemico
-- si pianta un treppiede di legno con la carrucola in cima (cerchio d'avviso): il gancio cala, "GANCIO IN PRESA!",
-- e "OH-ISSA!" lo tira su mentre dall'altra parte scende il sacco di contrappeso. Poi "CRIC... CRAC!":
-- la ruota della carrucola si stacca e rimbalza tre volte in testa al nemico, l'ultima con un "DOOONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local ROPE = Color3.fromRGB(215, 190, 140)

	local function hoist(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e or (item.carruFino or 0) > G.now() then
			return
		end
		item.carruFino = G.now() + 3.5
		local k = S.mul(item)
		local iron = item.colors[1] or Color3.fromRGB(120, 125, 135)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(250, 200, 40))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 11
		local top = P + UP * H
		-- il treppiede: tre gambe che salgono da terra fino alla cima
		for i = 1, 3 do
			local ang = i * math.pi * 2 / 3
			local foot = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4.5
			local mid = (foot + top) / 2
			S.part({ size = Vector3.new(0.5, (top - foot).Magnitude, 0.5), color = WOOD, mat = "Wood", life = 3.4,
				cf = CFrame.lookAt(mid, top) * CFrame.Angles(math.rad(90), 0, 0) })
		end
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.4, 2.4), color = iron, mat = "Metal", life = 3.4 })
		local hook = S.part({ size = Vector3.new(0.7, 1.2, 0.7), color = iron, mat = "Metal", life = 3.4 })
		local sack = S.part({ size = Vector3.new(1.6, 2, 1.6), color = Color3.fromRGB(190, 185, 170), mat = "Fabric", life = 3.4 })
		local rope = S.part({ size = Vector3.new(0.15, 1, 0.15), color = ROPE, mat = "Fabric", life = 3.4 })
		local st = { hook = H - 1.5, sack = 2, spin = 0, free = false }
		local wpos = top + UP * 0.6
		S.loop(function(dt, t)
			if not wheel.Parent then
				return false
			end
			st.spin = st.spin + dt * 8 * (st.turn or 0)
			if not st.free then
				wheel.CFrame = S.face(wpos, side) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(st.spin, 0, 0)
			end
			local hp = P + UP * st.hook
			hook.CFrame = CFrame.new(hp)
			sack.CFrame = CFrame.new(P + side * 1.3 + UP * st.sack)
			local len = (wpos - hp).Magnitude
			rope.Size = Vector3.new(0.15, len, 0.15)
			rope.CFrame = CFrame.lookAt((wpos + hp) / 2, wpos) * CFrame.Angles(math.rad(90), 0, 0)
			return true
		end, 3.4)
		S.anim(0.6, function(a)
			st.sack = 2 + (H - 4) * a
		end)
		S.warn(P, 3, 0.7, c)
		S.say(wheel, "CIGOLA...", ROPE, 0.6)
		local hooked = {}
		S.seq({
			{ 0.7, function()
				st.hook = 1.2
				S.show("label", P + UP * 6, { tx = "GANCIO IN PRESA!", c = c, size = 1 })
				local _, list = S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					hooked[#hooked + 1] = list[i].u
					S.status(list[i].u, "glue", 0.5, 1, u)
				end
			end },
			{ 1.0, function()
				st.turn = 1
				S.say(top + UP * 2, "OH-ISSA!", c, 0.8)
				S.anim(0.6, function(a)
					st.hook = 1.2 + (H - 4) * a
					st.sack = (H - 2) - (H - 4) * a
				end)
				for i = 1, #hooked do
					S.hitOne(u, hooked[i], 3 * k, { knock = 0, up = 42, fx = item.fx, bag = w })
				end
			end },
			{ 1.6, function()
				st.turn = 0
				S.say(wheel, "CRIC... CRAC!", Color3.new(1, 1, 1), 0.7)
				S.show("shake", wheel, { n = 3 })
				S.warn(P, 4, 0.6, c)
			end },
			{ 2.2, function()
				st.free = true
				S.warn(P, 4, 1.1, c)
				S.fade(rope, 0.2)
				S.fade(hook, 0.3)
			end },
		})
		-- la ruota si stacca e rimbalza tre volte sul nemico
		local hops = { { 2.2, 0.35, 5, 3 * k, 0 }, { 2.55, 0.35, 4, 3 * k, 0 }, { 2.9, 0.4, 7, 5 * k, 30 } }
		for i = 1, #hops do
			local h = hops[i]
			G.after(h[1], function()
				if not (u.alive and wheel.Parent) then
					return
				end
				local from = (i == 1) and wpos or (P + UP * 1.2)
				S.fly(wheel, from, P + UP * 1.2, h[2], h[3], function()
					S.fx("thud", { pos = P, r = 3 })
					S.show("label", P + UP * 5, { tx = (i == 3) and "DOOONG!" or "DONG!", c = iron, size = 0.8 + i * 0.15 })
					S.hit(u, P, 4, h[4], { knock = h[5], up = (i == 3) and 15 or nil, stun = 0.3, fx = item.fx, bag = w })
					if i == 3 then
						S.fade(wheel, 0.4)
						S.fade(sack, 0.4)
					end
				end, 1)
			end, "carrucola")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			hoist(ps, item, w)
		end,
	}
end
