-- FOGLIO PROTOCOLLO (stella P, melee): il taglietto di carta resta. Al primo colpo e poi ogni quattro, sotto
-- il nemico si stende un foglio a quadretti gigante e una matita ci disegna la griglia del TRIS. Gioca da
-- sola contro se stessa: "X!" in un angolo, "O!" nell'altro, poi la matita punta il centro, proprio sotto i
-- piedi del nemico (il cerchio e' l'avviso): "X!", TAC! Poi "O!"... e l'ultima "X!": "TRIS!". La diagonale
-- vincente si accende e una riga rossa la taglia tutta d'un colpo, spazzando via chi ci sta sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(248, 248, 240)
	local LINE = Color3.fromRGB(110, 160, 230)
	local WOOD = Color3.fromRGB(250, 200, 60)
	local CELL = 3
	-- mosse: { casella 1..9, "X" o "O", tempo }
	local MOVES = { { 1, "X", 0.45 }, { 3, "O", 0.75 }, { 5, "X", 1.6 }, { 7, "O", 1.85 }, { 9, "X", 2.1 } }

	local function tris(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.trisT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[3] or Color3.fromRGB(230, 50, 50)
		local cB = item.colors[2] or LINE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local function cellPos(i)
			local r = math.floor((i - 1) / 3)
			local q = (i - 1) % 3
			return P + d * ((1 - r) * CELL) + side * ((q - 1) * CELL)
		end
		local sheet = S.part({ size = Vector3.new(10, 0.1, 10), color = item.colors[1] or PAPER, mat = "Fabric", cf = S.face(P + UP * 0.05, d), life = L })
		local grid = {}
		for i = 1, 4 do
			grid[i] = S.part({ size = Vector3.new(0.25, 0.12, 0.1), color = cB, neon = true, life = L })
		end
		local pencil = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.6, 0.6), color = WOOD, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(40, 40, 45), life = L })
		local st = { pen = cellPos(1) + UP * 6 }
		S.loop(function(dt, t)
			if not pencil.Parent then
				return false
			end
			local p = st.pen + UP * (math.sin(t * 9) * 0.25)
			pencil.CFrame = CFrame.new(p + UP * 1.9) * CFrame.Angles(0, 0, math.pi / 2 - 0.3)
			tip.CFrame = CFrame.new(p + side * 0.05)
			return u.alive
		end, L)
		-- la griglia si disegna
		S.anim(0.3, function(a)
			for i = 1, 4 do
				local off = (i % 2 == 1) and -CELL / 2 or CELL / 2
				local cf
				if i <= 2 then
					cf = S.face(P + side * off + UP * 0.12, d)
				else
					cf = S.face(P + d * off + UP * 0.12, side)
				end
				grid[i].Size = Vector3.new(0.25, 0.12, 0.1 + 9 * a)
				grid[i].CFrame = cf
			end
		end)
		local function pen(to, time)
			local from = st.pen
			S.anim(time, function(a)
				st.pen = from:Lerp(to + UP * 0.4, S.ease.out(a))
			end)
		end
		local function mark(i, kind)
			local p = cellPos(i) + UP * 0.15
			if kind == "X" then
				for j = 1, 2 do
					S.part({ size = Vector3.new(0.5, 0.15, 2.6), color = cR, neon = true, cf = S.face(p, d) * CFrame.Angles(0, (j == 1) and math.pi / 4 or -math.pi / 4, 0), life = L - 0.2 })
				end
			else
				S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.4, 2.4), color = cB, neon = true, cf = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2), life = L - 0.2 })
				S.part({ shape = "Cylinder", size = Vector3.new(0.14, 1.5, 1.5), color = PAPER, cf = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2), life = L - 0.2 })
			end
			S.show("label", p + UP * 4, { tx = kind .. "!", c = (kind == "X") and cR or cB, size = 0.8 })
		end
		for m = 1, #MOVES do
			local mv = MOVES[m]
			G.after(mv[3] - 0.2, function()
				pen(cellPos(mv[1]), 0.18)
			end, "tris matita")
			G.after(mv[3], function()
				if not u.alive then
					return
				end
				mark(mv[1], mv[2])
				if mv[1] == 5 then
					S.fx("thud", { pos = P, r = 2 })
					S.hit(u, P, 2.2, 4 * k, { stun = 0.35, knock = 3, fx = item.fx, bag = bag })
				end
			end, "tris segno")
		end
		-- la matita punta il centro: avviso
		G.after(0.95, function()
			S.say(P + UP * 6, "AL CENTRO...", cB, 0.6)
			S.warn(P, 2.2, 0.65, c)
		end, "tris centro")
		local A, B = cellPos(1) + UP * 1, cellPos(9) + UP * 1
		G.after(2.15, function()
			S.say(P + UP * 7, "TRIS!", cR, 0.7)
			S.part({ size = Vector3.new(2.6, 0.1, (B - A).Magnitude + 2), color = c, neon = true, transp = 0.55, cf = S.face((A + B) / 2 - UP * 0.85, (B - A).Unit), life = 0.65 })
		end, "tris avviso")
		G.after(2.8, function()
			if not u.alive then
				return
			end
			local seen = {}
			local prev = A
			local slash = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = cR, neon = true, life = 0.6 })
			S.anim(0.2, function(a)
				local p = A:Lerp(B, a)
				slash.Size = Vector3.new(0.6, 0.6, 0.6 + (p - A).Magnitude)
				slash.CFrame = S.face((A + p) / 2, (B - A).Unit)
				S.sweep(u, prev, p, 2, 7 * k, { knock = 20, up = 6, fx = item.fx, bag = bag }, seen)
				prev = p
			end, function()
				S.show("label", B + UP * 4, { tx = "ZAC!", c = cR, size = 1.2 })
				S.fade(slash, 0.3)
			end)
		end, "tris taglio")
		G.after(3.1, function()
			S.fade(sheet, 0.3)
			S.fade(pencil, 0.3)
			S.fade(tip, 0.3)
			for i = 1, 4 do
				S.fade(grid[i], 0.3)
			end
		end, "tris via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.trisT or 0) then
				return
			end
			tris(ps, item, w)
		end,
	}
end
