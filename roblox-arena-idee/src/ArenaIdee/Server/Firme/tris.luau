-- TRIS (stella K, trap): i tre segni-mina a terra restano. In piu' sotto il nemico si accende una griglia
-- del tris al neon (il cerchio e' l'avviso) e si gioca una partita lampo: cade una X, poi un O, una X,
-- un O... e l'ultima X piomba nella casella di mezzo, proprio su di lui. "TRIS!": un fulmine di neon
-- taglia la fila delle tre X e lo sbalza via, mentre gli O si accasciano delusi: "UFFA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local BLUE = Color3.fromRGB(50, 110, 230)
	local NEON = Color3.fromRGB(255, 255, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cX = item.colors[1] or RED
			local cO = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, NEON)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3
				local CELL = 3.2
				local base = S.face(P + UP * 0.12, d)
				-- griglia: due righe lungo d e due di traverso, crescono dal centro
				local lines = {}
				for i = 1, 4 do
					lines[i] = S.part({ size = Vector3.new(0.3, 0.12, 0.1), color = c, neon = true, life = L })
				end
				S.anim(0.3, function(a)
					local len = CELL * 3 * a
					for i = 1, 2 do
						local off = (i == 1) and -CELL / 2 or CELL / 2
						lines[i].Size = Vector3.new(0.3, 0.12, math.max(0.1, len))
						lines[i].CFrame = base * CFrame.new(off, 0, 0)
						lines[i + 2].Size = Vector3.new(math.max(0.1, len), 0.12, 0.3)
						lines[i + 2].CFrame = base * CFrame.new(0, 0, off)
					end
				end)
				S.warn(P, CELL * 1.5, 1.6, c)
				local Os = {}
				local function drop(q, r, isX)
					local at = S.face(P + UP * 1.7, -d) * CFrame.new(q * CELL, 0, r * CELL)
					local parts, offs = {}, {}
					if isX then
						for s = -1, 1, 2 do
							parts[#parts + 1] = S.part({ size = Vector3.new(0.55, 2.8, 0.55), color = cX, life = L - 0.6 })
							offs[#offs + 1] = CFrame.Angles(0, 0, s * math.pi / 4)
						end
					else
						for j = 1, 6 do
							local a = j * math.pi / 3
							parts[#parts + 1] = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = cO, life = L - 0.6 })
							offs[#offs + 1] = CFrame.new(math.cos(a) * 1.05, math.sin(a) * 1.05, 0)
						end
						Os[#Os + 1] = { parts = parts, offs = offs, at = at }
					end
					S.anim(0.18, function(a)
						for j = 1, #parts do
							parts[j].CFrame = at * CFrame.new(0, 10 * (1 - a), 0) * offs[j]
						end
					end)
					S.show("label", at.Position + UP * 2.5, { tx = isX and "X" or "O", c = isX and cX or cO, size = 0.6 })
				end
				-- la partita: q di traverso, r lungo d (dal tuo punto di vista)
				local moves = { { -1, 0, true }, { 1, -1, false }, { 1, 0, true }, { -1, 1, false } }
				for i = 1, 4 do
					G.after(0.35 + (i - 1) * 0.28, function()
						if S.alive(rec) and u.alive then
							drop(moves[i][1], moves[i][2], moves[i][3])
						end
					end, "tris mossa")
				end
				G.after(1.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					drop(0, 0, true)
					S.hit(u, P, CELL * 0.9, 3 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					S.warn(P, CELL * 1.5, 0.55, cX)
				end, "tris centro")
				G.after(2.15, function()
					for i = 1, 4 do
						S.fade(lines[i], 0.4)
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					local sideCF = S.face(P + UP * 1.7, -d)
					local slash = S.part({ size = Vector3.new(0.1, 0.5, 0.5), color = c, neon = true, life = 0.8 })
					S.anim(0.15, function(a)
						local len = CELL * 3.6 * a
						slash.Size = Vector3.new(math.max(0.1, len), 0.5, 0.5)
						slash.CFrame = sideCF * CFrame.new(-CELL * 1.8 + len / 2, 0, 0) * CFrame.Angles(0, 0, 0.12)
					end, function()
						S.fade(slash, 0.4)
					end)
					S.show("label", P + UP * 7, { tx = "TRIS!", c = cX, size = 1.5 })
					S.show("bolt", P + UP * 2, { c = c })
					S.hit(u, P, CELL * 1.2, 7 * k, { knock = 20, up = 14, fx = item.fx, bag = rec })
					-- gli O si accasciano delusi
					for i = 1, #Os do
						local o = Os[i]
						S.say(o.at.Position + UP * 2, "UFFA!", cO, 0.5)
						S.anim(0.35, function(a)
							for j = 1, #o.parts do
								if o.parts[j].Parent then
									o.parts[j].CFrame = o.at * CFrame.new(0, -1.3 * a, 0) * CFrame.Angles(-1.5 * a, 0, 0) * o.offs[j]
								end
							end
						end)
					end
				end, "tris tris")
			end, "tris")
		end,
	}
end
