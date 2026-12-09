-- PUZZLE (stella F, costruzione): le tessere piovono dal cielo una alla volta e si incastrano davanti a te
-- ("clic... clic...") in un muro tre per tre, ma al centro c'e' un buco: "MANCA UN PEZZO!". Il pezzo
-- mancante e' proprio sotto i piedi del nemico: si illumina a terra (l'avviso), poi schizza su e lo
-- lancia in aria, vola nel buco e si incastra con un "CLIC!". Muro finito: "COMPLETO!" e coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(90, 180, 240)
	local YELLOW = Color3.fromRGB(250, 210, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, YELLOW)
			dir = S.dir(u, rec.ps.aim)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local wall = S.front(u, 7, rec.ps.aim)
			local T = 2.2
			local tiles = {}
			local function slot(i)
				local col = (i - 1) % 3 - 1
				local row = math.floor((i - 1) / 3)
				return S.face(wall + side * col * T + UP * (row * T + T / 2), dir)
			end
			local function tile(i)
				local col = item.colors[(i % 2) + 1] or ((i % 2 == 0) and BLUE or YELLOW)
				local p = S.part({ size = Vector3.new(T - 0.1, T - 0.1, 0.5), color = col, life = 5 })
				local tab = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.5), color = col, life = 5 })
				return { p = p, tab = tab }
			end
			local function put(t, cf)
				t.p.CFrame = cf
				t.tab.CFrame = cf * CFrame.new(T / 2, 0, 0)
			end
			-- otto tessere piovono e si incastrano, la quinta (il centro) manca
			local order = { 1, 3, 2, 4, 6, 7, 9, 8 }
			for j = 1, #order do
				local i = order[j]
				S.seq({ { (j - 1) * 0.12, function()
					if not S.alive(rec) then
						return
					end
					local t = tile(i)
					tiles[#tiles + 1] = t
					local goal = slot(i)
					S.anim(0.3, function(a)
						put(t, goal + UP * (1 - S.ease.out(a)) * 14)
					end, function()
						if j % 3 == 0 then
							S.show("label", goal.Position + dir * -0.6, { tx = "clic", c = WHITE, size = 0.4 })
						end
					end)
				end } })
			end
			S.seq({
				{ 1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(slot(5).Position, "MANCA UN PEZZO!", c, 1)
					local e = S.enemy(u, 45)
					local lock = e and S.ground(G.pos(e)) or S.front(u, 16, rec.ps.aim)
					local t = tile(5)
					tiles[#tiles + 1] = t
					put(t, CFrame.new(lock + UP * 0.3) * CFrame.Angles(-math.pi / 2, 0, 0))
					t.p.Material = Enum.Material.Neon
					S.warn(lock, 3.5, 0.7, c)
					S.show("spot", lock, { c = c, r = 2, dur = 0.7 })
					S.seq({ { 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", lock + UP * 4, { tx = "TROVATO!", c = c })
						S.hit(u, lock, 3.5, 10 * k, { knock = 10, up = 55, fx = item.fx, bag = rec })
						local goal = slot(5)
						local from = lock + UP * 0.3
						S.anim(0.55, function(a)
							if t.p.Parent then
								local p = from:Lerp(goal.Position, a) + UP * (8 * 4 * a * (1 - a))
								put(t, CFrame.new(p) * (goal - goal.Position) * CFrame.Angles(0, 0, (1 - a) * math.pi * 4))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							t.p.Material = Enum.Material.SmoothPlastic
							put(t, goal)
							S.show("label", goal.Position + UP * 4, { tx = "CLIC! COMPLETO!", c = c })
							S.show("confetti", goal.Position + UP * 3, { c = BLUE, c2 = YELLOW, n = 18 })
							S.flash(goal.Position, c, 5)
							-- il muro vero (quello di sempre) prende il posto delle tessere
							S.base(u, item, { pos = wall }, rec.ps)
							G.after(0.4, function()
								for i = 1, #tiles do
									S.fade(tiles[i].p, 0.4)
									S.fade(tiles[i].tab, 0.4)
								end
							end, "puzzle fine")
						end)
					end } })
				end },
			})
		end,
	}
end
