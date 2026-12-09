-- RING DI PUGILATO (stella S, build): il ring che chiude il nemico arriva come sempre. In piu' attorno a lui
-- spuntano i quattro paletti di un secondo ring e dal cielo scende, appeso al suo filo, il MICROFONO dello
-- speaker. "PROVA... PROVA...", si accende il riflettore, poi la presentazione: "SIGNORE E SIGNORI...
-- NELL'ANGOLO ROSSOOOO!": la vocale lunghissima esce a onde che lo spingono avanti e indietro (il cerchio e'
-- l'avviso). Alla fine il microfono si gira verso la campana: "DING! DING!", e il colpo d'inizio lo fa volare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POST = Color3.fromRGB(230, 230, 235)
	local RED = Color3.fromRGB(220, 50, 50)
	local BLUE = Color3.fromRGB(50, 90, 220)
	local GOLD = Color3.fromRGB(240, 200, 70)
	local DARK = Color3.fromRGB(40, 40, 45)
	local R = 5
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or BLUE
			local cB = item.colors[2] or RED
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local corner = { P + d * R - sd * R, P + d * R + sd * R, P - d * R + sd * R, P - d * R - sd * R }
				local posts, ropes = {}, {}
				for i = 1, 4 do
					posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.5, 0.5), color = (i % 2 == 0) and cA or cB, mat = "Metal", life = L })
					local a, b = corner[i] + UP * 2.6, corner[i % 4 + 1] + UP * 2.6
					ropes[i] = S.part({ size = Vector3.new(0.25, 0.25, (b - a).Magnitude), color = POST, transp = 1, cf = CFrame.lookAt((a + b) / 2, b), life = L })
				end
				-- il microfono: filo dal cielo, impugnatura e testina
				local wire = S.part({ size = Vector3.new(0.12, 1, 0.12), color = DARK, life = L })
				local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.45, 0.45), color = DARK, mat = "Metal", life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = Color3.fromRGB(170, 170, 180), mat = "Metal", life = L })
				local st = { rise = -4, y = 22, sw = 0, turn = 0 }
				S.loop(function(dt, t)
					if not head.Parent then
						return false
					end
					for i = 1, 4 do
						posts[i].CFrame = CFrame.new(corner[i] + UP * (2 + st.rise)) * VERT
					end
					local top = P + UP * 30
					local m = P + UP * st.y + sd * math.sin(t * 3) * st.sw
					wire.Size = Vector3.new(0.12, math.max(0.2, (top - m).Magnitude), 0.12)
					wire.CFrame = CFrame.lookAt((top + m) / 2, m) * CFrame.Angles(math.pi / 2, 0, 0)
					local cf = CFrame.new(m) * CFrame.Angles(st.turn, 0, 0)
					grip.CFrame = cf * CFrame.new(0, -0.8, 0) * VERT
					head.CFrame = cf * CFrame.new(0, -1.8, 0)
					return true
				end, L)
				S.anim(0.3, function(a)
					st.rise = -4 * (1 - S.ease.back(a))
				end, function()
					for i = 1, 4 do
						ropes[i].Transparency = 0
					end
				end)
				S.anim(0.5, function(a)
					st.y = 22 - 15 * S.ease.out(a)
					st.sw = 1.2 * a
				end)
				S.show("spot", P + UP * 0.2, { c = GOLD, r = 4, dur = 2.6 })
				local function wave(dmg, word, knock)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8.5, { tx = word, c = cB, size = 0.9 })
					S.show("ring", P + UP * 1.5, { c = cB, r = R, dur = 0.35 })
					S.hit(u, P, R - 0.5, dmg, { knock = knock, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.5, function()
						S.say(head, "PROVA... PROVA...", POST, 0.6)
						S.warn(P, R - 0.5, 1.0, c)
					end },
					{ 1.0, function()
						S.say(head, "SIGNORE E SIGNORI...", GOLD, 0.5)
						S.warn(P, R - 0.5, 1.3, c)
					end },
					{ 1.5, function()
						S.say(head, "NELL'ANGOLO ROSSOOOO!", cB, 0.9)
						wave(3 * k, "OOOO", 8)
					end },
					{ 1.8, function()
						wave(3 * k, "OOOOO", 8)
					end },
					{ 2.05, function()
						wave(3 * k, "OOOOOO!", 10)
						S.anim(0.3, function(a)
							st.turn = math.pi * S.ease.out(a)
						end)
						S.warn(P, 3.5, 0.6, GOLD)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "DING! DING!", c = GOLD, size = 1.4 })
						S.show("sparkle", P + UP * 3, { c = GOLD, n = 10 })
						S.shake(P, 0.6)
						S.hit(u, P, 3.5, 8 * k, { knock = 18, up = 20, fx = item.fx, bag = rec })
					end },
					{ 2.95, function()
						S.anim(0.4, function(a)
							st.y = 7 + 20 * a * a
							st.rise = -4 * a
						end)
						for i = 1, 4 do
							S.fade(ropes[i], 0.3)
						end
					end },
				})
			end, "ring")
		end,
	}
end
