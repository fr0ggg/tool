-- CANOVACCIO (stella N, melee): le schioccate col canovaccio arrotolato restano. Al primo colpo e poi ogni
-- quarto accanto al nemico compare una padella che FUMA ("BRUCIA!") e sopra di lui scende il rilevatore di
-- fumo che strilla "BIIP! BIIP!". Il canovaccio a quadretti gigante sventola come un matto, "SVENTOLA!",
-- e le folate di fumo spingono il nemico (i cerchi avvisano). Poi si arrotola e "CIAC!": colpisce il
-- rilevatore, che fa "...bip." e gli cade in testa: "TOC!", stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(110, 110, 115)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local LED = Color3.fromRGB(255, 40, 40)

	local function alarm(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.fumoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cR = item.colors[2] or Color3.fromRGB(220, 40, 40)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local panPos = S.ground(P + side * 3.5 + d * 1.5)
		local okP, pan = pcall(S.prop, "pan", "pan", { Color3.fromRGB(50, 50, 55), Color3.fromRGB(120, 80, 50) }, 1.4)
		if okP and pan then
			S.place(pan, CFrame.new(panPos + UP * 0.4))
			S.remove(pan, L)
		end
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.4, 2.4), color = WHITE, life = L })
		local led = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = LED, neon = true, life = L })
		local cloth = S.part({ size = Vector3.new(4, 5, 0.2), color = cW, mat = "Fabric", life = L })
		local band = S.part({ size = Vector3.new(4.05, 1, 0.22), color = cR, mat = "Fabric", life = L })
		local band2 = S.part({ size = Vector3.new(1, 5.05, 0.22), color = cR, mat = "Fabric", life = L })
		-- y = quota del rilevatore; wave = sventolata; roll = 0 telo aperto, 1 arrotolato a frusta
		local st = { y = 16, wave = 0, roll = 0, fall = false, ang = 0 }
		local T = S.ground(P - d * 3.5 - side * 2.5) + UP * 4
		S.loop(function(dt, t)
			if st.done or not disc.Parent then
				return false
			end
			local ap = P + UP * st.y
			disc.CFrame = CFrame.new(ap) * CFrame.Angles(0, 0, math.pi / 2)
			led.CFrame = CFrame.new(ap - UP * 0.35)
			led.Transparency = (st.y < 12 and math.floor(t * 6) % 2 == 0) and 0 or 0.8
			if cloth.Parent then
				st.ang = math.sin(t * 16) * 0.9 * st.wave
				local base = CFrame.lookAt(T, T + d) * CFrame.Angles(0, 0, st.ang)
				local wid = 4 - 3.4 * st.roll
				cloth.Size = Vector3.new(wid, 5 + 3 * st.roll, 0.2)
				band.Size = Vector3.new(wid + 0.05, 1, 0.22)
				band2.Size = Vector3.new(math.min(1, wid), 5.05 + 3 * st.roll, 0.22)
				local lean = base * CFrame.Angles(-st.roll * 1.2, 0, 0) * CFrame.new(0, 2.5 + 1.5 * st.roll, 0)
				cloth.CFrame = lean
				band.CFrame = lean * CFrame.new(0, 1, 0)
				band2.CFrame = lean
			end
			return true
		end, L)
		S.show("smoke", panPos + UP, { c = SMOKE, n = 8, dur = 1.5 })
		S.say(panPos + UP * 3, "BRUCIA!", Color3.fromRGB(255, 140, 40), 0.6)
		S.anim(0.4, function(a)
			st.y = 16 - 7 * S.ease.out(a)
		end, function()
			S.say(disc, "BIIP! BIIP!", LED, 0.9)
		end)
		S.warn(P, 4.5, 0.6, c)
		-- due folate di fumo: tempo, testo
		local gusts = { { 0.65, "SVENTOLA!" }, { 1.25, "SVENTOLA!!" } }
		for i = 1, 2 do
			local g = gusts[i]
			S.seq({ { g[1] - 0.05, function()
				st.wave = 1
			end }, { g[1], function()
				if not (u.alive and disc.Parent) then
					return
				end
				S.show("label", P + UP * 5, { tx = g[2], c = cR, size = 0.8 + 0.2 * i })
				S.show("smoke", P + UP * 2, { c = SMOKE, n = 6 })
				S.fx("cone", { c = SMOKE, dir = d, from = T, range = 9 })
				S.hit(u, P, 4.5, 3 * k, { knock = 10, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.6, c)
			end } })
		end
		S.seq({
			{ 1.55, function()
				st.wave = 0
				S.anim(0.3, function(a)
					st.roll = a
				end)
			end },
			{ 1.85, function()
				if not (u.alive and disc.Parent) then
					return
				end
				S.show("label", P + UP * 9, { tx = "CIAC!", c = cW, size = 1.1 })
				S.fx("line", { c = cR, from = T + UP * 6, to = P + UP * st.y, w = 0.3 })
				S.say(disc, "...bip.", LED, 0.5)
				S.warn(P, 3.5, 0.55, c)
				local y0 = st.y
				S.anim(0.5, function(a)
					st.y = y0 - (y0 - 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TOC!", c = cR, size = 1.3 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 3.5, 7 * k, { knock = 6, stun = 1, fx = item.fx, bag = bag })
					st.done = true
					S.fly(disc, disc.Position, S.ground(P + side * 3) + UP * 0.3, 0.4, 3)
					S.fade(disc, 0.5)
					S.fade(led, 0.2)
					S.fade(cloth, 0.4)
					S.fade(band, 0.4)
					S.fade(band2, 0.4)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.fumoT or 0) then
				return
			end
			alarm(ps, item, w)
		end,
	}
end
