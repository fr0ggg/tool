-- CINTURA PORTA ATTREZZI (stella S, buff): ogni attrezzo a portata di mano, piu' forza e piu' velocita' come
-- sempre. In piu' una CINTURA da lavoro gigante, col borsello e i manici degli attrezzi che spuntano, gira
-- attorno al nemico e si stringe alla sua vita (il cerchio avvisa): "TAGLIA UNICA!", "BUCO 1... BUCO 2...
-- BUCO 3!". Poi "PRONTI... VIA!": qualcuno tira il capo della cintura come lo spago di una trottola, lei si
-- srotola di colpo e il nemico parte girando e sbanda via: "GIRA-GIRA!". La cintura torna da te: "CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(140, 85, 45)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local N = 10

	local function belt(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEATHER
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = P + UP * 2.6
		local L = 3.6
		local seg = {}
		for i = 1, N do
			seg[i] = S.part({ size = Vector3.new(0.35, 1.1, 1.6), color = cL, mat = "Fabric", life = L })
		end
		local buckle = S.part({ size = Vector3.new(0.5, 1.5, 1.4), color = cS, mat = "Metal", life = L })
		local pouch = S.part({ size = Vector3.new(1, 1.4, 1.5), color = cL, mat = "Fabric", life = L })
		local handle1 = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.35, 0.35), color = Color3.fromRGB(240, 190, 40), life = L })
		local handle2 = S.part({ size = Vector3.new(0.2, 1.8, 0.5), color = cS, mat = "Metal", life = L })
		-- r = raggio della cintura, rot = giro, unroll = srotolata verso la linea dritta (0..1), home = torna da te
		local st = { r = 7, rot = 0, spd = 2, unroll = 0, home = 0 }
		local relA = math.atan2(side.Z, side.X)
		S.loop(function(dt, t)
			if not seg[1].Parent then
				return false
			end
			st.rot = st.rot + st.spd * dt
			local center = C
			if st.home > 0 and u.root then
				center = C:Lerp(G.pos(u) + UP * 0.5, st.home)
			end
			local rr = st.r * (1 - 0.65 * st.home)
			local rel = center + Vector3.new(math.cos(relA), 0, math.sin(relA)) * rr
			local tan = Vector3.new(-math.sin(relA), 0, math.cos(relA))
			local slen = 2 * math.pi * rr / N
			local function ringCf(a, off)
				local p = center + Vector3.new(math.cos(a), 0, math.sin(a)) * (rr + (off or 0))
				return CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
			end
			for i = 1, N do
				local a = st.rot + (i - 1) * (2 * math.pi / N)
				local cf = ringCf(a)
				if st.unroll > 0 then
					local lp = rel + tan * ((i - 1) * 1.7)
					cf = cf:Lerp(CFrame.lookAt(lp, lp + tan), st.unroll)
				end
				seg[i].CFrame = cf
			end
			buckle.CFrame = seg[1].CFrame * CFrame.new(0.2, 0, 0)
			pouch.CFrame = seg[4].CFrame * CFrame.new(0.7, -0.3, 0)
			handle1.CFrame = seg[6].CFrame * CFrame.new(0.5, 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			handle2.CFrame = seg[8].CFrame * CFrame.new(0.4, 1, 0)
			return true
		end, L)
		S.say(C + UP * 4, "TAGLIA UNICA!", cL, 0.8)
		S.warn(P, 3.5, 0.9, c)
		S.anim(0.9, function(a)
			st.r = 7 - 4.8 * S.ease.inOut(a)
		end)
		S.seq({
			{ 0.55, function()
				S.show("label", C + UP * 3, { tx = "BUCO 1...", c = cS, size = 0.7 })
			end },
			{ 0.75, function()
				S.show("label", C + UP * 3.5, { tx = "BUCO 2...", c = cS, size = 0.8 })
			end },
			{ 0.95, function()
				st.spd = 0
				S.show("label", C + UP * 4, { tx = "BUCO 3!", c = cS, size = 1 })
				if u.alive then
					S.hit(u, P, 3.5, 3 * k, { knock = 1, slow = 1.5, fx = item.fx, bag = bag })
				end
			end },
			{ 1.4, function()
				S.say(C + UP * 4, "PRONTI...", c, 0.6)
				S.warn(P, 3.8, 0.65, c)
				S.anim(0.6, function(a)
					st.r = 2.2 + 0.25 * math.sin(a * 30)
				end)
			end },
			{ 2.05, function()
				S.show("label", C + UP * 4, { tx = "VIA! GIRA-GIRA!", c = c, size = 1.2 })
				S.show("ring", C, { c = cL, r = 6 })
				st.spd = -30
				S.anim(0.35, function(a)
					st.unroll = S.ease.out(a)
				end)
				if u.alive then
					local tan = Vector3.new(-math.sin(relA), 0, math.cos(relA))
					local n, list = S.hit(u, P - tan * 2, 4, 10 * k, { knock = 34, up = 8, fx = item.fx, bag = bag })
					if list then
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5)
						end
					end
				end
			end },
			{ 2.6, function()
				st.spd = 6
				S.anim(0.5, function(a)
					st.unroll = 1 - a
					st.home = S.ease.inOut(a)
				end, function()
					S.say(u.model or (G.pos(u) + UP * 4), "CLIC! TUTTO A PORTATA DI MANO!", cS, 0.7)
				end)
			end },
			{ 3.2, function()
				for i = 1, N do
					S.fade(seg[i], 0.3)
				end
				S.fade(buckle, 0.3)
				S.fade(pouch, 0.3)
				S.fade(handle1, 0.3)
				S.fade(handle2, 0.3)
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
				belt(ps, item)
			end, "cintura_porta_attrezzi")
		end,
	}
end
