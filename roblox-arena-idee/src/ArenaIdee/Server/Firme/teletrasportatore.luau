-- TELETRASPORTATORE (stella R, trap): le piattaforme che fanno sparire e riapparire lontano restano. In piu'
-- sotto il nemico si accende una piattaforma ciano e un disco di scansione gli scorre su e giu' lungo il
-- corpo, mentre il pannello calcola: "X: OK  Z: OK", "Y: ???" (il cerchio e' l'avviso). "ERRORE DI QUOTA!":
-- BZZT, il nemico parte dritto verso il cielo tra quadratini che sfarfallano, e lassu' compare la
-- piattaforma d'arrivo... sospesa nel vuoto. "CORREGGO!": la piattaforma d'arrivo scende in picchiata e lui
-- ci ricade sopra, "BZZT-TUMP!", tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(60, 230, 255)
	local STEEL = Color3.fromRGB(150, 160, 175)
	local SKY = 26

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CYAN
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, cC)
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
				local side = d:Cross(UP)
				local L = 3.5
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				local padA = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6, 6), cf = CFrame.new(P + UP * 0.2) * flat, color = cS, mat = "Metal", life = L })
				local rimA = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 4.6, 4.6), cf = CFrame.new(P + UP * 0.22) * flat, color = cC, neon = true, life = L })
				local scan = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 4.4, 4.4), color = cC, neon = true, transp = 0.45, life = L })
				local post = S.part({ size = Vector3.new(0.3, 3.5, 0.3), cf = CFrame.new(P + side * 4.2 + UP * 1.75), color = cS, mat = "Metal", life = L })
				local screen = S.part({ size = Vector3.new(2.4, 1.5, 0.2), cf = S.face(P + side * 4.2 + UP * 4, -d), color = Color3.fromRGB(20, 40, 60), life = L })
				local padB = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6, 6), color = cS, mat = "Metal", transp = 1, life = L })
				local rimB = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 4.6, 4.6), color = cC, neon = true, transp = 1, life = L })
				-- sy = altezza del disco di scansione, by = piattaforma d'arrivo
				local st = { sy = 0.5, by = SKY, scanning = true }
				S.loop(function(dt, t)
					if not padA.Parent then
						return false
					end
					if st.scanning then
						st.sy = 3 + 2.6 * math.sin(t * 7)
						scan.Transparency = 0.45
					else
						scan.Transparency = 1
					end
					scan.CFrame = CFrame.new(P + UP * st.sy) * flat
					padB.CFrame = CFrame.new(P + UP * st.by) * flat
					rimB.CFrame = CFrame.new(P + UP * (st.by + 0.03)) * flat
					return true
				end, L)
				S.say(screen, "SCANSIONE...", cC, 0.4)
				S.warn(P, 3.5, 0.9, c)
				S.seq({
					{ 0.4, function()
						S.say(screen, "X: OK  Z: OK", cC, 0.35)
					end },
					{ 0.7, function()
						S.say(screen, "Y: ???", Color3.fromRGB(255, 90, 90), 0.3)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.scanning = false
						S.show("label", P + UP * 7, { tx = "ERRORE DI QUOTA!", c = Color3.fromRGB(255, 90, 90), size = 1.1 })
						S.show("spot", P, { c = cC, r = 3, dur = 0.5 })
						local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, up = 48, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.show("glitch", list[i].u, { c = cC })
							S.status(list[i].u, "confuse", 2.2)
						end
						padB.Transparency = 0
						rimB.Transparency = 0
						S.show("ring", P + UP * SKY, { c = cC, r = 4 })
					end },
					{ 1.45, function()
						S.say(padB, "CORREGGO!", cC, 0.6)
						S.warn(P, 3.5, 0.85, c)
					end },
					{ 1.7, function()
						S.anim(0.6, function(a)
							st.by = SKY - (SKY - 0.6) * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "BZZT-TUMP!", c = cC, size = 1.3 })
							S.show("ring", P + UP * 0.5, { c = cC, r = 4 })
							S.shake(P, 0.4)
							local _, list = S.hit(u, P, 3.8, 8 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "confuse", 2)
							end
						end)
					end },
					{ 2.8, function()
						S.fade(padA, 0.4)
						S.fade(rimA, 0.4)
						S.fade(padB, 0.4)
						S.fade(rimB, 0.4)
						S.fade(post, 0.4)
						S.fade(screen, 0.4)
					end },
				})
			end, "teletrasportatore")
		end,
	}
end
