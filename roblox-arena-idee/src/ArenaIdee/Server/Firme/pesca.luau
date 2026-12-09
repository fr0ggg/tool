-- PESCA (stella J, buff): la cura un po' alla volta resta. In piu' la pesca ti salta davanti e si divide in
-- due META' col nocciolo in mezzo ("CLAC!"). Le due meta' volano dal nemico girando come piattini e gli
-- ronzano attorno gocciolando sciroppo appiccicoso, mentre a terra si accende il cerchio. Poi si richiudono
-- di colpo su di lui come un panino: "CIAC!", resta appiccicato e la pesca intera ti torna in mano ("GNAM!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PEACH = Color3.fromRGB(255, 180, 120)
	local BLUSH = Color3.fromRGB(240, 110, 110)
	local PIT = Color3.fromRGB(130, 70, 40)
	local SYRUP = Color3.fromRGB(255, 200, 70)

	local function halves(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PEACH
		local cB = item.colors[2] or BLUSH
		local c = G.fxColor(item.fx, SYRUP)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local H0 = G.pos(u) + d * 2.5 + UP * 2.5
		local peach = S.prop("food_round", "peach", { cP, cB }, 1.8)
		S.place(peach, CFrame.new(H0))
		S.remove(peach, 0.45)
		S.say(peach, "MEZZA E MEZZA!", cP, 0.6)
		local half = {}
		local pit
		local e
		local P
		local st = { mode = "open", spin = 0 }
		S.seq({
			{ 0.4, function()
				-- si apre in due con il nocciolo in mezzo
				for i = 1, 2 do
					half[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 1.1), color = i == 1 and cP or cB, mat = "Sand", life = 2.4, cf = CFrame.new(H0) })
				end
				pit = S.part({ shape = "Ball", size = Vector3.new(0.8, 1, 0.8), color = PIT, mat = "Slate", life = 2.4, cf = CFrame.new(H0) })
				S.show("label", H0 + UP * 2, { tx = "CLAC!", c = cB, size = 0.8 })
				S.anim(0.2, function(a)
					for i = 1, 2 do
						if half[i].Parent then
							half[i].CFrame = CFrame.lookAt(H0 + side * (i == 1 and 1 or -1) * 1.2 * a, H0 + side * 5)
						end
					end
				end)
			end },
			{ 0.6, function()
				e = S.enemy(u, 40)
				if not (e and u.alive) then
					S.fade(half[1], 0.3)
					S.fade(half[2], 0.3)
					S.fade(pit, 0.3)
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 3.2, 1.05, c)
				S.remove(pit, 0.1)
				-- i piattini volano e girano attorno al nemico gocciolando sciroppo
				for i = 1, 2 do
					local to = P + side * (i == 1 and 3.2 or -3.2) + UP * 3
					S.fly(half[i], half[i].Position, to, 0.4, 4, nil, 2)
				end
				G.after(0.4, function()
					st.mode = "orbit"
				end, "pesca orbita")
			end },
		})
		local tDrip = 0
		S.loop(function(dt, t)
			if not (half[1] and half[1].Parent) then
				return t < 1
			end
			if st.mode == "orbit" and P then
				st.spin = st.spin + dt * 7
				for i = 1, 2 do
					local ang = st.spin + (i == 1 and 0 or math.pi)
					local p = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.2 + UP * 3
					half[i].CFrame = CFrame.lookAt(p, P + UP * 3) * CFrame.Angles(0, 0, st.spin * 2)
				end
				tDrip = tDrip + dt
				if tDrip > 0.15 then
					tDrip = 0
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.6, 0.4), color = SYRUP, transp = 0.2, life = 0.5, cf = half[1].CFrame })
					S.fly(drop, drop.Position, S.ground(drop.Position) + UP * 0.2, 0.3, 0)
				end
			elseif st.mode == "clap" and P then
				return false
			end
			return true
		end, 2.4)
		-- si richiudono come un panino
		S.seq({
			{ 1.65, function()
				if not (P and e and u.alive and half[1].Parent) then
					return
				end
				st.mode = "clap"
				local from1, from2 = half[1].Position, half[2].Position
				local mid = P + UP * 3
				S.anim(0.12, function(a)
					if half[1].Parent then
						half[1].CFrame = CFrame.lookAt(from1:Lerp(mid + (from1 - mid).Unit * 0.5, a), mid)
						half[2].CFrame = CFrame.lookAt(from2:Lerp(mid + (from2 - mid).Unit * 0.5, a), mid)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6.5, { tx = "CIAC!", c = cP, size = 1.3 })
					S.fx("pop", { pos = mid, r = 3, c = SYRUP })
					S.show("props", mid, { c = SYRUP, n = 6, mode = "ball" })
					local n, list = S.hit(u, P, 3.2, 8 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.8, 1, u)
					end
					S.remove(half[1])
					S.remove(half[2])
					-- la pesca intera torna da te
					local back = S.prop("food_round", "peach", { cP, cB }, 1.6)
					S.remove(back, 1.2)
					S.fly(back, mid, G.pos(u) + UP * 2.5, 0.5, 5, function()
						if u.alive then
							S.say(u.model, "GNAM!", cP, 0.6)
							G.heal(u, 6 * math.min(k, 1.5), u)
							S.fx("heal", { amt = 6, pos = G.pos(u) + UP * 2 })
						end
						S.remove(back)
					end, 1)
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
			halves(ps, item)
		end,
	}
end
