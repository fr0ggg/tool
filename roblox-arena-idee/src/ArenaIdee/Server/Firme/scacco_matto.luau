-- SCACCO MATTO (stella O, strike): la corona gigante che schiaccia e stordisce cade come sempre. In piu'
-- attorno al nemico si stende la sua scacchiera 3x3 e arrivano TORRE, ALFIERE e REGINA: uno alla volta
-- tirano un raggio sulle caselle e le chiudono ("CHIUSA!", diventano rosse). Poi spunta un RE gigante che
-- vuole scappare: salta su una casella, "NO!", rimbalza indietro; su un'altra, "NO!"... Allora fa i
-- capricci, "UFFA!", pesta i piedi e salta a piedi uniti sulla casella di mezzo, addosso al nemico: "MATTO!".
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
				-- il re prova tutte le caselle, non puo' scappare e fa i capricci sulla casella di mezzo
				local K = sq(-1.6, 0) - side * 0.6
				local king = S.prop("toy", "chess_king", { Color3.fromRGB(240, 240, 230), cG }, 6)
				S.remove(king, 3.6)
				local base = CFrame.lookAt(Vector3.new(), d)
				local kp = K - UP * 6
				local tilt = 0
				local function put()
					if king.Parent then
						S.place(king, CFrame.new(kp) * CFrame.fromAxisAngle(d, tilt) * base)
					end
				end
				put()
				local function hop(to, t, hgt, done)
					local from = kp
					S.anim(t, function(a)
						kp = from:Lerp(to, a) + UP * (hgt * 4 * a * (1 - a))
						put()
					end, done)
				end
				G.after(1.05, function()
					if not (king.Parent and S.alive(rec)) then
						return
					end
					hop(K, 0.25, 1)
					S.say(king, "SCAPPO!", cG, 0.4)
				end, "scacco re")
				local tries = { sq(-1, 1), sq(-1, -1) }
				for n = 1, 2 do
					G.after(1.1 + n * 0.3, function()
						if not (king.Parent and S.alive(rec)) then
							return
						end
						local T = tries[n]
						hop(T, 0.14, 2, function()
							if not king.Parent then
								return
							end
							S.show("ring", T + UP * 0.3, { c = RED, r = 1.6, dur = 0.25 })
							S.say(king, "NO!", RED, 0.25)
							hop(K, 0.14, 1.5)
						end)
					end, "scacco prova")
				end
				G.after(2.0, function()
					if not (king.Parent and S.alive(rec)) then
						return
					end
					S.say(king, "UFFA!", cG, 0.6)
					S.warn(P, Q * 0.9, 0.75, RED)
					-- pesta i piedi dal nervoso
					S.anim(0.45, function(a)
						tilt = math.sin(a * 40) * 0.08
						kp = K + UP * math.abs(math.sin(a * 20)) * 0.4
						put()
					end, function()
						tilt = 0
						if not (king.Parent and S.alive(rec)) then
							return
						end
						hop(P, 0.3, 5, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("quake", { big = true, pos = P, r = Q * 1.2 })
							S.shake(P, 1.5)
							S.show("label", P + UP * 8, { tx = "MATTO!", c = cG, size = 1.4 })
							S.show("confetti", P + UP * 3, { c = cG, c2 = cB, n = 20 })
							S.hit(u, P, Q * 0.9, 9 * k, { knock = 25, up = 12, stun = 0.5, fx = item.fx, bag = rec })
							S.fade(king, 0.8)
							for t = 1, #tiles do
								S.fade(tiles[t].p, 0.6)
							end
						end)
					end)
				end, "scacco capriccio")
			end, "scacco_matto")
		end,
	}
end
