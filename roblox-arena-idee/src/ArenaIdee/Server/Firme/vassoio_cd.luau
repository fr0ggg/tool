-- LETTORE CD (stella O, melee): il cassetto che schizza fuori come un pugno resta. Al primo colpo e poi ogni
-- tre, tra te e il nemico sale da terra un LETTORE CD gigante con la lucina verde. Il cassetto esce piano
-- piano e si infila sotto i piedi del nemico, "BZZZ... APERTO" (il cerchio avvisa). "CHIUDI!": rientra di
-- scatto e se lo tira dietro. Poi il lettore ci ripensa: "ESPELLI!", il cassetto spara fuori come una
-- catapulta e lancia via il nemico insieme a un disco che vola via girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LED = Color3.fromRGB(60, 255, 110)
	local DISC = Color3.fromRGB(220, 225, 235)

	local function lettore(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.trayT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(60, 60, 65)
		local cS = item.colors[2] or Color3.fromRGB(190, 195, 205)
		local c = G.fxColor(item.fx, LED)
		local P = S.ground(G.pos(e))
		local f = G.flatDir(G.pos(u), P)
		if f.Magnitude < 0.1 then
			f = S.dir(u, ps.aim)
		end
		local D = P - f * 6.5
		local L = 3
		local body = S.part({ size = Vector3.new(6, 2.4, 5), color = cB, life = L })
		local panel = S.part({ size = Vector3.new(6.1, 2.5, 0.2), color = cS, life = L })
		local led = S.part({ size = Vector3.new(0.4, 0.3, 0.1), color = LED, neon = true, life = L })
		local tray = S.part({ size = Vector3.new(4.6, 0.4, 5), color = cS, life = L })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.8, 3.8), color = DISC, mat = "Metal", life = L })
		-- rise = uscita da terra, out = quanto e' fuori il cassetto (studs), blink = lucina
		local st = { rise = 0, out = 0, blink = false, discOn = true }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local base = CFrame.lookAt(D, D + f) * CFrame.new(0, -2.6 + 2.6 * st.rise, 0)
			body.CFrame = base * CFrame.new(0, 1.2, 0)
			panel.CFrame = base * CFrame.new(0, 1.2, -2.55)
			led.CFrame = base * CFrame.new(2.2, 0.6, -2.7)
			led.Transparency = (st.blink and math.floor(t * 8) % 2 == 0) and 0.8 or 0
			local tc = base * CFrame.new(0, 1.3, -st.out)
			tray.CFrame = tc
			if st.discOn then
				disc.CFrame = tc * CFrame.new(0, 0.28, 0) * CFrame.Angles(0, t * 4, math.pi / 2)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(D + UP * 4, "BZZZ...", LED, 0.7)
		S.warn(P, 3, 1.15, c)
		S.seq({
			{ 0.35, function()
				st.blink = true
				S.anim(0.6, function(a)
					st.out = 6.5 * a
				end)
			end },
			{ 1.0, function()
				S.show("label", P + UP * 4, { tx = "APERTO", c = LED, size = 0.7 })
			end },
			{ 1.3, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.anim(0.15, function(a)
					st.out = 6.5 * (1 - a)
				end)
				S.show("label", P + UP * 6, { tx = "CHIUDI!", c = cS, size = 1 })
				S.hit(u, P + f * 2.5, 4.5, 4 * k, { knock = 12, stun = 0.3, fx = item.fx, bag = bag })
				S.warn(D + f * 5.5, 4, 0.7, c)
			end },
			{ 2.0, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.anim(0.1, function(a)
					st.out = 8 * a
				end)
				st.discOn = false
				local from = disc.Position
				S.fly(disc, from, from + f * 14 + UP * 2, 0.6, 5, nil, 2)
				S.fade(disc, 0.7)
				S.show("label", D + f * 6 + UP * 6, { tx = "ESPELLI!", c = LED, size = 1.4 })
				S.show("ring", D + f * 5, { c = c, r = 4 })
				S.hit(u, D + f * 2, 6.5, 8 * k, { knock = 26, up = 14, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				st.blink = false
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
				for _, p in ipairs({ body, panel, led, tray }) do
					if p.Parent then
						S.fade(p, 0.45)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.trayT or 0) then
				return
			end
			lettore(ps, item, w)
		end,
	}
end
