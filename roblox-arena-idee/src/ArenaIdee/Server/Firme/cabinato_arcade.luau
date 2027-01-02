-- CABINATO ARCADE (stella I, sradica): strappi il cabinato dal pavimento e lo scagli ad arco sul nemico
-- ("CRASH!"). Atterra in piedi e sullo schermo parte un GIOCO DI BALLO: "BALLA!". Attorno al nemico si
-- accendono quattro mattonelle colorate con le frecce, una alla volta a ritmo di musica (ogni mattonella si
-- illumina prima di battere: e' l'avviso), "BEN FATTO!"... e l'ultima, quella proprio sotto di lui, fa il
-- botto finale: "FEVER!", con le note che schizzano dappertutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TILE = { Color3.fromRGB(255, 80, 200), Color3.fromRGB(80, 230, 255), Color3.fromRGB(255, 230, 70), Color3.fromRGB(120, 255, 120) }
	local BTN = Color3.fromRGB(255, 70, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			local body = item.colors[1] or Color3.fromRGB(25, 25, 35)
			local neon = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(60, 160, 255))
			local fwd = dir or S.dir(u, rec.ps.aim)
			-- il cabinato: pezzi con la loro posizione rispetto alla base (davanti = -Z)
			local spec = {
				{ Vector3.new(3.6, 6.5, 3), Vector3.new(0, 3.25, 0), body },
				{ Vector3.new(3, 2.4, 0.2), Vector3.new(0, 4.7, -1.55), neon, true },
				{ Vector3.new(3.6, 0.9, 0.4), Vector3.new(0, 6.2, -1.4), neon, true },
				{ Vector3.new(3.6, 0.5, 1.4), Vector3.new(0, 3.1, -2), body },
				{ Vector3.new(0.2, 0.8, 0.2), Vector3.new(-0.8, 3.7, -2.1), Color3.new(0.1, 0.1, 0.1) },
				{ Vector3.new(0.6, 0.6, 0.6), Vector3.new(-0.8, 4.1, -2.1), BTN, false, "Ball" },
				{ Vector3.new(0.45, 0.45, 0.45), Vector3.new(0.5, 3.4, -2.1), neon, true, "Ball" },
				{ Vector3.new(0.45, 0.45, 0.45), Vector3.new(1.2, 3.4, -2.1), BTN, true, "Ball" },
			}
			local parts = {}
			for i = 1, #spec do
				local p = spec[i]
				parts[i] = S.part({ size = p[1] * s, color = p[3], neon = p[4], shape = p[5], life = 4.2 })
			end
			local function put(cf)
				for i = 1, #spec do
					if parts[i].Parent then
						parts[i].CFrame = cf * CFrame.new(spec[i][2] * s)
					end
				end
			end
			local A = S.ground(G.pos(u) + fwd * 5)
			S.fx("uproot", { pos = A, r = 4 })
			S.say(u.model, "STRAPPO!", neon, 0.6)
			S.anim(0.3, function(a)
				put(S.face(A + UP * (3 * S.ease.out(a) - 3), -fwd))
			end)
			local st = {}
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					local d = G.flatDir(G.pos(u), T)
					if d.Magnitude < 0.5 then
						d = fwd
					end
					local L = S.ground(T + d * 4.5)
					st.T, st.d, st.L = T, d, L
					S.warn(L, 5.5, 0.8, neon)
					local from = A
					S.anim(0.8, function(a)
						local p = from:Lerp(L, a) + UP * (14 * 4 * a * (1 - a))
						put(S.face(p + UP * 3.2 * s, -d) * CFrame.Angles(a * math.pi * 2, 0, 0) * CFrame.new(0, -3.2 * s, 0))
					end)
				end },
				{ 1.1, function()
					if not (st.L and S.alive(rec) and u.alive) then
						return
					end
					st.base = S.face(st.L, -st.d)
					put(st.base)
					S.fx("quake", { pos = st.L, r = 6 })
					S.show("label", st.L + UP * 9, { tx = "CRASH!", c = neon, size = 1.2 })
					S.hit(u, st.L, 5.5, 5 * k, { knock = 5, stun = 0.3, fx = item.fx, bag = rec })
				end },
				-- il gioco di ballo: mattonelle con le frecce attorno al nemico
				{ 1.35, function()
					if not (st.T and S.alive(rec) and u.alive) then
						return
					end
					local T, d = st.T, st.d
					local sd = Vector3.new(-d.Z, 0, d.X)
					S.show("label", st.L + UP * 8, { tx = "BALLA!", c = TILE[1], size = 1 })
					S.show("glitch", parts[2], { c = neon, c2 = TILE[2] })
					local spots = { T - sd * 2.6, T + sd * 2.6, T + d * 2.6, T }
					local words = { "<<", ">>", "^^", "FEVER!" }
					st.tiles = {}
					for j = 1, 4 do
						local big = (j == 4)
						local tile = S.part({ size = Vector3.new(big and 3.4 or 2.6, 0.15, big and 3.4 or 2.6), color = TILE[(j - 1) % 4 + 1], neon = true, transp = 0.75, life = 2.6, cf = S.face(spots[j] + UP * 0.1, d) })
						st.tiles[j] = tile
						local at = 0.1 + (j - 1) * 0.36 + (big and 0.1 or 0)
						G.after(at, function()
							if not (S.alive(rec) and u.alive and tile.Parent) then
								return
							end
							tile.Transparency = 0.35
							S.show("label", spots[j] + UP * 3, { tx = words[j], c = tile.Color, size = big and 0.9 or 0.7 })
							S.warn(spots[j], big and 3.4 or 2.6, 0.6, tile.Color)
						end, "cabinato luce")
						G.after(at + 0.62, function()
							if not (S.alive(rec) and u.alive and tile.Parent) then
								return
							end
							tile.Transparency = 0
							S.show("ring", spots[j] + UP * 0.3, { c = tile.Color, r = big and 3.4 or 2.6, dur = 0.3 })
							if big then
								S.show("label", spots[j] + UP * 6, { tx = "FEVER!", c = neon, size = 1.4 })
								S.show("glyphs", spots[j] + UP * 2, { tx = "♪♫", c = TILE[2], n = 10, mode = "burst", dur = 0.6 })
								S.hit(u, spots[j], 3.4, 9 * k, { knock = 20, up = 14, stun = 0.4, fx = item.fx, bag = rec })
							else
								S.show("label", spots[j] + UP * 4, { tx = "BEN FATTO!", c = tile.Color, size = 0.6 })
								S.hit(u, spots[j], 2.6, 2.5 * k, { knock = 4, fx = item.fx, bag = rec })
							end
							S.fade(tile, 0.3)
						end, "cabinato passo")
					end
				end },
				{ 3.6, function()
					for i = 1, #parts do
						S.fade(parts[i], 0.5)
					end
				end },
			})
		end,
	}
end
