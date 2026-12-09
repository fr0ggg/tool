-- RADICE QUADRATA (stella M, trap): le radici che bloccano i nemici restano. In piu' sul nemico cala un enorme
-- simbolo di radice di gesso e lui finisce SOTTO la sbarra, come il numero da calcolare. Il simbolo fa i conti
-- ad alta voce: "RADICE DI 81 = 9!", "RADICE DI 9 = 3!", "RADICE DI 3 = 1,73..." e a ogni conto la sbarra
-- preme e il nemico si rimpicciolisce. Poi "RADICE DI -1 = ???": il simbolo va in tilt e scoppia, "IMPOSSIBILE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(240, 245, 255)
	local BLUE = Color3.fromRGB(70, 120, 230)
	local STEPS = { "RADICE DI 81 = 9!", "RADICE DI 9 = 3!", "RADICE DI 3 = 1,73..." }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or CHALK
			local c = G.fxColor(item.fx, item.colors[2] or BLUE)
			local L = 3.7
			local tick = S.part({ size = Vector3.new(0.7, 2.6, 0.7), color = cW, mat = "Slate", life = L })
			local slash = S.part({ size = Vector3.new(0.7, 8.6, 0.7), color = cW, mat = "Slate", life = L })
			local bar = S.part({ size = Vector3.new(0.7, 0.7, 7), color = cW, mat = "Slate", life = L })
			local st = { P = S.ground(spot), d = dir, y = 22, press = 0, shake = 0, gone = false }
			S.loop(function(dt, t)
				if st.gone or not bar.Parent then
					return false
				end
				local j = st.shake > 0 and Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * st.shake or Vector3.new()
				local base = S.face(st.P + UP * st.y + j, st.d)
				local h = 7 - st.press
				-- la sbarra copre il nemico; davanti scende la diagonale e il trattino
				bar.CFrame = base * CFrame.new(0, h, 0.5)
				slash.CFrame = base * CFrame.new(0, h / 2, -4.6) * CFrame.Angles(0.42, 0, 0)
				tick.CFrame = base * CFrame.new(0, 1.2, -7) * CFrame.Angles(-0.55, 0, 0)
				return true
			end, L)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				st.P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), st.P)
				if d.Magnitude > 0.1 then
					st.d = Vector3.new(-d.Z, 0, d.X)
				end
				S.warn(st.P, 4, 1.6, c)
				S.anim(0.35, function(a)
					st.y = 22 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = st.P, r = 3 })
					S.say(st.P + UP * 9, "SEI SOTTO RADICE!", cW, 0.6)
				end)
			end, "radice quadrata")
			for i = 1, 3 do
				G.after(0.55 + i * 0.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 9, { tx = STEPS[i], c = c, size = 1 })
					S.anim(0.15, function(a)
						st.press = i * 0.9 + math.sin(a * math.pi) * 0.8
					end)
					local _, list = S.hit(u, st.P, 4, 3 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = rec })
					for n = 1, #list do
						S.status(list[n].u, "shrink", 2.5)
					end
				end, "radice conto")
			end
			S.seq({
				{ 2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(st.P + UP * 10, "RADICE DI -1 = ???", c, 0.9)
					S.show("glyphs", st.P + UP * 5, { tx = "?!", c = c, n = 14, mode = "spin", dur = 1 })
					S.warn(st.P, 5.5, 0.7, c)
					st.shake = 0.6
					bar.Color = c
					slash.Color = c
				end },
				{ 3.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.gone = true
					S.show("label", st.P + UP * 8, { tx = "IMPOSSIBILE!", c = cW, size = 1.4 })
					local _, list = S.hit(u, st.P, 5.5, 9 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
					for n = 1, #list do
						S.status(list[n].u, "confuse", 2)
					end
					S.fx("poof", { c = cW, pos = st.P + UP * 3, r = 5 })
					local parts = { tick, slash, bar }
					for n = 1, 3 do
						local p = parts[n]
						if p.Parent then
							local to = p.Position + Vector3.new(math.random(-8, 8), 6, math.random(-8, 8))
							S.fly(p, p.Position, to, 0.5, 3)
							S.fade(p, 0.5)
						end
					end
				end },
			})
		end,
	}
end
