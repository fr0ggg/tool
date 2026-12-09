-- SOLSTIZIO D'INVERNO (stella P, aura): la notte piu' lunga dell'anno porta buio e gelo sui nemici, come
-- sempre. In piu' sopra il nemico arriva la luna in berretto da notte con una grande TRAPUNTA blu piena di
-- stelline: "LA NOTTE PIU' LUNGA... TUTTI A NANNA!". La trapunta scende ondeggiando (il cerchio e'
-- l'avviso) e gli rimbocca le coperte fino ai piedi: "RIMBOCCATO!", e lui resta impacchettato. Ma la notte
-- e' cosi' lunga e fredda che la trapunta ghiaccia tutta, "BRRR...", e "CRACK!" si spacca in schegge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(35, 50, 120)
	local ICE = Color3.fromRGB(200, 235, 255)
	local MOON = Color3.fromRGB(225, 230, 245)
	local STAR = Color3.fromRGB(255, 235, 140)

	local function tuckIn(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cN = item.colors[1] or NIGHT
		local c = G.fxColor(item.fx, ICE)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local W = 6
		local top = S.part({ size = Vector3.new(W, 0.4, W), color = cN, mat = "Fabric", life = L })
		local flaps = {}
		for i = 1, 4 do
			flaps[i] = S.part({ size = Vector3.new(W, 0.3, 3.4), color = cN, mat = "Fabric", life = L })
		end
		local stars = {}
		for i = 1, 4 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.3, 0.7), color = STAR, neon = true, life = L })
		end
		local moon = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = MOON, mat = "Slate", life = L })
		local cap = S.part({ shape = "Wedge", size = Vector3.new(1.4, 2, 2), color = item.colors[2] or ICE, life = L })
		local all = { top, moon, cap }
		for i = 1, 4 do
			all[#all + 1] = flaps[i]
			all[#all + 1] = stars[i]
		end
		-- y = altezza della trapunta, drape = lembi che scendono (0..1), frost = ghiaccio (0..1)
		local st = { y = 14, drape = 0, frost = 0 }
		local MP = P + side * 5 + UP * 13
		local DIRS = { d, -d, side, -side }
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local wob = (1 - st.drape) * math.sin(t * 5) * 0.15
			local tc = CFrame.lookAt(P + UP * st.y, P + UP * st.y + d) * CFrame.Angles(wob, 0, wob * 0.7)
			top.CFrame = tc
			local col = cN:Lerp(ICE, st.frost)
			top.Color = col
			for i = 1, 4 do
				local dv = DIRS[i]
				local edge = P + UP * st.y + dv * (W / 2)
				local ang = (0.15 + 0.8 * st.drape) * math.pi / 2
				local out = dv * math.cos(ang) - UP * math.sin(ang)
				local mid = edge + out * 1.7
				local tan = Vector3.new(-dv.Z, 0, dv.X)
				flaps[i].CFrame = CFrame.lookAt(mid, mid + out, out:Cross(tan))
				flaps[i].Color = col
				stars[i].CFrame = tc * CFrame.new(((i % 2) * 2 - 1) * 1.5, 0.25, (i <= 2) and -1.5 or 1.5)
			end
			moon.CFrame = CFrame.new(MP + UP * math.sin(t * 2) * 0.3)
			cap.CFrame = CFrame.lookAt(MP + UP * 1.6, MP + UP * 1.6 + side) * CFrame.Angles(0, 0, 0.3)
			return u.alive
		end, L)
		S.say(MP + UP * 3, "LA NOTTE PIU' LUNGA... TUTTI A NANNA!", MOON, 1)
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.2, 1.0, c)
				S.anim(1.0, function(a)
					st.y = 14 - (14 - 5.6) * S.ease.inOut(a)
				end)
			end },
			{ 1.4, function()
				S.anim(0.2, function(a)
					st.drape = a
				end, function()
					if not u.alive then
						return
					end
					print('DBG inv0', e and (G.pos(e) - P).Magnitude)
					S.show("label", P + UP * 9, { tx = "RIMBOCCATO!", c = MOON, size = 1.2 })
					local _, list = S.hit(u, P, 4.2, 6 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.2, 1, u)
					end
					S.show("glyphs", P + UP * 7, { tx = "ZZZ", c = MOON, n = 4 })
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 9, "BRRR...", ICE, 0.6)
				S.warn(P, 4.6, 0.75, c)
				S.anim(0.7, function(a)
					st.frost = a
				end)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				print('DBG inv', e and (G.pos(e) - P).Magnitude, e and e.alive, bag.sceneDmg)
				S.show("label", P + UP * 8, { tx = "CRACK!", c = ICE, size = 1.5 })
				S.show("props", P + UP * 3, { c = ICE, n = 12, mode = "wedge" })
				S.shake(P, 0.5)
				S.hit(u, P, 4.6, 8 * k, { knock = 12, up = 6, freeze = 0.8, fx = item.fx, bag = bag })
				top.Transparency = 1
				for i = 1, 4 do
					flaps[i].Transparency = 1
					stars[i].Transparency = 1
				end
				S.say(moon, "ANCORA QUATTORDICI ORE DI BUIO...", MOON, 0.8)
			end },
			{ 3.2, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
					end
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
			G.after(0.15, function()
				tuckIn(ps, item)
			end, "solstizio_d_inverno")
		end,
	}
end
