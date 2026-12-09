-- SCACCHI (stella E, evocazione): sotto il nemico si apre una scacchiera 4x4 e tre pezzi ci cadono sopra.
-- A turno ognuno muove a scatti con la sua regola: la torre dritta (prima in riga, poi in colonna),
-- l'alfiere in diagonale, il cavallo salta. Prima di ogni mossa la casella d'arrivo (quella del nemico)
-- si accende di rosso ("TOCCA A ME!"); chi ci resta sopra viene "mangiato". Finale: "SCACCO MATTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 50, 50)
	local Q = 4

	local function sgn(x)
		if x > 0 then
			return 1
		elseif x < 0 then
			return -1
		end
		return 0
	end

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local light = cols[1] or Color3.fromRGB(240, 240, 235)
		local dark = cols[2] or Color3.fromRGB(40, 40, 45)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local e = S.enemy(u, 45)
		local T = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
		local O = T - side * Q - dir * Q
		local function sq(i, j)
			return S.ground(O + side * (i * Q) + dir * (j * Q))
		end
		local function cell(p)
			local rel = p - O
			return math.clamp(math.floor(rel:Dot(side) / Q + 0.5), 0, 3), math.clamp(math.floor(rel:Dot(dir) / Q + 0.5), 0, 3)
		end
		-- la scacchiera sale dal pavimento
		local tiles = {}
		for i = 0, 3 do
			for j = 0, 3 do
				tiles[#tiles + 1] = { S.part({ size = Vector3.new(Q, 0.25, Q), color = ((i + j) % 2 == 0) and dark or light, life = 5 }), sq(i, j) }
			end
		end
		S.anim(0.35, function(a)
			for n = 1, #tiles do
				tiles[n][1].CFrame = S.face(tiles[n][2] + UP * (-0.6 + 0.75 * S.ease.back(a)), dir)
			end
		end)
		S.say(T + UP * 4, "LA TUA MOSSA...", light, 0.8)
		local pieces = {
			{ name = "TORRE", var = "chess_rook", i = 3, j = 1, mode = "rook" },
			{ name = "ALFIERE", var = "chess_bishop", i = 3, j = 3, mode = "bishop" },
			{ name = "CAVALLO", var = "chess_knight", i = 0, j = 3, mode = "knight" },
		}
		for n = 1, 3 do
			local pc = pieces[n]
			pc.m = S.prop("toy", pc.var, { light, dark }, 3)
			S.remove(pc.m, 5)
			S.fly(pc.m, sq(pc.i, pc.j) + UP * 10, sq(pc.i, pc.j), 0.35)
		end
		local eaten = 0
		for n = 1, 3 do
			local pc = pieces[n]
			S.seq({ { 0.4 + (n - 1) * 1.0, function()
				if not (S.alive(rec) and u.alive and pc.m.Parent) then
					return
				end
				local tgt = S.enemy(u, 45)
				local ti, tj = cell(tgt and G.pos(tgt) or T)
				local dest = sq(ti, tj)
				local mark = S.part({ size = Vector3.new(Q - 0.3, 0.3, Q - 0.3), cf = S.face(dest + UP * 0.2, dir), color = RED, neon = true, transp = 0.3, life = 1.1 })
				S.warn(dest, Q * 0.6, 0.6, RED)
				S.say(pc.m, pc.name .. ": TOCCA A ME!", RED, 0.6)
				-- percorso secondo la regola del pezzo
				local path = { sq(pc.i, pc.j) }
				if pc.mode == "rook" then
					path[2] = sq(ti, pc.j)
				elseif pc.mode == "bishop" then
					local d = math.min(math.abs(ti - pc.i), math.abs(tj - pc.j))
					path[2] = sq(pc.i + sgn(ti - pc.i) * d, pc.j + sgn(tj - pc.j) * d)
				end
				path[#path + 1] = dest
				pc.i, pc.j = ti, tj
				S.seq({ { 0.6, function()
					if not pc.m.Parent then
						return
					end
					local legs = #path - 1
					S.anim(0.4, function(a)
						local s = math.min(legs - 0.001, a * legs)
						local seg = math.floor(s)
						local p = path[seg + 1]:Lerp(path[seg + 2], s - seg)
						local hop = pc.mode == "knight" and 6 * math.sin(a * math.pi) or 0
						S.place(pc.m, S.face(p + UP * hop, dir))
					end, function()
						S.remove(mark)
						if not S.alive(rec) then
							return
						end
						S.fx("thud", { pos = dest, r = 2.5 })
						if S.hit(u, dest, Q * 0.65, 7 * k, { knock = 25, stun = 0.3, fx = item.fx, bag = rec }) > 0 then
							eaten = eaten + 1
							S.show("label", dest + UP * 4, { tx = "MANGIATO!", c = RED })
						end
					end)
				end } })
			end } })
		end
		-- finale
		S.seq({ { 3.6, function()
			S.show("label", T + UP * 6, { tx = eaten >= 2 and "SCACCO MATTO!" or "PATTA!", c = light })
			for n = 1, 3 do
				local pc = pieces[n]
				if pc.m.Parent then
					S.spin(pc.m, 1, 0.4)
					S.fade(pc.m, 0.6)
				end
			end
			for n = 1, #tiles do
				S.fade(tiles[n][1], 0.6)
			end
		end } })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
