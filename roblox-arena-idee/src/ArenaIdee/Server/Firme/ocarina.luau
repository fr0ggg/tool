-- OCARINA (stella I, strike): l'acqua che zampilla sotto i nemici resta. In piu' sopra di te galleggia una
-- grossa ocarina di terracotta a forma di uovo: i suoi quattro buchi si accendono uno alla volta e suona
-- "TU... TI... TO..." e a ogni nota uno zampillo esce dal cerchio acceso, sempre piu' vicino al nemico.
-- Sull'ultima, "TAAA!", l'ocarina si tuffa nel terreno sotto di lui e risale in cima a un getto d'acqua
-- altissimo che lo sbalza via: "FIUUUU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(190, 110, 70)
	local WATER = Color3.fromRGB(80, 180, 255)
	local WORDS = { "TU...", "TI...", "TO...", "TAAA!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, WATER)
			local clay = item.colors[1] or CLAY
			local egg = S.part({ shape = "Ball", size = Vector3.new(2.4, 2, 3.2), color = clay, mat = "Slate", life = 3.6 })
			local beak = S.part({ size = Vector3.new(0.7, 0.5, 1.2), color = clay, mat = "Slate", life = 3.6 })
			local holes = {}
			for i = 1, 4 do
				holes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = Color3.fromRGB(60, 35, 25), life = 3.6 })
			end
			local st = { pos = G.pos(u) + UP * 6, d = dir, roll = 0 }
			S.loop(function(dt, t)
				if not egg.Parent then
					return false
				end
				local cf = S.face(st.pos + UP * math.sin(t * 5) * 0.25, st.d) * CFrame.Angles(st.roll, 0, 0)
				egg.CFrame = cf
				beak.CFrame = cf * CFrame.new(0, 0.2, 1.7)
				for i = 1, 4 do
					holes[i].CFrame = cf * CFrame.new((i % 2 == 1) and -0.45 or 0.45, 0.95, -1.1 + math.floor((i - 1) / 2) * 0.9)
				end
				return t < 3.5
			end, 3.6)
			local P, Q = nil, {}
			local function note(i)
				if not (P and S.alive(rec) and u.alive) then
					return
				end
				holes[i].Color = c
				holes[i].Material = Enum.Material.Neon
				S.say(egg, WORDS[i], c, 0.4)
				S.show("glyphs", egg, { tx = "♪", c = c, n = 2, mode = "rise", dur = 0.5 })
				if i < 4 then
					S.warn(Q[i], 3, 0.6, c)
					G.after(0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("geyser", { c = c, pos = Q[i], r = 3 })
						S.hit(u, Q[i], 3, 3 * k, { knock = 4, up = 14, fx = item.fx, bag = rec })
					end)
				end
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or S.front(u, 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.d = d
					local sd = Vector3.new(-d.Z, 0, d.X)
					Q[1] = S.ground(P - d * 4 + sd * 3)
					Q[2] = S.ground(P - d * 1.5 - sd * 2.5)
					Q[3] = S.ground(P + sd * 1.2)
					note(1)
				end },
				{ 0.6, function() note(2) end },
				{ 0.95, function() note(3) end },
				-- TAAA!: tuffo nel terreno sotto il nemico
				{ 1.3, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					note(4)
					S.warn(P, 5, 1.1, c)
					local from = st.pos
					S.anim(0.5, function(a)
						st.pos = from:Lerp(P - UP * 2, a) + UP * (5 * 4 * a * (1 - a))
						st.roll = a * 1.2
					end, function()
						S.fx("crater", { pos = P, r = 2 })
					end)
				end },
				{ 2.4, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 9, { tx = "FIUUUU!", c = c, size = 1.4 })
					S.fx("geyser", { c = c, pos = P, r = 5 })
					S.hit(u, P, 5, 9 * k, { knock = 12, up = 38, fx = item.fx, bag = rec })
					local jet = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = c, transp = 0.35, mat = "Glass", life = 1.2 })
					S.anim(0.6, function(a)
						local h = 1 + a * 13
						st.pos = P + UP * (h + 1)
						st.roll = 1.2 - a * 1.2
						jet.Size = Vector3.new(h, 3 - a, 3 - a)
						jet.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end, function()
						S.fade(jet, 0.4)
						S.fade(egg, 0.5)
						S.fade(beak, 0.5)
						for i = 1, 4 do
							S.fade(holes[i], 0.5)
						end
					end)
				end },
			})
		end,
	}
end
