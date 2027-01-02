-- ROBOT MINATORE (stella S, strike): il nemico che salta fuori dal pavimento resta. In piu' accanto a te
-- arriva il robottino minatore col caschetto e la lampada, e la punta sul nemico: "C'E' QUALCOSA!". Picchietta
-- tre volte col piccone, "TIC! TIC! TIC!", e a ogni colpo attorno al nemico salta fuori una gemma (rossa,
-- verde, blu, ognuna col suo cerchio) che lui SMISTA al volo nel cestino giusto. Poi la sorpresa: "GEMMA
-- GIGANTE!", un cristallone sbuca proprio sotto il nemico e lo sbalza in alto. "...NEL CESTINO NON CI STA."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 200, 40)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local LAMP = Color3.fromRGB(255, 245, 190)
	local GEMS = { Color3.fromRGB(240, 50, 70), Color3.fromRGB(60, 220, 110), Color3.fromRGB(70, 130, 255) }
	local NAMES = { "ROSSO QUI!", "VERDE QUI!", "BLU QUI!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, Color3.fromRGB(200, 140, 255))
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local R = S.ground(G.pos(u) - side * 4)
			local L = 4.2
			local f = S.face(R, dir)
			local body = S.part({ size = Vector3.new(2, 2.2, 1.4), color = cS, mat = "Metal", cf = f * CFrame.new(0, 1.5, 0), life = L })
			local helm = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cY, cf = f * CFrame.new(0, 3, 0), life = L })
			local lamp = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = LAMP, neon = true, cf = f * CFrame.new(0, 3.3, -0.8), life = L })
			local stick = S.part({ size = Vector3.new(0.25, 2.6, 0.25), color = Color3.fromRGB(140, 95, 50), mat = "Wood", life = L })
			local pick = S.part({ size = Vector3.new(2.2, 0.35, 0.35), color = cS, mat = "Metal", life = L })
			local baskets = {}
			for i = 1, 3 do
				baskets[i] = S.part({ size = Vector3.new(1.1, 0.7, 1.1), color = GEMS[i], mat = "Wood", transp = 0.2, cf = f * CFrame.new(1.8, 0.35, (i - 2) * 1.3), life = L })
			end
			local st = { sw = 0 }
			S.loop(function()
				if not body.Parent then
					return false
				end
				local cf = f * CFrame.new(-1.3, 2, -0.3) * CFrame.Angles(-1.2 * st.sw + 0.4, 0, 0)
				stick.CFrame = cf * CFrame.new(0, 1.2, 0)
				pick.CFrame = cf * CFrame.new(0, 2.5, 0)
				return true
			end, L)
			S.say(helm, "BIP! ACCENDO LA LAMPADA", LAMP, 0.7)
			local P, d
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or (R + dir * 16))
				d = G.flatDir(R, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local a = lamp.Position
				S.part({ size = Vector3.new(0.5, 0.5, (P - a).Magnitude), color = LAMP, neon = true, transp = 0.6, cf = CFrame.lookAt((a + P) / 2, P), life = 3.2 })
				S.show("spot", P, { c = LAMP, dur = 3 })
				S.say(helm, "C'E' QUALCOSA!", LAMP, 0.6)
			end, "minatore lampada")
			for i = 1, 3 do
				G.after(0.25 + i * 0.42, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local ang = i * math.pi * 2 / 3
					local G0 = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.8)
					S.warn(G0, 3, 0.55, GEMS[i])
					S.anim(0.2, function(a)
						st.sw = math.sin(a * math.pi)
					end)
					S.show("label", pick.Position + UP * 1.5, { tx = "TIC!", c = cS, size = 0.6 })
					G.after(0.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local g = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = GEMS[i], neon = true, life = 1.6 })
						S.fx("uproot", { pos = G0, r = 1.5 })
						S.hit(u, G0, 3, 2 * k, { knock = 2, up = 10, fx = item.fx, bag = rec })
						S.fly(g, G0 + UP, baskets[i].Position + UP * 0.5, 0.6, 7, function()
							S.say(baskets[i], NAMES[i], GEMS[i], 0.5)
							S.fade(g, 0.3)
						end, 2)
					end, "minatore gemma")
				end, "minatore tic")
			end
			S.seq({
				{ 1.95, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.say(helm, "E QUESTA?... GEMMA GIGANTE!", c, 0.8)
					S.warn(P, 4, 0.8, c)
					S.fx("quake", { pos = P, r = 4 })
				end },
				{ 2.75, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local cr = S.part({ size = Vector3.new(2.6, 0.2, 2.6), color = c, mat = "Glass", transp = 0.15, life = 1.6 })
					S.anim(0.2, function(a)
						local h = 0.2 + 6 * S.ease.out(a)
						cr.Size = Vector3.new(2.6, h, 2.6)
						cr.CFrame = CFrame.new(P + UP * (h / 2 - 0.5)) * CFrame.Angles(0, math.pi / 4, 0.15)
					end)
					S.show("label", P + UP * 8, { tx = "TUNK! GEMMA GIGANTE!", c = c, size = 1.2 })
					S.show("sparkle", P + UP * 4, { c = c, c2 = Color3.new(1, 1, 1), n = 14 })
					S.hit(u, P, 4, 9 * k, { knock = 8, up = 26, stun = 0.5, fx = item.fx, bag = rec })
					G.after(0.9, function()
						S.say(helm, "...NEL CESTINO NON CI STA.", cY, 0.8)
						S.fade(cr, 0.5)
					end, "minatore cestino")
				end },
				{ 3.8, function()
					for _, p in ipairs({ body, helm, lamp, stick, pick, baskets[1], baskets[2], baskets[3] }) do
						S.fade(p, 0.35)
					end
				end },
			})
		end,
	}
end
