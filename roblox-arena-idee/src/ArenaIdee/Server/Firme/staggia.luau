-- STAGGIA (stella Q, melee): le passate di staggia che livellano tutto restano. Al primo colpo e poi ogni
-- quarto accanto al nemico arriva un muratore invisibile (si vede solo il caschetto giallo) con una staggia
-- lunghissima in spalla: "PERMESSO!". Si gira per guardarsi intorno e la staggia spazza il nemico (il
-- cerchio e' l'avviso): "OPS, SCUSI!". Si rigira: "SCUSI SCUSI!". Poi, tutto confuso, gira su se stesso
-- due volte, "DOV'E' L'USCITA?", e la staggia fa il giro completo e lo spedisce lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ALU = Color3.fromRGB(200, 205, 210)
	local HAT = Color3.fromRGB(255, 205, 40)

	local function oops(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not e then
			return
		end
		w.stagT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or ALU
		local c = G.fxColor(item.fx, HAT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 4
		local L = 3.4
		local bar = S.part({ size = Vector3.new(12, 0.35, 0.8), color = cA, mat = "Metal", life = L })
		local hat = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1.8), color = HAT, life = L })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), color = HAT, life = L })
		-- all'inizio la staggia e' parallela alla direzione del nemico, quindi non lo tocca
		local yaw0 = math.atan2(-side.X, -side.Z)
		local st = { a = 0, y = 9 }
		S.loop(function()
			if not bar.Parent then
				return false
			end
			local cf = CFrame.new(Q + UP * st.y) * CFrame.Angles(0, yaw0 + st.a, 0)
			bar.CFrame = cf
			hat.CFrame = cf * CFrame.new(0, 2.2, 0)
			brim.CFrame = cf * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.anim(0.4, function(a)
			st.y = 9 - 6 * S.ease.out(a)
		end)
		S.say(hat, "PERMESSO!", c, 0.6)
		S.warn(Q, 6.3, 0.85, c)
		local function sweep(dmg, kn, up)
			if not u.alive then
				return
			end
			S.hit(u, Q, 6.3, dmg * k, { knock = kn, up = up, fx = item.fx, bag = bag })
		end
		S.seq({
			{ 0.7, function()
				S.anim(0.3, function(a)
					st.a = math.pi * S.ease.inOut(a)
				end)
			end },
			{ 0.85, function()
				S.say(hat, "OPS, SCUSI!", c, 0.6)
				sweep(4, 14, 0)
				S.warn(Q, 6.3, 0.7, c)
			end },
			{ 1.4, function()
				S.anim(0.3, function(a)
					st.a = math.pi * (1 - S.ease.inOut(a))
				end)
			end },
			{ 1.55, function()
				S.say(hat, "SCUSI SCUSI!", c, 0.6)
				sweep(4, 14, 0)
				S.warn(Q, 6.5, 0.8, c)
			end },
			{ 1.9, function()
				S.say(hat, "DOV'E' L'USCITA?", c, 0.8)
				S.anim(0.7, function(a)
					st.a = math.pi * 4 * S.ease.inOut(a)
				end)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SWOOSH!", c = cA, size = 1.1 })
				S.show("ring", Q + UP * 3, { c = c, n = 2, r = 6 })
				sweep(8, 32, 9)
			end },
			{ 2.75, function()
				S.anim(0.4, function(a)
					st.y = 3 + 8 * a
				end)
				S.fade(bar, 0.4)
				S.fade(hat, 0.4)
				S.fade(brim, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.stagT or 0) then
				return
			end
			oops(ps, item, w)
		end,
	}
end
