-- ASCIUGAMANO (stella J, melee): le frustate con l'asciugamano bagnato restano. Al primo colpo e poi ogni
-- quarto lanci l'asciugamano in alto: si apre come un lenzuolo e plana piano sul nemico (cerchio d'avviso),
-- lo avvolge fino ai piedi come un fagotto: "MMMF!". Poi lo tiri via di scatto per un capo, "ZIIIP!":
-- lui gira come una trottola spruzzando gocce dappertutto e resta tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local AZURE = Color3.fromRGB(110, 190, 240)
	local DROP = Color3.fromRGB(150, 210, 255)

	local function wrap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or WHITE
		local cB = item.colors[2] or AZURE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 2.6
		local towel = S.part({ size = Vector3.new(5, 0.15, 5), color = cA, mat = "Fabric", life = L })
		local s1 = S.part({ size = Vector3.new(5.05, 0.17, 0.6), color = cB, mat = "Fabric", life = L })
		local s2 = S.part({ size = Vector3.new(5.05, 0.17, 0.6), color = cB, mat = "Fabric", life = L })
		local st = { cf = S.face(u.root.Position + UP * 2, d), wrapped = false }
		S.loop(function(dt, t)
			if not towel.Parent then
				return false
			end
			if not st.wrapped then
				towel.CFrame = st.cf
				s1.CFrame = st.cf * CFrame.new(0, 0, -1.6)
				s2.CFrame = st.cf * CFrame.new(0, 0, 1.6)
			end
			return true
		end, L)
		S.say(u.model, "OPLA'!", cB, 0.6)
		S.warn(P, 3.2, 0.9, c)
		-- vola in alto aperto, poi plana dondolando sul nemico
		local from = u.root.Position + UP * 2
		S.anim(0.9, function(a)
			local p = from:Lerp(P + UP * 5.5, a) + UP * (7 * a * (1 - a))
			local roll = math.sin(a * 12) * 0.25 * (1 - a)
			st.cf = S.face(p, d) * CFrame.Angles(roll, 0, roll * 0.6)
		end, function()
			if not u.alive then
				return
			end
			-- il fagotto: l'asciugamano diventa un rotolo verticale attorno a lui
			st.wrapped = true
			towel.Shape = Enum.PartType.Cylinder
			towel.Size = Vector3.new(4.6, 3.4, 3.4)
			towel.CFrame = CFrame.new(P + UP * 2.4) * CFrame.Angles(0, 0, math.pi / 2)
			s1.CFrame = CFrame.new(P + UP * 3.9) * CFrame.Angles(0, 0, math.pi / 2)
			s1.Shape = Enum.PartType.Cylinder
			s1.Size = Vector3.new(0.5, 3.5, 3.5)
			s2.CFrame = CFrame.new(P + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2)
			s2.Shape = Enum.PartType.Cylinder
			s2.Size = Vector3.new(0.5, 3.5, 3.5)
			S.show("label", P + UP * 6.5, { tx = "MMMF!", c = cA, size = 1.1 })
			S.hit(u, P, 3.2, 3 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = w })
			S.warn(P, 3.2, 0.6, cB)
		end)
		S.seq({
			{ 1.2, function()
				if towel.Parent then
					S.say(u.model, "PRONTO...?", cB, 0.5)
				end
			end },
			{ 1.55, function()
				if not (u.alive and towel.Parent and st.wrapped) then
					return
				end
				S.show("label", P + UP * 7, { tx = "ZIIIP!", c = c, size = 1.4 })
				S.fx("vortex", { c = DROP, pos = P, r = 3, time = 0.8 })
				S.show("glyphs", P + UP * 3, { tx = "@", c = DROP, n = 6 })
				local _, list = S.hit(u, P, 3.2, 8 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.8)
				end
				-- il rotolo si srotola e torna da te come una frusta
				local back = u.root and (u.root.Position + UP * 2) or P
				local p0 = towel.Position
				S.anim(0.35, function(a)
					if towel.Parent then
						towel.CFrame = CFrame.new(p0:Lerp(back, a)) * CFrame.Angles(0, a * 12, math.pi / 2)
					end
				end, function()
					S.fade(towel, 0.2)
				end)
				S.fade(s1, 0.25)
				S.fade(s2, 0.25)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.fagottoBusy or 0) then
				return
			end
			w.fagottoBusy = G.now() + 2.4
			wrap(ps, item, w)
		end,
	}
end
