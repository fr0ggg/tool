-- CASTELLO DI CARTE (stella H, sparo): davanti a te le carte si appoggiano una all'altra e formano un
-- castellino a due piani che traballa: "NON STARNUTIRE...". "ETCIU'!": crolla, e le carte scivolano a
-- terra in fila fino al nemico, distese come una strada (l'avviso). Poi "FLIP FLIP FLIP!": una alla volta
-- si alzano di taglio di scatto, un'onda che corre verso il nemico e lo taglia. In fondo tutte le carte
-- si radunano sopra di lui e piombano giu' insieme: "SCALA REALE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 240, 228)
	local RED = Color3.fromRGB(205, 30, 45)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life, rec.expires = 4, G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or RED)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local d = dir and Vector3.new(dir.X, 0, dir.Z) or Vector3.new()
			d = d.Magnitude > 0.01 and d.Unit or S.dir(u, nil)
			local A = S.ground(G.pos(u) + d * 4)
			local cards, pips, home = {}, {}, {}
			-- castellino: due "tende" sotto, una carta piatta, una tenda sopra (+ due di riserva in cima)
			local layout = {
				{ -1.1, 1, 0.35 }, { -1.1, 1, -0.35 }, { 1.1, 1, 0.35 }, { 1.1, 1, -0.35 },
				{ 0, 2.05, 0 }, { 0, 3.1, 0.35 }, { 0, 3.1, -0.35 }, { 0, 4.1, 0 },
			}
			for i = 1, N do
				local col = (i % 2 == 0) and BLACK or RED
				cards[i] = S.part({ size = Vector3.new(1.4, 2, 0.08) * sz, color = PAPER, life = 3.8 })
				pips[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.1) * sz, color = col, life = 3.8 })
				local L = layout[i]
				local flat = (i == 5 or i == 8)
				home[i] = S.face(A + UP * L[2] * sz, d) * CFrame.new(L[1] * sz, 0, 0)
					* (flat and CFrame.Angles(math.rad(90), 0, 0) or CFrame.Angles(L[3], 0, 0))
			end
			local function stick(i, cf)
				cards[i].CFrame = cf
				if pips[i].Parent then
					pips[i].CFrame = cf * CFrame.new(0, 0, -0.06) * CFrame.Angles(0, 0, math.rad(45))
				end
			end
			for i = 1, N do
				local from = home[i] + UP * 8
				G.after(i * 0.04, function()
					S.anim(0.2, function(a)
						if cards[i].Parent then
							stick(i, from:Lerp(home[i], S.ease.out(a)) * CFrame.Angles(0, 0, math.sin(a * 9) * 0.05))
						end
					end)
				end, "carte")
			end
			S.say(A + UP * 6, "NON STARNUTIRE...", c, 0.7)
			local P, len, dd
			local road = {}
			S.seq({
				-- crolla: la strada di carte fino al nemico
				{ 0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					P = S.ground(e and G.pos(e) or (A + d * 20))
					dd = G.flatDir(A, P)
					len = math.clamp((Vector3.new(P.X - A.X, 0, P.Z - A.Z)).Magnitude + 2, 8, 40)
					S.show("label", A + UP * 6, { tx = "ETCIU'!", c = PAPER, size = 1 })
					for i = 1, N do
						road[i] = S.face(S.ground(A + dd * (len * i / N)) + UP * 0.1, dd) * CFrame.Angles(math.rad(-90), 0, 0)
						local from = cards[i].CFrame
						S.anim(0.35, function(a)
							if cards[i].Parent then
								stick(i, from:Lerp(road[i], S.ease.out(a)))
							end
						end)
					end
					S.part({ size = Vector3.new(2.2 * sz, 0.08, len), color = c, neon = true, transp = 0.6, life = 1.4,
						cf = S.face(A + dd * (len / 2) + UP * 0.05, dd) })
				end },
				-- l'onda: le carte si alzano di taglio una dopo l'altra
				{ 1.4, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.say(A + UP * 4, "FLIP FLIP FLIP!", c, 0.8)
					local seen = {}
					for i = 1, N do
						G.after(i * 0.07, function()
							if not (S.alive(rec) and cards[i].Parent) then
								return
							end
							S.anim(0.1, function(a)
								stick(i, road[i] * CFrame.new(0, 0, -1 * sz * a) * CFrame.Angles(math.rad(90) * a, 0, 0))
							end)
							local p = road[i].Position
							S.sweep(u, p - dd * (len / N), p + UP, 1.8 * sz, 6 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
						end, "carte")
					end
					S.warn(P, 4, 0.9, c)
				end },
				-- tutte sopra di lui, poi giu'
				{ 2.1, function()
					if not (S.alive(rec) and P) then
						return
					end
					for i = 1, N do
						local a = i * math.pi * 2 / N
						local top = CFrame.new(P + UP * 7 + Vector3.new(math.cos(a), 0, math.sin(a)) * 3) * CFrame.Angles(0, -a, 0)
						local from = cards[i].CFrame
						S.anim(0.2, function(t)
							if cards[i].Parent then
								stick(i, from:Lerp(top, t))
							end
						end)
					end
				end },
				{ 2.4, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					for i = 1, N do
						local from = cards[i].CFrame
						local down = CFrame.new(P + UP * 0.8 + (from.Position - P - UP * 7) * 0.3) * CFrame.Angles(0, i, 0)
						S.anim(0.12, function(t)
							if cards[i].Parent then
								stick(i, from:Lerp(down, t))
							end
						end, function()
							S.fade(cards[i], 0.5)
							S.fade(pips[i], 0.5)
						end)
					end
					S.show("label", P + UP * 5, { tx = "SCALA REALE!", c = c, size = 1.3 })
					S.show("glyphs", P, { tx = "AKQJ", c = RED, c2 = BLACK, n = 10, mode = "burst", r = 5 })
					S.hit(u, P, 4, 6 * k, { knock = 25, up = 15, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
