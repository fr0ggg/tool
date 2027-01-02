-- DIECI E LODE (stella M, buff): ti senti un genio e picchi fortissimo, come sempre. In piu' compare il
-- voto in oro: lo "0" resta sospeso a mezz'aria davanti al nemico come un cerchio da circo, l'"1" prende la
-- rincorsa ("RINCORSA..."), salta e si TUFFA dentro lo zero ("HOP!"), e atterra di pancia proprio su di
-- lui (il cerchio e' l'avviso). Lo zero gli piomba accanto e insieme fanno il voto: "DIECI!". Per finire
-- "E LODE!": una corona d'alloro ti gira sopra la testa tra le scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local NR = 8

	local function grade(ps, item)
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
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 240, 120))
		local U0 = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U0, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local H = P - d * 5 + UP * 5
		local ring = {}
		for i = 1, NR do
			ring[i] = S.part({ size = Vector3.new(0.7, 2.2, 0.9), color = cG, mat = "Metal", life = L })
		end
		local one = S.part({ size = Vector3.new(1.2, 6, 1.2), color = cG, mat = "Metal", life = L })
		local nib = S.part({ size = Vector3.new(1.2, 0.8, 1.8), color = cG, mat = "Metal", life = L })
		-- hp: centro dello zero; op/pitch: posizione e inclinazione dell'uno
		local st = { hp = H + UP * 20, op = U0 + d * 2 + UP * 3, pitch = 0 }
		S.loop(function()
			if not one.Parent then
				return false
			end
			local hc = CFrame.lookAt(st.hp, st.hp + d)
			for i = 1, NR do
				local a = i / NR * math.pi * 2
				ring[i].CFrame = hc * CFrame.new(math.cos(a) * 2.6, math.sin(a) * 2.6, 0) * CFrame.Angles(0, 0, a)
			end
			local oc = CFrame.lookAt(st.op, st.op + d) * CFrame.Angles(-st.pitch, 0, 0)
			one.CFrame = oc
			nib.CFrame = oc * CFrame.new(0, 2.6, -0.6) * CFrame.Angles(0.6, 0, 0)
			return true
		end, L)
		local top = st.hp
		S.anim(0.35, function(a)
			st.hp = top:Lerp(H, S.ease.back(a))
		end)
		S.say(st.op + UP * 4, "RINCORSA...", cG, 0.6)
		S.warn(P, 3.5, 1.25, c)
		S.seq({
			-- corre verso lo zero
			{ 0.3, function()
				local a0 = st.op
				local b0 = H - d * 5 + UP * -2
				S.anim(0.4, function(a)
					st.op = a0:Lerp(b0, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 0.6
				end)
			end },
			-- il tuffo dentro lo zero, giu' fino a lui
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.say(H + UP * 4, "HOP!", cG, 0.4)
				local a0 = st.op
				local land = P + UP * 0.8
				S.anim(0.55, function(a)
					local p = a0:Lerp(land, a)
					st.op = p + UP * (4 * math.sin(a * math.pi))
					st.pitch = 1.57 * math.min(1, a * 1.6)
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLAF!", c = cG, size = 1.1 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(u, P, 3.5, 8 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
				-- lo zero gli piomba accanto: avviso subito
				S.warn(P + side * 2.4, 3, 0.55, c)
				local h0 = st.hp
				G.after(0.25, function()
					S.anim(0.3, function(a)
						st.hp = h0:Lerp(P + side * 2.4 + UP * 2.6, a * a)
					end)
				end, "dieci_e_lode")
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "DIECI!", c = cG, size = 1.5 })
				S.shake(P, 0.4)
				S.hit(u, P + side * 2.4, 3, 5 * k, { knock = 18, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.fade(one, 0.4)
				S.fade(nib, 0.4)
				for i = 1, NR do
					S.fade(ring[i], 0.4)
				end
				if not u.alive then
					return
				end
				S.title(u, "E LODE!", cG)
				S.show("sparkle", u.model or G.pos(u), { c = cG, n = 12 })
				local leaves = {}
				for i = 1, 6 do
					leaves[i] = S.part({ size = Vector3.new(0.4, 0.2, 0.9), color = LEAF, life = 1.4 })
				end
				S.anim(1.3, function(a)
					local Hd = G.pos(u) + UP * (3.6 + 0.3 * math.sin(a * 12))
					for i = 1, 6 do
						local ang = i / 6 * math.pi * 2 + a * 6
						local p = Hd + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.1
						if leaves[i].Parent then
							leaves[i].CFrame = S.face(p, Vector3.new(-math.sin(ang), 0, math.cos(ang)))
						end
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				grade(ps, item)
			end, "dieci_e_lode")
		end,
	}
end
