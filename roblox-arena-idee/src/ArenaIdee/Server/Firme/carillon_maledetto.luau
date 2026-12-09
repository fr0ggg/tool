-- CARILLON MALEDETTO (stella L, build): la musichetta che fa addormentare resta. In piu' accanto al
-- nemico si posa un secondo carillon: il coperchio si apre e ne esce un fantasmino in pigiama che canta
-- "NINNA... NANNA..." e si addormenta da solo. Poi RUSSA: "RONF..." fa un respirone, si gonfia come un
-- pallone e risucchia le Z (il cono a terra e' l'avviso), e "PFIUUU!" soffia fuori tutto addosso al
-- nemico. Il secondo russare e' ancora piu' forte; alla fine torna a nanna nella scatola: "ZZZ...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GHOST = Color3.fromRGB(245, 248, 255)
	local BLACK = Color3.fromRGB(25, 25, 35)
	local CAP = Color3.fromRGB(120, 150, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(255, 200, 215)
			local cG = item.colors[2] or Color3.fromRGB(240, 200, 80)
			local c = G.fxColor(item.fx, Color3.fromRGB(170, 140, 255))
			local L = 4.7
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 10))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = S.ground(P - d * 7 + Vector3.new(-d.Z, 0, d.X) * 1.5)
				local ok, box = pcall(S.model, item, { height = 1.6 })
				if not ok or not box then
					box = S.part({ size = Vector3.new(2.4, 1.4, 1.6), color = cB, mat = "Wood" })
				end
				S.remove(box, L)
				S.place(box, S.face(B + UP * 0.8, d))
				S.fx("spawn", { c = cG, pos = B, r = 2 })
				-- il fantasmino in pigiama: testa, corpo, occhi chiusi, cuffietta
				local head = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = GHOST, mat = "SmoothPlastic", life = L })
				local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.8, 1.4), color = GHOST, life = L, transp = 0.1 })
				local eL = S.part({ size = Vector3.new(0.4, 0.08, 0.1), color = BLACK, life = L })
				local eR = S.part({ size = Vector3.new(0.4, 0.08, 0.1), color = BLACK, life = L })
				local cap = S.part({ shape = "Wedge", size = Vector3.new(1.2, 1.2, 1), color = CAP, life = L })
				local st = { rise = 0, puff = 0 }
				S.loop(function(dt, t)
					if not (S.alive(rec) and head.Parent) then
						return false
					end
					local sway = math.sin(t * 2.5) * 0.15
					local base = S.face(B + UP * (1 + st.rise * 2.2 + math.sin(t * 3) * 0.15), d) * CFrame.Angles(0, 0, sway)
					local s = 1 + st.puff * 0.9
					head.Size = Vector3.new(1.6, 1.6, 1.6) * s
					head.CFrame = base * CFrame.new(0, 1.2 + st.puff * 0.6, 0)
					body.CFrame = base
					eL.CFrame = head.CFrame * CFrame.new(-0.35 * s, 0.15 * s, -0.78 * s)
					eR.CFrame = head.CFrame * CFrame.new(0.35 * s, 0.15 * s, -0.78 * s)
					cap.CFrame = head.CFrame * CFrame.new(0, 0.85 * s, 0) * CFrame.Angles(0, math.pi / 2, 0.3)
					return true
				end, L)
				S.anim(0.5, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(head, "NINNA... NANNA...", cG, 1)
				S.show("glyphs", B + UP * 4, { tx = "♪♫", c = cG, n = 5 })
				local mid = B + d * 4
				local function snore(t0, word, range, dmg, opts, big)
					G.after(t0, function()
						if not (S.alive(rec) and head.Parent) then
							return
						end
						S.say(head, big and "RONF... RONFF..." or "RONF...", c, 0.8)
						S.warn(P, big and 4.5 or 3.5, 0.95, c)
						S.warn(mid, 3, 0.95, c)
						S.show("glyphs", P + UP * 3, { tx = "ZZZ", c = c, n = big and 8 or 5, mode = "spin", dur = 0.9 })
						S.anim(0.9, function(a)
							st.puff = S.ease.out(a) * (big and 1 or 0.6)
						end)
					end, "carillon ronf")
					G.after(t0 + 0.95, function()
						if not (S.alive(rec) and u.alive and head.Parent) then
							return
						end
						S.say(head, word, c, 0.7)
						S.anim(0.2, function(a)
							st.puff = (1 - a) * (big and 1 or 0.6)
						end)
						S.fx("cone", { c = c, dir = d, from = B + UP * 2.5, range = range })
						S.show("smoke", P + UP * 1.5, { c = GHOST, n = big and 10 or 6 })
						S.cone(u, B, d, range, 45, dmg * k, opts)
					end, "carillon pfiu")
				end
				snore(0.6, "PFIUUU!", 10, 5, { knock = 16, slow = 1, fx = item.fx, bag = rec }, false)
				snore(2.0, "PFIUUUUU!!", 12, 7, { knock = 24, up = 6, fx = item.fx, bag = rec }, true)
				G.after(3.7, function()
					if not head.Parent then
						return
					end
					S.say(head, "ZZZ...", cG, 0.8)
					S.anim(0.5, function(a)
						st.rise = 1 - a
					end, function()
						for _, p in ipairs({ head, body, eL, eR, cap }) do
							S.fade(p, 0.2)
						end
						if box.Parent then
							S.fx("poof", { c = cB, pos = B + UP, r = 2 })
							S.fade(box, 0.3)
						end
					end)
				end, "carillon nanna")
			end, "carillon maledetto")
		end,
	}
end
