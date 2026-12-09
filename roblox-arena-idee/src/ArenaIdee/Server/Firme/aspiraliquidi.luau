-- ASPIRALIQUIDI (stella R, force): il vortice d'acqua che trascina tutto verso il bidone resta. Al primo uso
-- e poi ogni tre accanto al nemico atterra il BIDONE giallo e sotto i suoi piedi c'e' una POZZA (il cerchio
-- avvisa): il tubo ci si tuffa e "SLUUURP!", la beve tutta e lo strattona. Poi il tubo si alza sopra di lui
-- come la proboscide di un elefantino, "PRUUU!", e gli fa la doccia dall'alto: "SPLASH!". "...VUOTO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 170, 255)
	local HOSE = Color3.fromRGB(45, 45, 50)
	local N = 7

	local function bezier(a, c, b, t)
		return a:Lerp(c, t):Lerp(c:Lerp(b, t), t)
	end

	local function trunk(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.aspT = G.now() + 3.5
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or Color3.fromRGB(250, 205, 40)
		local cK = item.colors[2] or HOSE
		local cW = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = S.ground(P + side * 6 + d * 2)
		local L = 3.6
		local V = CFrame.Angles(0, 0, math.pi / 2)
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 4, 4), color = cY, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.3, 4.3), color = cK, life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 8, 8), cf = CFrame.new(P + UP * 0.1) * V, color = cW, mat = "Glass", transp = 0.35, life = L })
		local seg = {}
		for i = 1, N do
			seg[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cK, life = L })
		end
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.5, 1.5), color = cK, life = L })
		-- st.dy: il bidone che atterra; st.tip: punta del tubo; st.hop: saltello del bidone
		local st = { dy = 14, tip = D + UP * 6, hop = 0 }
		S.loop(function(dt, t)
			if not drum.Parent then
				return false
			end
			local B = D + UP * (st.dy + st.hop)
			drum.CFrame = CFrame.new(B + UP * 2.2) * V
			lid.CFrame = CFrame.new(B + UP * 4.5) * V
			local A = B + UP * 4.8
			local C = (A + st.tip) / 2 + UP * 5
			for i = 1, N do
				local p = bezier(A, C, st.tip, i / (N + 1)) + UP * math.sin(t * 9 + i) * 0.15
				seg[i].CFrame = CFrame.new(p)
			end
			local prev = bezier(A, C, st.tip, N / (N + 1))
			nozzle.CFrame = CFrame.lookAt(st.tip, st.tip + (st.tip - prev)) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.dy = 14 * (1 - a * a)
		end, function()
			S.show("label", D + UP * 6, { tx = "TUD!", c = cY, size = 0.8 })
		end)
		S.say(P + UP * 6, "UNA POZZA!", cW, 0.6)
		S.warn(P, 4, 0.6, cW)
		-- il tubo si tuffa nella pozza e la beve
		S.seq({
			{ 0.3, function()
				local from = st.tip
				S.anim(0.35, function(a)
					st.tip = from:Lerp(P + UP * 0.8 - d * 1.5, S.ease.out(a))
				end)
			end },
			{ 0.7, function()
				S.say(D + UP * 7, "SLUUURP!", cY, 0.7)
				S.show("meter", D + UP * 6, { tx = "BIDONE", c = cW, dur = 0.7 })
				S.anim(0.6, function(a)
					pool.Size = Vector3.new(0.15, 8 * (1 - a) + 0.2, 8 * (1 - a) + 0.2)
				end)
				if u.alive then
					S.hit(u, P, 4, 3 * k, { knock = 4, stun = 0.3, slow = 1, fx = item.fx, bag = bag })
				end
			end },
			-- la proboscide si alza sopra il nemico
			{ 1.35, function()
				local from = st.tip
				S.anim(0.4, function(a)
					st.tip = from:Lerp(P + UP * 9 + side * 1.5, S.ease.back(a))
				end)
				S.anim(0.3, function(a)
					st.hop = math.sin(a * math.pi) * 1.5
				end)
				S.warn(P, 4, 0.7, cW)
			end },
			{ 1.75, function()
				S.say(nozzle, "PRUUU!", cY, 0.5)
				S.show("label", P + UP * 12, { tx = "PRUUU!", c = cY, size = 1 })
			end },
			{ 2.05, function()
				for i = 1, 5 do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.2, 0.9), color = cW, mat = "Glass", transp = 0.2, life = 0.6 })
					local off = Vector3.new(math.cos(i * 1.3), 0, math.sin(i * 1.3)) * 1.6
					S.fly(drop, st.tip, P + off + UP * 0.5, 0.2 + i * 0.03, 0, function()
						S.fade(drop, 0.1)
					end)
				end
			end },
			{ 2.25, function()
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = cW, size = 1.3 })
				S.show("smoke", P + UP, { c = cW, n = 6 })
				pool.Size = Vector3.new(0.15, 6, 6)
				if u.alive then
					S.hit(u, P, 4, 9 * k, { knock = 26, up = 10, slow = 1.5, fx = item.fx, bag = bag })
				end
			end },
			{ 2.65, function()
				local from = st.tip
				S.say(D + UP * 7, "...VUOTO.", cK, 0.6)
				S.anim(0.4, function(a)
					st.tip = from:Lerp(D + side * 2 + UP * 1, a)
				end)
			end },
			{ 3.1, function()
				for _, p in ipairs({ drum, lid, pool, nozzle, seg[1], seg[2], seg[3], seg[4], seg[5], seg[6], seg[7] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.aspT or 0) then
				return
			end
			trunk(ps, item, w)
		end,
	}
end
