-- SCACCO MATTO (stella O, strike): la corona gigante che schiaccia e stordisce cade come sempre. In piu'
-- attorno al nemico si stende la sua scacchiera 3x3 e arrivano TORRE, ALFIERE e REGINA: uno alla volta
-- tirano un raggio sulle caselle e le chiudono ("CHIUSA!", diventano rosse). Quando non resta nessuna via
-- di fuga accanto a lui spunta un RE gigante che trema, "NO... NO...", e poi si arrende alla vecchia
-- maniera: cade lungo disteso, "TOC!", proprio sulla casella di mezzo. "MATTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 55, 55)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local Q = 3

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(35, 35, 40)
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local function sq(i, j)
					return S.ground(P + side * (i * Q) + d * (j * Q))
				end
				local tiles = {}
				for i = -1, 1 do
					for j = -1, 1 do
						tiles[#tiles + 1] = { p = S.part({ size = Vector3.new(Q - 0.15, 0.2, Q - 0.15), cf = S.face(sq(i, j) + UP * 0.1, d),
							color = ((i + j) % 2 == 0) and cB or Color3.fromRGB(235, 230, 215), life = 3.6 }), i = i, j = j }
					end
				end
				-- tre pezzi, tre linee: riga, diagonale, colonna
				local pieces = {
					{ "chess_rook", sq(-3, 0), function(i, j) return j == 0 end, "TORRE" },
					{ "chess_bishop", sq(3, 3), function(i, j) return i == j or i == -j end, "ALFIERE" },
					{ "chess_queen", sq(0, -3), function(i, j) return i == 0 or (i ~= 0 and j ~= 0) end, "REGINA" },
				}
				for n = 1, 3 do
					local pc = pieces[n]
					local m = S.prop("toy", pc[1], { cB, cG }, 3)
					S.remove(m, 3.4)
					S.fly(m, pc[2] + UP * 10, pc[2], 0.3)
					G.after(0.35 + (n - 1) * 0.35, function()
						if not (m.Parent and S.alive(rec)) then
							return
						end
						S.say(m, pc[4] .. ": CHIUSA!", RED, 0.5)
						S.fx("line", { c = RED, from = pc[2] + UP * 2, to = P + UP * 0.4, w = 0.5 })
						for t = 1, #tiles do
							local tl = tiles[t]
							if pc[3](tl.i, tl.j) and tl.p.Parent then
								tl.p.Material = Enum.Material.Neon
								tl.p.Color = RED
							end
						end
					end, "scacco chiudi")
					G.after(3.0, function()
						if m.Parent then
							S.fade(m, 0.4)
						end
					end, "scacco via")
				end
				-- il re si arrende: cade sulla casella di mezzo
				local K = sq(-1.4, 0) - side * 0.4
				local king = S.prop("toy", "chess_king", { Color3.fromRGB(240, 240, 230), cG }, 6)
				S.remove(king, 3.6)
				local base = CFrame.lookAt(Vector3.new(), d)
				S.place(king, CFrame.new(K - UP * 6) * base)
				G.after(1.05, function()
					if not (king.Parent and S.alive(rec)) then
						return
					end
					S.anim(0.25, function(a)
						S.place(king, CFrame.new(K - UP * 6 * (1 - S.ease.back(a))) * base)
					end)
					S.say(king, "NO... NO...", cG, 0.7)
					S.warn(P, Q * 0.9, 0.75, RED)
					S.anim(0.6, function(a)
						if king.Parent then
							S.place(king, CFrame.new(K) * CFrame.fromAxisAngle(d, math.sin(a * 30) * 0.06) * base)
						end
					end)
				end, "scacco re")
				G.after(1.85, function()
					if not (king.Parent and S.alive(rec)) then
						return
					end
					S.anim(0.3, function(a)
						if king.Parent then
							S.place(king, CFrame.new(K) * CFrame.fromAxisAngle(d, (math.pi / 2) * a * a) * base)
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = P, r = 3 })
						S.shake(P, 1.5)
						S.show("label", P + UP * 6, { tx = "MATTO!", c = cG, size = 1.4 })
						S.show("confetti", P + UP * 3, { c = cG, c2 = cB, n = 20 })
						S.hit(u, P, Q * 0.9, 9 * k, { knock = 25, stun = 0.5, fx = item.fx, bag = rec })
						S.fade(king, 0.8)
						for t = 1, #tiles do
							S.fade(tiles[t].p, 0.6)
						end
					end)
				end, "scacco cade")
			end, "scacco_matto")
		end,
	}
end
