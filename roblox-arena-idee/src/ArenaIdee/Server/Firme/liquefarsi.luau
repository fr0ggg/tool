-- LIQUEFARSI (stella T, transform): diventi una pozza d'acqua che scivola ovunque, come sempre. In piu'
-- spuntano due VASI COMUNICANTI di vetro: uno alto accanto a te e uno basso attorno al nemico, uniti da un
-- tubo che corre per terra. Ti versi nel vaso alto, "GLU GLU GLU...", e l'acqua sale insieme in tutti e
-- due, con una barchetta di carta che galleggia su da lui (il cerchio avvisa). Ma il vaso del nemico e' piu'
-- basso: "IL PIU' BASSO TRABOCCA!", e l'acqua schizza fuori dall'orlo e lo spara in alto: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 170, 240)
	local GLASS = Color3.fromRGB(210, 235, 250)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local HA, HB = 8, 4.5

	local function vessels(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + side * 3 + d * 1)
		local PA = P - A
		local plen = math.max(0.5, PA.Magnitude)
		local pd = (PA.Magnitude > 0.1) and PA.Unit or d
		local L = 3.2
		local RB = 2.8
		local V = CFrame.Angles(0, 0, math.pi / 2)
		local glassA = S.part({ shape = "Cylinder", size = Vector3.new(HA, 2.4, 2.4), color = GLASS, mat = "Glass", transp = 0.7, life = L })
		local glassB = S.part({ shape = "Cylinder", size = Vector3.new(HB, RB * 2, RB * 2), color = GLASS, mat = "Glass", transp = 0.75, life = L })
		local pipe = S.part({ size = Vector3.new(1, 0.8, plen), color = GLASS, mat = "Glass", transp = 0.6, life = L, cf = CFrame.lookAt((A + P) / 2 + UP * 0.4, P + UP * 0.4) })
		local wA = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.1, 2.1), color = cW, mat = "Glass", transp = 0.25, life = L })
		local wB = S.part({ shape = "Cylinder", size = Vector3.new(0.1, RB * 2 - 0.3, RB * 2 - 0.3), color = cW, mat = "Glass", transp = 0.3, life = L })
		local wP = S.part({ size = Vector3.new(0.7, 0.5, 0.1), color = cW, transp = 0.3, life = L })
		local hull = S.part({ size = Vector3.new(0.9, 0.35, 1.6), color = PAPER, mat = "Fabric", life = L })
		local sail = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1, 1), color = PAPER, mat = "Fabric", life = L })
		-- rise = vetri che salgono, lv = livello comune, flow = acqua nel tubo, over = trabocco
		local st = { rise = 0, lv = 0.1, flow = 0, over = 0, boat = 0 }
		S.loop(function(dt, t)
			if not glassA.Parent then
				return false
			end
			local r = st.rise
			glassA.Size = Vector3.new(HA * r + 0.1, 2.4, 2.4)
			glassA.CFrame = CFrame.new(A + UP * (HA * r / 2)) * V
			glassB.Size = Vector3.new(HB * r + 0.1, RB * 2, RB * 2)
			glassB.CFrame = CFrame.new(P + UP * (HB * r / 2)) * V
			local lv = math.min(st.lv, HB)
			wA.Size = Vector3.new(lv, 2.1, 2.1)
			wA.CFrame = CFrame.new(A + UP * (lv / 2)) * V
			local hb = (st.flow >= 1) and (lv + st.over) or 0.1
			wB.Size = Vector3.new(hb, RB * 2 - 0.3 + st.over * 0.6, RB * 2 - 0.3 + st.over * 0.6)
			wB.CFrame = CFrame.new(P + UP * (hb / 2)) * V
			local pl = plen * st.flow
			wP.Size = Vector3.new(0.7, 0.5, math.max(0.1, pl))
			wP.CFrame = CFrame.lookAt(A + pd * (pl / 2) + UP * 0.4, A + pd * (pl + 1) + UP * 0.4)
			st.boat = st.boat + dt * 2
			local bp = P + Vector3.new(math.cos(st.boat), 0, math.sin(st.boat)) * 1.4 + UP * (hb + 0.2 + math.sin(t * 6) * 0.08)
			local bcf = CFrame.lookAt(bp, bp + Vector3.new(-math.sin(st.boat), 0, math.cos(st.boat)))
			hull.CFrame = bcf
			sail.CFrame = bcf * CFrame.new(0, 0.6, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, RB + 0.6, 1.55, c)
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				S.say(u.model, "GLU GLU GLU...", cW, 0.6)
				S.fx("line", { c = cW, from = G.pos(u) + UP * 2, to = A + UP * (HA + 0.5), w = 0.6 })
				S.anim(0.3, function(a)
					st.lv = 0.1 + 0.9 * a
					st.flow = a
				end)
			end },
			{ 0.65, function()
				S.show("label", P + UP * 7, { tx = "VASI COMUNICANTI!", c = cW, size = 1.1 })
				S.anim(0.9, function(a)
					st.lv = 1 + (HB - 1) * a
				end)
				local list = S.targets(u.team, P, RB + 0.6)
				for i = 1, #list do
					S.status(list[i].u, "slow", 1.2, 1, u)
				end
			end },
			{ 1.3, function()
				S.say(P + UP * 9, "IL PIU' BASSO TRABOCCA!", cW, 0.6)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.over = 3 * S.ease.out(a)
				end)
				S.show("label", P + UP * 8, { tx = "SPLASH!", c = c, size = 1.4 })
				S.fx("geyser", { c = cW, pos = P, r = 3 })
				S.show("props", P + UP * 5, { c = cW, c2 = PAPER, n = 8, mode = "ball", size = 0.5 })
				S.hit(u, P, RB + 0.6, 12 * k, { knock = 10, up = 36, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.anim(0.5, function(a)
					st.over = 3 * (1 - a)
					st.lv = HB * (1 - a) + 0.1
				end)
			end },
			{ 2.7, function()
				for _, p in ipairs({ glassA, glassB, pipe, wA, wB, wP, hull, sail }) do
					S.fade(p, 0.4)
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
			vessels(ps, item)
		end,
	}
end
