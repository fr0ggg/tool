-- CALENDULA (stella T, buff): il fiore arancione che cura le sbucciature resta. In piu' accanto al nemico
-- spunta una CALENDULA gigante col suo soletto personale che le gira attorno: il fiore lo segue con la faccia
-- come un girasole, "SOLE! SOLE!", e quando gli passa davanti gli manda addosso un riflesso dorato che lo
-- intontisce (il cerchio e' l'avviso). Poi il soletto va a dormire, la calendula chiude i petali e si fa
-- secca: "ORA... I SEMI!". Sputa i suoi semi ricurvi a mezzaluna che volano larghi come boomerang e tornano
-- tutti insieme sul nemico: "TIC TIC TIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 20)
	local YEL = Color3.fromRGB(255, 205, 40)
	local STEM = Color3.fromRGB(80, 150, 60)
	local DRY = Color3.fromRGB(140, 100, 50)
	local SUN = Color3.fromRGB(255, 230, 90)
	local NP = 10
	local NS = 5

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = S.ground(P + side * 5.5)
		local L = 3.2
		local stem = S.part({ size = Vector3.new(0.5, 1, 0.5), color = STEM, mat = "Grass", life = L })
		local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6), color = DRY, life = L })
		local pet = {}
		for i = 1, NP do
			pet[i] = S.part({ size = Vector3.new(0.6, 1.6, 0.15), color = cO, life = L })
		end
		local sun = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = SUN, neon = true, transp = 1, life = L })
		-- h = altezza del gambo, sa = angolo del sole (nil = niente sole), close = petali chiusi, dry = secchezza
		local st = { h = 0, sa = nil, sunY = 0, close = 0, dry = 0, faceTo = P }
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			local h = math.max(0.2, st.h)
			stem.Size = Vector3.new(0.5, h, 0.5)
			stem.CFrame = CFrame.new(F + UP * (h / 2))
			local Hd = F + UP * (h + 0.4)
			if st.sa then
				local sp = F + Vector3.new(math.cos(st.sa), 0, math.sin(st.sa)) * 6 + UP * (h + 3 + st.sunY)
				sun.Transparency = 0
				sun.CFrame = CFrame.new(sp)
				st.faceTo = sp
			end
			local cf = CFrame.lookAt(Hd, st.faceTo)
			disk.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			local col = cO:Lerp(DRY, st.dry)
			for i = 1, NP do
				local an = i * math.pi * 2 / NP + t * 0.3 * (1 - st.close)
				pet[i].Color = col
				-- ogni petalo e' incernierato al bordo del disco: chiudendosi si piega in avanti
				pet[i].CFrame = cf * CFrame.Angles(0, 0, an) * CFrame.new(0, 0.75, 0) * CFrame.Angles(-1.4 * st.close, 0, 0) * CFrame.new(0, 0.8, 0)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.h = 4.5 * S.ease.back(a)
		end)
		S.say(F + UP * 7, "SOLE! SOLE!", cY, 0.7)
		-- il soletto parte dalla parte opposta e gira fino a passare davanti al nemico
		local a0 = math.atan2(-side.Z, -side.X) + 1.6
		local a1 = math.atan2(-side.Z, -side.X)
		S.anim(1.0, function(a)
			st.sa = a0 + (a1 - a0) * S.ease.inOut(a)
		end)
		S.warn(P, 3.5, 0.95, c)
		local seeds = {}
		S.seq({
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("beamto", P + UP, { from = F + UP * 5, c = cY, size = 1 })
				S.show("label", P + UP * 6, { tx = "CHE RIFLESSO!", c = cY, size = 0.9 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 1.15, function()
				S.anim(0.3, function(a)
					st.sunY = -6 * a
					if sun.Parent then
						sun.Transparency = a
					end
				end)
				S.anim(0.35, function(a)
					st.close = a
					st.dry = a
				end)
				S.say(F + UP * 7, "ORA... I SEMI!", DRY, 0.6)
			end },
			{ 1.5, function()
				st.sa = nil
				st.faceTo = P + UP * 2
				S.warn(P, 4, 0.8, c)
				local Hd = F + UP * 4.9
				for i = 1, NS do
					local sd = S.part({ size = Vector3.new(0.3, 0.3, 1.1), color = DRY, mat = "Wood", life = 1.4, cf = CFrame.new(Hd) })
					seeds[i] = sd
					local wide = (i - (NS + 1) / 2) * 3.2
					local to = P + UP * 1.2
					S.anim(0.8, function(a)
						if sd.Parent then
							local p = Hd:Lerp(to, a) + (d * wide + UP * 2) * math.sin(a * math.pi) * 1.4
							sd.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 25, a * 6)
						end
					end, function()
						S.fade(sd, 0.2)
					end)
				end
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TIC TIC TIC!", c = DRY, size = 1.3 })
				S.show("props", P + UP * 2, { c = DRY, c2 = cO, n = 8, mode = "wedge", size = 0.3 })
				S.hit(u, P, 4, 8 * k, { knock = 14, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.anim(0.35, function(a)
					st.h = 4.5 * (1 - a)
				end)
				S.fade(stem, 0.4)
				S.fade(disk, 0.4)
				for i = 1, NP do
					S.fade(pet[i], 0.4)
				end
				S.remove(sun)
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
			end, "calendula")
		end,
	}
end
