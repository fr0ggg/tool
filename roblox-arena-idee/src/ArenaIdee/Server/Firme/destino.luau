-- DESTINO (stella T, buff): il destino e' dalla tua e meta' dei colpi tornano a chi li tira, come sempre. In
-- piu' attorno al nemico compaiono tre sue COPIE trasparenti viola, i suoi FUTURI POSSIBILI: una scivola e
-- cade lunga ("FORSE COSI'?"), una gira come una trottola ("O COSI'?"), una vola in cielo ("O COSI'!").
-- Una stellina d'oro salta da una copia all'altra e si ferma sull'ultima: "SARA' QUESTO!". La copia scelta
-- si infila nel vero nemico (il cerchio e' l'avviso) e succede davvero: vola in alto, "ERA DESTINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(130, 60, 200)
	local GOLD = Color3.fromRGB(250, 200, 60)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local spots = { P - sd * 4.5, P + d * 4.5, P + sd * 4.5 }
		local copies = {}
		for i = 1, 3 do
			copies[i] = {
				base = S.ground(spots[i]),
				body = S.part({ size = Vector3.new(1.6, 2.6, 1), color = cV, transp = 0.45, neon = true, life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cV, transp = 0.45, neon = true, life = L }),
				tilt = 0,
				spin = 0,
				rise = -3,
			}
		end
		local star = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, neon = true, life = L, transp = 1 })
		local st = { star = P + UP * 10 }
		S.loop(function()
			if not star.Parent then
				return false
			end
			for i = 1, 3 do
				local cp = copies[i]
				if cp.body.Parent then
					local look = G.flatDir(cp.base, P)
					if look.Magnitude < 0.1 then
						look = d
					end
					local cf = S.face(cp.base + UP * cp.rise, look) * CFrame.Angles(0, cp.spin, 0) * CFrame.Angles(cp.tilt, 0, 0)
					cp.body.CFrame = cf * CFrame.new(0, 1.3, 0)
					cp.head.CFrame = cf * CFrame.new(0, 3.2, 0)
				end
			end
			star.CFrame = CFrame.new(st.star)
			return u.alive
		end, L)
		-- le copie spuntano da terra
		for i = 1, 3 do
			local cp = copies[i]
			S.anim(0.25, function(a)
				cp.rise = -3 * (1 - S.ease.out(a))
			end)
		end
		S.say(P + UP * 7, "I TUOI FUTURI...", cV, 0.6)
		S.seq({
			{ 0.35, function()
				S.say(copies[1].head, "FORSE COSI'?", cG, 0.5)
				S.anim(0.35, function(a)
					copies[1].tilt = 1.5 * a * a
				end)
			end },
			{ 0.75, function()
				S.say(copies[2].head, "O COSI'?", cG, 0.5)
				S.anim(0.4, function(a)
					copies[2].spin = a * math.pi * 4
				end)
			end },
			{ 1.15, function()
				S.say(copies[3].head, "O COSI'!", cG, 0.5)
				S.anim(0.35, function(a)
					copies[3].rise = 3.5 * math.sin(a * math.pi)
				end)
			end },
			-- la stellina sceglie
			{ 1.5, function()
				star.Transparency = 0
				for i = 1, 3 do
					G.after((i - 1) * 0.15, function()
						local from = st.star
						S.anim(0.13, function(a)
							st.star = from:Lerp(copies[i].base + UP * 5, a)
						end)
					end, "destino stella")
				end
				S.warn(P, 4, 1.05, c)
			end },
			{ 1.9, function()
				S.show("label", copies[3].base + UP * 7, { tx = "SARA' QUESTO!", c = cG, size = 1.1 })
				S.show("sparkle", copies[3].base + UP * 3, { c = cG, n = 6 })
				for i = 1, 2 do
					S.fade(copies[i].body, 0.25)
					S.fade(copies[i].head, 0.25)
				end
				local cp = copies[3]
				local b0 = cp.base
				local s0 = st.star
				S.anim(0.4, function(a)
					cp.base = b0:Lerp(P, a)
					st.star = s0:Lerp(P + UP * 5, a)
				end)
			end },
			{ 2.55, function()
				S.fade(copies[3].body, 0.15)
				S.fade(copies[3].head, 0.15)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "ERA DESTINO!", c = cV, size = 1.3 })
				S.show("ring", P + UP * 0.3, { c = cG, r = 4 })
				S.show("glyphs", P + UP * 2, { tx = "*", c = cG, n = 8, mode = "burst" })
				S.hit(u, P, 4, 9 * k, { knock = 6, up = 30, stun = 0.5, fx = item.fx, bag = bag })
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 4, 0.6, c)
			end },
			{ 3.15, function()
				S.fade(star, 0.3)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "...COME PREVISTO.", c = cG, size = 0.8 })
				S.hit(u, P, 4, 4 * k, { knock = 8, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "destino")
		end,
	}
end
