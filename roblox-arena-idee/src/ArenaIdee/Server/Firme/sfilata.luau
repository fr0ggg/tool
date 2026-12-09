-- SFILATA (stella L, move): sfili a passo di modella come sempre. In fondo alla passerella ti fermi in
-- posa sotto il riflettore e dietro di te si srotola uno STRASCICO lunghissimo: "CHE STRASCICO!".
-- L'anello a terra avvisa fin dove arriva, poi "PIROETTA!": giri su te stesso e lo strascico spazza
-- tutto il cerchio. Applausi e flash... e "BIS!": un'altra piroetta al contrario, che fa volare via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 248, 245)
	local FUCHSIA = Color3.fromRGB(230, 50, 150)
	local GOLD = Color3.fromRGB(250, 210, 80)
	local LEN = 15

	local function train(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cF = item.colors[2] or FUCHSIA
		local c = G.fxColor(item.fx, cF)
		local L = 3.4
		local cloth = S.part({ size = Vector3.new(3, 0.15, 0.2), color = cW, mat = "Fabric", transp = 1, life = L })
		local hem = S.part({ size = Vector3.new(0.4, 0.2, 0.2), color = cF, neon = true, transp = 1, life = L })
		local bow = S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1), color = cF, mat = "Fabric", transp = 1, life = L })
		local st = { C = nil, ang = 0, len = 0 }
		local function tip()
			return st.C + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.len
		end
		S.loop(function(dt, t)
			if not cloth.Parent or not st.C then
				return cloth.Parent ~= nil
			end
			local a = st.C + UP * 0.3
			local b = tip() + UP * (0.3 + math.sin(t * 9) * 0.25)
			local mid = (a + b) / 2
			local l = math.max(0.2, (b - a).Magnitude)
			local cf = CFrame.lookAt(mid, b + UP * 0.001)
			cloth.Size = Vector3.new(3, 0.15, l)
			cloth.CFrame = cf
			hem.Size = Vector3.new(0.4, 0.2, l)
			hem.CFrame = cf * CFrame.new(1.5, 0.05, 0)
			bow.CFrame = CFrame.new(a + UP * 2.2) * CFrame.Angles(0, st.ang, 0)
			return true
		end, L)
		local function twirl(t0, sign, dmg, last)
			G.after(t0, function()
				if not (u.alive and st.C) then
					return
				end
				S.warn(st.C, LEN + 1, 0.6, c)
				S.say(u.model, last and "BIS!" or "PIROETTA!", cF, 0.6)
			end, "sfilata avviso")
			G.after(t0 + 0.6, function()
				if not (u.alive and st.C) then
					return
				end
				local seen = {}
				local a0 = st.ang
				local prev = a0
				S.anim(0.5, function(a)
					if not u.alive then
						return
					end
					st.ang = a0 + sign * a * math.pi * 2
					for j = 0, 2 do
						local an = prev + (st.ang - prev) * j / 2
						local tp = st.C + Vector3.new(math.cos(an), 0, math.sin(an)) * st.len
						S.sweep(u, st.C, tp, 1.8, dmg, { knock = last and 20 or 10, up = last and 16 or nil, fx = item.fx, bag = bag }, seen)
					end
					prev = st.ang
				end, function()
					for t, _ in pairs(seen) do
						S.status(t, "charm", 1.2, 1, u)
					end
					S.show("sparkle", st.C + UP * 2, { c = GOLD, n = 10 })
					S.show("label", st.C + UP * 7, { tx = last and "CHE CLASSE!" or "APPLAUSI!", c = cF, size = 1.1 })
					if last then
						S.show("confetti", st.C + UP * 4, { c = cW, c2 = cF, n = 14 })
					end
				end)
			end, "sfilata giro")
		end
		G.after(0.35, function()
			if not (u.alive and u.root) then
				return
			end
			st.C = S.ground(G.pos(u))
			local look = u.root.CFrame.LookVector
			st.ang = math.atan2(-look.Z, -look.X)
			cloth.Transparency = 0
			hem.Transparency = 0
			bow.Transparency = 0
			S.show("spot", st.C, { c = GOLD, r = 4, dur = 2.8 })
			S.say(u.model, "CHE STRASCICO!", cF, 0.8)
			S.anim(0.35, function(a)
				st.len = LEN * S.ease.out(a)
			end)
		end, "sfilata strascico")
		twirl(0.45, 1, 4 * k, false)
		G.after(1.65, function()
			if st.C then
				S.show("flash", st.C + UP * 3, { c = WHITE })
			end
		end, "sfilata flash")
		twirl(1.75, -1, 6 * k, true)
		G.after(3.0, function()
			S.anim(0.3, function(a)
				st.len = LEN * (1 - a)
			end, function()
				S.fade(cloth, 0.1)
				S.fade(hem, 0.1)
				S.fade(bow, 0.2)
			end)
		end, "sfilata fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			train(ps, item)
		end,
	}
end
