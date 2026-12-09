-- LANCIATORTE (stella I, build): la torretta che spara torte resta. In piu' attorno al nemico spunta dal
-- terreno una SAGOMA DA LUNAPARK di legno dipinto, con un buco tondo proprio dove c'e' la sua faccia:
-- "TIRO ALLA SAGOMA!" (il cerchio e' l'avviso). La torretta prende la mira: la prima torta si spiaccica sul
-- legno, "SPLOF!", la seconda pure e la sagoma traballa... la terza passa dritta nel buco: "SPLAT!", e il
-- nemico resta impiastrato di panna, appiccicato e senza vedere niente per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local CREAM = Color3.fromRGB(255, 250, 235)
	local CRUST = Color3.fromRGB(215, 160, 90)
	local BOARD = Color3.fromRGB(110, 190, 230)
	local PAINT = Color3.fromRGB(255, 215, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local J = S.ground(G.pos(u) + u.root.CFrame.LookVector * 3)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local pink = item.colors[1] or PINK
			local cream = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, pink)
			local T = J + UP * 4
			G.after(0.35, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (J + (dir or S.dir(u)) * 15))
				local d = G.flatDir(J, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				-- la sagoma: quattro pezzi attorno al buco (all'altezza della faccia)
				local HY = 4.2
				local face = CFrame.lookAt(P - d * 0.8, P - d * 2)
				local parts = {
					{ Vector3.new(2.2, 6.5, 0.3), Vector3.new(-1.9, 3.25, 0), BOARD },
					{ Vector3.new(2.2, 6.5, 0.3), Vector3.new(1.9, 3.25, 0), BOARD },
					{ Vector3.new(1.6, 2.3, 0.3), Vector3.new(0, 6.5 - 1.15, 0), BOARD },
					{ Vector3.new(1.6, HY - 0.8, 0.3), Vector3.new(0, (HY - 0.8) / 2, 0), BOARD },
					-- il "disegno": un costume a pois e due braccia
					{ Vector3.new(3.2, 2.2, 0.1), Vector3.new(0, 2, -0.2), PAINT },
					{ Vector3.new(0.7, 2.4, 0.1), Vector3.new(-2.2, 2.6, -0.2), pink },
					{ Vector3.new(0.7, 2.4, 0.1), Vector3.new(2.2, 2.6, -0.2), pink },
				}
				local board = {}
				local st = { rise = 0, wob = 0 }
				for i = 1, #parts do
					board[i] = S.part({ size = parts[i][1], color = parts[i][3], life = 3.6 })
				end
				S.loop(function(dt, t)
					if not board[1].Parent then
						return false
					end
					local cf = face * CFrame.new(0, -7 * (1 - st.rise), 0) * CFrame.Angles(math.sin(t * 40) * 0.05 * st.wob, 0, 0)
					for i = 1, #parts do
						board[i].CFrame = cf * CFrame.new(parts[i][2])
					end
					return S.alive(rec)
				end, 3.6)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(P + UP * 8.5, "TIRO ALLA SAGOMA!", pink, 0.9)
				S.warn(P, 3.5, 1.9, c)
				local function pie(t0, to, done)
					S.seq({ { t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local crust = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.8, 1.8), color = CRUST, life = 1.2 })
						local top = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.6, 1.6), color = cream, life = 1.2 })
						S.fly(crust, T, to, 0.45, 4)
						S.fly(top, T + UP * 0.4, to, 0.45, 4, function()
							S.remove(crust)
							S.remove(top)
							done(to)
						end)
						S.spin(crust, 1, 0.45)
					end } })
				end
				local function miss(to)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", to + UP * 1.5, { tx = "SPLOF!", c = cream, size = 0.8 })
					local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.4, 0.3), color = cream, life = 1.2 })
					blob.CFrame = CFrame.lookAt(to, to - d)
					st.wob = 1
					S.anim(0.4, function(a)
						st.wob = 1 - a
					end)
					S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				end
				pie(0.6, (face * CFrame.new(-1.6, 5.2, -0.4)).Position, miss)
				pie(1.1, (face * CFrame.new(1.7, 2.4, -0.4)).Position, miss)
				S.seq({ { 1.4, function()
					if S.alive(rec) and u.alive then
						S.warn(P, 3.5, 0.65, cream)
					end
				end } })
				pie(1.6, P + UP * HY, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLAT!", c = cream, size = 1.4 })
					S.show("props", P + UP * HY, { mode = "ball", c = cream, c2 = pink, n = 14 })
					S.fx("poof", { c = cream, pos = P + UP * HY, r = 3 })
					local _, list = S.hit(u, P, 3.5, 10 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.4, 1, u)
						S.show("flash", list[i].u, { c = cream, r = 4, dur = 0.8 })
					end
				end)
				S.seq({ { 2.8, function()
					S.anim(0.4, function(a)
						st.rise = 1 - a
					end)
				end } })
			end, "lanciatorte")
		end,
	}
end
