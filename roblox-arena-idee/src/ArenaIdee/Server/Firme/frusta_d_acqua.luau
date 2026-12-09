-- FRUSTA D'ACQUA (stella M, melee): le frustate d'acqua lunghe che spazzano via restano. Al primo colpo e
-- poi ogni quattro accanto a te cade una TROTTOLA di legno gigante, di quelle che si fanno girare a
-- frustate. A terra si accende la corsia fino al nemico: "SCHIOCC!", la frusta la colpisce e la trottola
-- parte ronzando lungo la corsia travolgendo chi trova. Arrivata dal nemico gli gira attorno "VRRRR..."
-- (anello d'avviso), poi la seconda frustata: "SCHIOCC!!" e la trottola esplode in uno spruzzo: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(200, 140, 70)
	local STRIPE = Color3.fromRGB(220, 50, 50)
	local WATER = Color3.fromRGB(80, 180, 240)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function lash(u, to, c)
		local from = u.root.Position + UP
		local mid = (from + to) / 2 + UP * 2
		S.part({ size = Vector3.new(0.35, 0.35, (mid - from).Magnitude), cf = CFrame.lookAt((from + mid) / 2, mid), color = c, neon = true, transp = 0.3, life = 0.25 })
		S.part({ size = Vector3.new(0.35, 0.35, (to - mid).Magnitude), cf = CFrame.lookAt((mid + to) / 2, to), color = c, neon = true, transp = 0.3, life = 0.25 })
		S.show("label", to + UP * 4, { tx = "SCHIOCC!", c = c, size = 1 })
		S.show("props", to, { c = c, n = 5, mode = "ball", size = 0.3 })
	end

	local function top(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.topBusy = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local cW = item.colors[2] or WOOD
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + d * 3 + side * 2.5)
		local P = S.ground(G.pos(e))
		local life = 2.7
		local pcs = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3.2, 3.2), color = cW, mat = "Wood", life = life }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.3, 3.3), color = STRIPE, life = life }),
			S.part({ shape = "Cylinder", size = Vector3.new(1.1, 1.8, 1.8), color = cW, mat = "Wood", life = life }),
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = STRIPE, life = life }),
			S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = STRIPE, life = life }),
		}
		local OFF = { 1.6, 1.6, 0.8, 0.25, 2.4 }
		local st = { pos = A + UP * 14, tilt = 0 }
		S.loop(function(dt, t)
			if not pcs[1].Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.tilt * math.sin(t * 9), t * 25, st.tilt * math.cos(t * 9))
			for i = 1, #pcs do
				if pcs[i].Parent then
					pcs[i].CFrame = cf * CFrame.new(0, OFF[i], 0) * VERT
				end
			end
			return true
		end, life)
		S.fly(pcs[1], A + UP * 14, A, 0.3)
		S.anim(0.3, function(a)
			st.pos = (A + UP * 14):Lerp(A, a * a)
		end, function()
			S.show("label", A + UP * 4, { tx = "TOC!", c = cW, size = 0.8 })
		end)
		local lane = S.part({ size = Vector3.new(3, 0.12, (P - A).Magnitude + 2), cf = CFrame.lookAt((A + P) / 2 + UP * 0.1, P + UP * 0.1), color = c, neon = true, transp = 0.55, life = 1.2 })
		S.seq({
			{ 0.55, function()
				if not (u.alive and u.root) then
					return
				end
				lash(u, A + UP, c)
				local seen = {}
				local prev = A
				S.anim(0.5, function(a)
					local cur = A:Lerp(P - G.flatDir(A, P) * 2, a)
					st.pos = cur
					S.sweep(u, prev, cur, 2.5, 4 * k, { knock = 12, fx = item.fx, bag = bag }, seen)
					prev = cur
				end)
				S.fade(lane, 0.4)
			end },
			{ 1.08, function()
				S.show("label", P + UP * 5, { tx = "VRRRR...", c = cW, size = 0.9 })
				S.warn(P, 4.5, 0.75, c)
				S.show("ring", P + UP * 0.2, { c = c, r = 4.5, dur = 0.75 })
				st.tilt = 0.25
				S.anim(0.75, function(a)
					local ang = a * math.pi * 4
					st.pos = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2
				end)
			end },
			{ 1.85, function()
				if not (u.alive and u.root) then
					return
				end
				lash(u, P + UP, c)
				S.show("label", P + UP * 7, { tx = "SPLASH!", c = c, size = 1.3 })
				S.fx("geyser", { c = c, pos = P, r = 4 })
				S.hit(u, P, 4.5, 8 * k, { knock = 20, up = 14, fx = item.fx, bag = bag })
				for i = 1, #pcs do
					local p = pcs[i]
					if p.Parent then
						S.fly(p, p.Position, S.ground(P + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))) + UP * 0.4, 0.5, 6, nil, 2)
						S.fade(p, 0.6)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.topBusy or 0) then
				return
			end
			top(ps, item, w)
		end,
	}
end
