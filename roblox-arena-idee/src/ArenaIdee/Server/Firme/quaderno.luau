-- QUADERNO (stella L, shoot): le pagine strappate che volano come lame restano. Al primo colpo e poi ogni
-- quattro, sotto il nemico si stende un foglio a QUADRETTI gigante e si gioca a battaglia navale: "B4?"...
-- "ACQUA!" (spruzzo nella casella accanto). "C3?"... "COLPITO!", una X rossa proprio sotto di lui. Poi il
-- foglio si piega da solo in una BARCHETTA DI CARTA che gli piomba addosso dall'alto: "AFFONDATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 245, 235)
	local GRID = Color3.fromRGB(120, 170, 230)
	local RED = Color3.fromRGB(220, 40, 40)
	local SEA = Color3.fromRGB(80, 160, 240)
	local CELL = 3
	local HALF = 7.5

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[2] or PAPER
		local cG = item.colors[1] or GRID
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + d)
		local L = 3.2
		local all = {}
		local function add(p)
			all[#all + 1] = p
			return p
		end
		local sheet = add(S.part({ size = Vector3.new(HALF * 2, 0.1, HALF * 2), color = cP, mat = "SmoothPlastic", life = L }))
		local lines = {}
		for i = 0, 3 do
			local x = (i - 1.5) * CELL
			lines[#lines + 1] = { add(S.part({ size = Vector3.new(0.12, 0.12, HALF * 2), color = cG, life = L })), x, true }
			lines[#lines + 1] = { add(S.part({ size = Vector3.new(HALF * 2, 0.12, 0.12), color = cG, life = L })), x, false }
		end
		local margin = add(S.part({ size = Vector3.new(0.15, 0.13, HALF * 2), color = RED, life = L }))
		local st = { open = 0 }
		S.loop(function(dt, t)
			if not sheet.Parent then
				return false
			end
			local s = math.max(0.05, st.open)
			sheet.Size = Vector3.new(HALF * 2 * s, 0.1, HALF * 2)
			sheet.CFrame = F
			for i = 1, #lines do
				local ln = lines[i]
				if ln[3] then
					ln[1].CFrame = F * CFrame.new(ln[2] * s, 0.06, 0)
				else
					ln[1].Size = Vector3.new(HALF * 2 * s, 0.12, 0.12)
					ln[1].CFrame = F * CFrame.new(0, 0.06, ln[2])
				end
			end
			margin.CFrame = F * CFrame.new(-(HALF - 1.5) * s, 0.07, 0)
			return t < 0.4
		end, 0.45)
		S.anim(0.35, function(a)
			st.open = S.ease.out(a)
		end)
		local function mark(pos, col, cross)
			if cross then
				for j = 1, 2 do
					local p = add(S.part({ size = Vector3.new(0.4, 0.15, 3.2), color = col, neon = true, life = L }))
					p.CFrame = CFrame.new(pos + UP * 0.2) * CFrame.Angles(0, (j == 1) and 0.785 or -0.785, 0)
				end
			else
				local p = add(S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.2, 2.2), color = col, life = L }))
				p.CFrame = CFrame.new(pos + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end
		local miss = P + side * CELL + d * CELL
		S.say(P + UP * 7, "B4?", cG, 0.6)
		S.warn(miss, 1.8, 0.6, SEA)
		S.seq({
			{ 0.6, function()
				mark(miss, SEA, false)
				S.show("label", miss + UP * 4, { tx = "ACQUA!", c = SEA, size = 0.8 })
				S.fx("geyser", { c = SEA, pos = miss, r = 1.5 })
				if u.alive then
					S.hit(u, miss, 1.8, 2 * k, { knock = 6, fx = item.fx, bag = w })
				end
			end },
			{ 0.7, function()
				S.say(P + UP * 7, "C3?", cG, 0.6)
				S.warn(P, 2.4, 0.6, c)
			end },
			{ 1.3, function()
				mark(P, c, true)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "COLPITO!", c = c, size = 1 })
				S.hit(u, P, 2.4, 3 * k, { knock = 4, stun = 0.5, fx = item.fx, bag = w })
			end },
			{ 1.45, function()
				S.warn(P, 4, 0.8, Color3.fromRGB(255, 230, 90))
				S.say(P + UP * 8, "...E ORA?", cG, 0.5)
				-- la barchetta di carta: scafo a trapezio (blocco + due cunei capovolti) e vela a triangolo
				local hull = add(S.part({ size = Vector3.new(3.2, 1.4, 2), color = cP, life = L }))
				local bow = add(S.part({ shape = "Wedge", size = Vector3.new(2, 1.4, 1.6), color = cP, life = L }))
				local stern = add(S.part({ shape = "Wedge", size = Vector3.new(2, 1.4, 1.6), color = cP, life = L }))
				local sail = add(S.part({ shape = "Wedge", size = Vector3.new(0.2, 3, 3), color = cP, life = L }))
				local FLIP = CFrame.Angles(0, 0, math.pi)
				S.anim(0.8, function(a)
					local f = CFrame.new(P + UP * (18 - 16.8 * a * a)) * CFrame.Angles(0, a * math.pi, 0)
					local bx = f.RightVector
					hull.CFrame = f
					local pb = (f * CFrame.new(2.4, 0, 0)).Position
					bow.CFrame = CFrame.lookAt(pb, pb + bx) * FLIP
					local ps2 = (f * CFrame.new(-2.4, 0, 0)).Position
					stern.CFrame = CFrame.lookAt(ps2, ps2 - bx) * FLIP
					local pv = (f * CFrame.new(0, 2.2, 0)).Position
					sail.CFrame = CFrame.lookAt(pv, pv + bx)
				end)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "AFFONDATO!", c = c, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = SEA, c2 = cP, n = 12, size = 0.5 })
				S.fx("geyser", { c = SEA, pos = P, r = 4 })
				S.hit(u, P, 4, 6 * k, { knock = 12, up = 12, fx = item.fx, bag = w })
			end },
			{ 2.7, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.navT or -10) < 3.5 then
				return
			end
			w.navT = G.now()
			play(ps, item, w)
		end,
	}
end
