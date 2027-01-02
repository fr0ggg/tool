-- BATISCAFO (stella J, shield): la bolla d'acciaio che ti protegge resta. In piu' accanto a te galleggia
-- un batiscafo in miniatura che "scende negli abissi": il profondimetro conta "-100 m... -1000 m...
-- -4000 m!" e attorno al nemico si fa buio come in fondo al mare. Il faro si accende e lo inquadra
-- (cerchio azzurro), poi "PRESSIONE!": una bolla d'acqua profonda gli si chiude addosso e lo schiaccia
-- piccolo piccolo per un po'. Alla fine la bolla scoppia in mille bollicine: "BLOB!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local DEEP = Color3.fromRGB(10, 40, 90)
	local BEAM = Color3.fromRGB(200, 240, 255)

	local function dive(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cHull = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, BEAM)
		local ok, sub = pcall(S.model, item, { height = 2.5 })
		if not (ok and sub) then
			return
		end
		S.remove(sub, 3.6)
		local st = { t = 0 }
		local function subPos()
			local d = S.dir(u, ps.aim)
			local side = Vector3.new(-d.Z, 0, d.X)
			return G.pos(u) + side * 4 + UP * (3 + math.sin(st.t * 3) * 0.4), d
		end
		S.loop(function(dt)
			if not (u.alive and sub.Parent) then
				return false
			end
			st.t = st.t + dt
			local p, d = subPos()
			local look = st.T and G.flatDir(p, st.T) or d
			if look.Magnitude < 0.1 then
				look = d
			end
			S.place(sub, S.face(p, look) * CFrame.Angles(0, 0, math.sin(st.t * 2) * 0.08))
			if st.beam and st.beam.Parent and st.T then
				local a = sub.PrimaryPart and sub.PrimaryPart.Position or p
				local b = st.T + UP * 0.3
				st.beam.Size = Vector3.new(0.9, 0.9, math.max(0.2, (b - a).Magnitude))
				st.beam.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			return true
		end, 3.6)
		-- il profondimetro
		local depths = { "-100 m", "-1000 m", "-4000 m!" }
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.25, function()
				if sub.Parent then
					S.show("label", sub, { tx = depths[i], c = (i == 3) and cHull or BEAM, size = 0.6 + i * 0.15 })
					S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BEAM, transp = 0.4, life = 0.6, cf = CFrame.new(subPos() + UP * 1.5) })
				end
			end } })
		end
		S.seq({
			{ 0.7, function()
				if not (u.alive and sub.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					return
				end
				st.T = S.ground(G.pos(e))
				S.show("tint", st.T + UP * 2, { c = DEEP, r = 9, dur = 1.6 })
				st.beam = S.part({ size = Vector3.new(0.9, 0.9, 1), color = c, neon = true, transp = 0.55, life = 1.6, shadow = false })
				S.say(sub, "TROVATO!", cHull, 0.8)
				S.warn(st.T, 4.5, 0.8, c)
				S.show("spot", st.T, { c = c, r = 4.5, dur = 0.8 })
			end },
			{ 1.5, function()
				if not (u.alive and st.T) then
					return
				end
				local T = st.T
				S.say(T + UP * 7, "PRESSIONE!", BEAM, 0.8)
				local ball = S.part({ shape = "Ball", size = Vector3.new(11, 11, 11), color = DEEP, mat = "Glass", transp = 0.45, life = 1.5, cf = CFrame.new(T + UP * 2) })
				S.anim(0.35, function(a)
					if ball.Parent then
						local s = 11 - 6 * S.ease.inOut(a)
						ball.Size = Vector3.new(s, s, s)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", T + UP * 5, { tx = "SCHIACCIATO!", c = cHull, size = 1 })
					local _, list = S.hit(u, T, 4.5, 9 * k, { knock = 4, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "shrink", 2.2)
					end
					G.after(0.8, function()
						if ball.Parent then
							S.remove(ball)
						end
						if not u.alive then
							return
						end
						S.show("label", T + UP * 6, { tx = "BLOB!", c = BEAM, size = 1.2 })
						S.fx("pop", { c = BEAM, pos = T + UP * 2, r = 4 })
						S.show("sparkle", T + UP * 2, { c = BEAM, n = 12, r = 3 })
						S.hit(u, T, 4, 3 * k, { knock = 16, up = 12, fx = item.fx, bag = bag })
					end, "batiscafo blob")
				end)
			end },
			{ 3.2, function()
				if sub.Parent then
					S.fade(sub, 0.4)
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
			dive(ps, item)
		end,
	}
end
