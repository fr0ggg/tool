-- SUSSIDIARIO (stella K, throw): il librone lanciato in testa resta. In piu' sotto il nemico atterra il
-- sussidiario aperto alla pagina di SCIENZE e dalle pagine spunta il vulcano di cartone dell'esperimento
-- di classe (il cerchio e' l'avviso). Trema e frizza, "FRIZZ... FRIZZ...", poi erutta una montagna di
-- schiuma colorata che lancia il nemico in aria: "SCHIUMA!". La schiuma resta per terra e appiccica i
-- piedi. "ESPERIMENTO RIUSCITO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(165, 120, 80)
	local LAVA = Color3.fromRGB(240, 80, 60)
	local FOAM = Color3.fromRGB(255, 240, 250)
	local PAGE = Color3.fromRGB(250, 245, 230)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(200, 50, 50)
			local cF = item.colors[2] or Color3.fromRGB(255, 220, 60)
			local c = G.fxColor(item.fx, cF)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local face = S.face(P, d)
				local L = 3.4
				-- il libro aperto per terra: copertina e due pagine
				local cover = S.part({ size = Vector3.new(9, 0.3, 6.2), color = cB, cf = face * CFrame.new(0, 0.15, 0), life = L })
				local pl = S.part({ size = Vector3.new(4.2, 0.2, 5.8), color = PAGE, cf = face * CFrame.new(-2.2, 0.35, 0), life = L })
				local pr = S.part({ size = Vector3.new(4.2, 0.2, 5.8), color = PAGE, cf = face * CFrame.new(2.2, 0.35, 0), life = L })
				-- il vulcano: tre dischi di cartone uno sull'altro e la bocca rossa
				local tiers = {}
				for i = 1, 3 do
					tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 5.6 - i * 1.4, 5.6 - i * 1.4), color = CARD, mat = "Cardboard", life = L })
				end
				local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = LAVA, neon = true, life = L })
				local foam = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = FOAM, mat = "Sand", transp = 1, life = L })
				local st = { h = 0, wob = 0, foam = 0 }
				S.loop(function(dt, t)
					if not cover.Parent then
						return false
					end
					local o = P + Vector3.new(math.sin(t * 45) * st.wob, 0.4, 0)
					for i = 1, 3 do
						tiers[i].CFrame = CFrame.new(o + UP * ((i - 0.5) * 1.2 * st.h)) * FLAT
					end
					mouth.CFrame = CFrame.new(o + UP * (3.6 * st.h + 0.1)) * FLAT
					local r = 1 + st.foam * 9
					foam.Size = Vector3.new(0.4, r, r)
					foam.CFrame = CFrame.new(P + UP * 0.5) * FLAT
					return S.alive(rec)
				end, L)
				S.show("label", P + UP * 5, { tx = "SCIENZE!", c = cB, size = 0.9 })
				S.warn(P, 4, 1.25, c)
				S.anim(0.4, function(a)
					st.h = S.ease.back(a)
				end)
				S.seq({
					{ 0.55, function()
						st.wob = 0.12
						S.say(mouth, "FRIZZ... FRIZZ...", cF, 0.7)
						S.show("smoke", P + UP * 4, { c = FOAM, n = 4, r = 0.6 })
					end },
					{ 1.25, function()
						st.wob = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SCHIUMA!", c = cF, size = 1.3 })
						S.fx("geyser", { c = FOAM, pos = P, r = 3 })
						for i = 1, 6 do
							local a = i * math.pi / 3
							local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = (i % 2 == 0) and cF or FOAM, mat = "Sand", life = 1.4, cf = CFrame.new(P + UP * 4) })
							S.fly(blob, P + UP * 4, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5) + UP * 0.5, 0.6, 5, function()
								S.fade(blob, 0.4)
							end)
						end
						foam.Transparency = 0.1
						S.warn(P, 5, 0.6, FOAM)
						S.anim(0.5, function(a)
							st.foam = S.ease.out(a)
						end)
						S.hit(u, P, 4, 8 * k, { knock = 8, up = 28, fx = item.fx, bag = rec })
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 5, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						S.say(cover, "ESPERIMENTO RIUSCITO!", cB, 0.8)
						S.show("sparkle", P + UP * 3, { c = cF, n = 6 })
					end },
					{ 2.8, function()
						for i = 1, 3 do
							S.fade(tiers[i], 0.4)
						end
						S.fade(mouth, 0.3)
						S.fade(foam, 0.5)
						S.fade(cover, 0.5)
						S.fade(pl, 0.5)
						S.fade(pr, 0.5)
					end },
				})
			end, "sussidiario")
		end,
	}
end
