-- IDROMASSAGGIO (stella K, aura): bolle calde ovunque e chi entra nella vasca si rimette in forma, come
-- sempre. In piu' sotto il nemico si apre una VASCA IDROMASSAGGIO rotonda che ribolle (il cerchio avvisa),
-- con tre bocchette sul bordo che si accendono a turno: "BLUB!" un getto lo fa saltellare, poi la bocchetta
-- dopo, "BLUB!", e un'altra ancora. Gran finale: "MASSAGGIO TOTALE!" e dal fondo un geyser di bolle lo spara in cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TILE = Color3.fromRGB(245, 248, 250)
	local METAL = Color3.fromRGB(200, 205, 215)
	local FOAM = Color3.fromRGB(235, 250, 255)

	local function tub(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or TILE
		local cW = item.colors[2] or Color3.fromRGB(110, 200, 245)
		local c = G.fxColor(item.fx, cW)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local L = 3.4
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1, 1), color = cR, life = L })
			local water = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cW, transp = 0.2, life = L })
			local geyser = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = FOAM, transp = 1, life = L })
			local jets = {}
			for i = 1, 3 do
				local a = i * math.pi * 2 / 3
				jets[i] = { dir = Vector3.new(math.cos(a), 0, math.sin(a)), on = false,
					nz = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = METAL, mat = "Metal", life = L }),
					jet = S.part({ size = Vector3.new(0.7, 0.7, 1), color = FOAM, transp = 1, life = L }) }
			end
			-- g = grandezza della vasca, gy = altezza del geyser (0 = spento)
			local st = { g = 0.1, gy = 0 }
			S.loop(function(dt, t)
				if not rim.Parent then
					return false
				end
				local R = 10 * st.g
				local rot = CFrame.Angles(0, 0, math.pi / 2)
				rim.Size = Vector3.new(1.2, R, R)
				rim.CFrame = CFrame.new(P + UP * 0.6) * rot
				water.Size = Vector3.new(0.3, R - 0.8, R - 0.8)
				water.CFrame = CFrame.new(P + UP * (1.15 + math.sin(t * 9) * 0.06)) * rot
				local T = P + UP * 3
				for i = 1, 3 do
					local j = jets[i]
					local N = P + j.dir * (R / 2 - 0.2) + UP * 1.4
					j.nz.CFrame = CFrame.new(N)
					if j.on then
						local B = T + j.dir * math.sin(t * 30) * 0.2
						j.jet.Transparency = 0.15
						j.jet.Size = Vector3.new(0.7, 0.7, math.max(0.2, (B - N).Magnitude))
						j.jet.CFrame = CFrame.lookAt((N + B) / 2, B)
					end
				end
				if st.gy > 0 then
					geyser.Transparency = 0.1
					geyser.Size = Vector3.new(st.gy, 3 + math.sin(t * 25) * 0.3, 3 + math.sin(t * 25) * 0.3)
					geyser.CFrame = CFrame.new(P + UP * (1 + st.gy / 2)) * rot
				end
				return t < L - 0.05
			end, L)
			S.anim(0.35, function(a)
				st.g = 0.1 + 0.9 * S.ease.back(a)
			end)
			S.say(P + UP * 5, "CHE BOLLE!", cW, 0.8)
			S.show("glyphs", P + UP * 1.5, { tx = "o", c = FOAM, n = 10, mode = "rise", dur = 2.2 })
			S.warn(P, 5, 1.75, c)
			-- una bocchetta: si accende (gonfia e brilla) e dopo 0,5 s spara il getto verso il centro
			local function jet(i, dmg)
				local j = jets[i]
				S.anim(0.5, function(a)
					local s = 0.9 + math.sin(a * math.pi * 4) * 0.25 + a * 0.3
					j.nz.Size = Vector3.new(s, s, s)
				end, function()
					j.on = true
					S.say(j.nz, "BLUB!", cW, 0.35)
					if u.alive then
						S.hit(u, P, 4, dmg, { knock = 0, up = 9, fx = item.fx, bag = bag })
					end
					G.after(0.25, function()
						j.on = false
						j.jet.Transparency = 1
					end, "idromassaggio getto")
				end)
			end
			S.seq({
				{ 0.5, function()
					jet(1, 2 * k)
				end },
				{ 0.85, function()
					jet(2, 2 * k)
				end },
				{ 1.2, function()
					jet(3, 2 * k)
				end },
				{ 1.8, function()
					S.say(P + UP * 7, "MASSAGGIO TOTALE!", cW, 0.7)
					S.warn(P, 3.8, 0.75, FOAM)
					for i = 1, 3 do
						jets[i].on = true
					end
				end },
				{ 2.55, function()
					for i = 1, 3 do
						jets[i].on = false
						jets[i].jet.Transparency = 1
					end
					S.anim(0.25, function(a)
						st.gy = 12 * S.ease.out(a)
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 9, { tx = "SPLASH!", c = cW, size = 1.3 })
					S.fx("geyser", { c = FOAM, pos = P, r = 3.8 })
					S.hit(u, P, 3.8, 6 * k, { knock = 6, up = 30, fx = item.fx, bag = bag })
				end },
				{ 3.0, function()
					st.gy = 0
					S.fade(rim, 0.35)
					S.fade(water, 0.35)
					S.fade(geyser, 0.35)
					for i = 1, 3 do
						S.fade(jets[i].nz, 0.35)
					end
				end },
			})
		end, "idromassaggio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			tub(ps, item)
		end,
	}
end
