-- MARGHERITA (stella Q, shoot): i petali sparati che fanno innamorare restano. Al primo colpo e poi ogni
-- quattro, attorno al nemico spuntano sei margherite una alla volta e ognuna dice la sua: "M'AMA!",
-- "NON M'AMA!"... Poi i gambi si intrecciano come fanno i bambini sul prato: "CORONCINA!", l'anello di
-- fiori si stringe e lo lega (il cerchio rosa e' l'avviso). Alla fine la coroncina salta e gli si posa
-- in testa: "RE DEL PRATO!", e lui vola via incantato tra i cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(252, 252, 248)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local STEM = Color3.fromRGB(90, 175, 70)
	local PINK = Color3.fromRGB(255, 120, 170)
	local N = 6

	local function crown(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or WHITE
		local cC = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, PINK)
		local st = { n = 0, r = 4.2, lift = 0, on = true, P = S.ground(G.pos(e)) }
		local heads, stems = {}, {}
		for i = 1, N do
			heads[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = cP, transp = 1, life = 3.2 })
			stems[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = STEM, mat = "Grass", transp = 1, life = 3.2 })
		end
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cC, transp = 1, life = 3.2 })
		S.loop(function(dt, t)
			if not (st.on and heads[1].Parent) then
				return false
			end
			if e.alive and not st.lock then
				st.P = S.ground(G.pos(e))
			end
			local C = st.P + UP * (0.9 + st.lift)
			for i = 1, N do
				local a = i * math.pi * 2 / N + t * 0.6 * (st.lift > 0 and 4 or 1)
				local A = C + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
				local a2 = (i + 1) * math.pi * 2 / N + t * 0.6 * (st.lift > 0 and 4 or 1)
				local B = C + Vector3.new(math.cos(a2), 0, math.sin(a2)) * st.r
				local on = st.n >= i
				heads[i].Transparency = on and 0 or 1
				heads[i].CFrame = CFrame.new(A + UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2)
				local link = st.n >= N
				stems[i].Transparency = link and 0 or 1
				stems[i].Size = Vector3.new(0.25, 0.25, math.max(0.2, (B - A).Magnitude))
				stems[i].CFrame = CFrame.lookAt((A + B) / 2, B)
			end
			dot.Transparency = st.n >= 1 and 0 or 1
			dot.CFrame = CFrame.new(heads[math.max(1, st.n)].Position + UP * 0.2)
			return true
		end, 3.2)
		for i = 1, N do
			G.after(0.1 + i * 0.12, function()
				st.n = i
				local txt = (i % 2 == 1) and "M'AMA!" or "NON M'AMA!"
				S.show("label", heads[i].Position + UP * 2, { tx = txt, c = (i % 2 == 1) and PINK or cP, size = 0.6 })
			end, "margherita conta")
		end
		S.seq({
			{ 0.9, function()
				st.lock = true
				S.warn(st.P, 4.6, 0.5, c)
				S.say(st.P + UP * 5, "CORONCINA!", STEM, 0.8)
				S.anim(0.45, function(a)
					st.r = 4.2 - 2.6 * S.ease.inOut(a)
				end)
			end },
			{ 1.4, function()
				if not (u.alive and w.item == item) then
					return
				end
				local P = st.P
				local _, list = S.hit(u, P, 4.6, 4 * k, { knock = 0, fx = item.fx, bag = w })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1)
				end
				S.show("glyphs", P + UP * 3, { tx = "?", c = cP, n = 4, mode = "orbit", r = 2 })
				if e.alive then
					st.P = S.ground(G.pos(e))
				end
				S.warn(st.P, 3.2, 0.6, c)
			end },
			{ 1.6, function()
				S.anim(0.5, function(a)
					st.lift = 4.5 * math.sin(a * math.pi * 0.5)
					st.r = 1.6 - 0.4 * a
				end)
			end },
			{ 2.0, function()
				if not (u.alive and w.item == item) then
					return
				end
				local P = st.P
				S.show("label", P + UP * 8, { tx = "RE DEL PRATO!", c = cC, size = 1.2 })
				S.show("glyphs", P + UP * 4, { tx = "♥", c = PINK, n = 10, mode = "burst", r = 3 })
				S.fx("pop", { c = PINK, pos = P + UP * 4, r = 3 })
				local _, list = S.hit(u, P, 3.2, 7 * k, { knock = 12, up = 26, fx = item.fx, bag = w })
				for j = 1, #list do
					S.status(list[j].u, "charm", 1.2, 1, u)
				end
			end },
			{ 2.6, function()
				st.on = false
				for i = 1, N do
					S.fade(heads[i], 0.4)
					S.fade(stems[i], 0.4)
				end
				S.fade(dot, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			crown(ps, item, w)
		end,
	}
end
