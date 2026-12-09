-- SCROLL SENZA FINE (stella O, trap): il telefono a terra che fa addormentare resta. In piu' sotto il nemico
-- si accende uno SCHERMO gigante steso per terra e ne escono dei post colorati che gli salgono attorno a
-- spirale, sempre nuovi, senza fine: "SCORRI... SCORRI..." (si incanta e rallenta). Poi i post si impilano
-- uno sull'altro dietro di lui, "ANCORA UNO... ANCORA UNO...", in una torre che traballa sempre di piu'.
-- In cima compare "HAI VISTO TUTTO!" e tutta la pila di post gli crolla addosso (il cerchio e' l'avviso):
-- "PATAPUNF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local POSTS = {
		Color3.fromRGB(255, 110, 120), Color3.fromRGB(120, 200, 255), Color3.fromRGB(255, 215, 90),
		Color3.fromRGB(150, 230, 140), Color3.fromRGB(200, 140, 255), Color3.fromRGB(255, 160, 80),
	}
	local N = 6
	local CARD = Vector3.new(2.4, 1.7, 0.15)
	local SLAB = Vector3.new(4, 0.85, 3)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[2] or Color3.fromRGB(120, 200, 255)
			local c = G.fxColor(item.fx, cS)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.5
				local flat = CFrame.lookAt(P, P + d)
				local body = S.part({ size = Vector3.new(8, 0.3, 13), cf = flat * CFrame.new(0, 0.15, 0), color = item.colors[1] or BLACK, life = L })
				local glass = S.part({ size = Vector3.new(7, 0.1, 11.4), cf = flat * CFrame.new(0, 0.35, 0), color = cS, neon = true, transp = 0.5, life = L })
				local cards = {}
				for i = 1, N do
					cards[i] = S.part({ size = CARD, color = POSTS[i], life = L })
				end
				-- la pila: base dietro al nemico, cade verso di te; m[i] = quanto il post e' nella pila
				local H = P + d * 3
				local hinge = CFrame.lookAt(H, H - d)
				local m = {}
				for i = 1, N do
					m[i] = 0
				end
				local st = { speed = 1, ang = 0, wob = 0, fall = 0 }
				S.loop(function(dt, t)
					if not cards[1].Parent then
						return false
					end
					st.ang = st.ang + dt * st.speed
					local tilt = math.sin(t * 9) * 0.12 * st.wob
					local pile = hinge * CFrame.Angles(-st.fall * math.pi / 2 + tilt, 0, tilt * 0.5)
					for i = 1, N do
						local a = st.ang * 1.6 + i * math.pi * 2 / N
						local y = 1 + ((st.ang * 1.5 + i) % 6)
						local orb = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.8 + UP * y
						local ocf = CFrame.lookAt(orb, Vector3.new(P.X, orb.Y, P.Z))
						local scf = pile * CFrame.new((i % 2) * 0.3 - 0.15, 0.45 + (i - 1) * 0.95, 0) * CFrame.Angles(0, i * 0.15, 0)
						cards[i].Size = CARD:Lerp(SLAB, m[i])
						cards[i].CFrame = ocf:Lerp(scf, S.ease.out(m[i]))
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 4.8, 0.6, c)
				S.show("screen", P + UP * 6, { tx = "SCORRI_SCORRI_ANCORA_UNO_E_POI_BASTA", c = cS, dur = 1.3 })
				S.say(P + UP * 9, "SCORRI... SCORRI...", cS, 1)
				S.anim(1.2, function(a)
					st.speed = 1 + 2.5 * a
				end)
				G.after(0.6, function()
					if S.alive(rec) and u.alive then
						S.hit(u, P, 4.8, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						S.show("glyphs", P + UP * 5, { tx = "zZ", c = cS, mode = "rise", n = 4 })
					end
				end, "scroll incanta")
				-- i post si impilano uno alla volta
				for i = 1, N do
					G.after(1.1 + (i - 1) * 0.12, function()
						S.anim(0.25, function(a)
							m[i] = a
						end)
					end, "scroll pila")
				end
				S.seq({
					{ 1.15, function()
						S.say(H + UP * 8, "ANCORA UNO... ANCORA UNO...", cS, 0.8)
						S.anim(0.9, function(a)
							st.wob = a
						end)
					end },
					{ 2.0, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", H + UP * 9, { tx = "HAI VISTO TUTTO!", c = c, size = 1.2 })
						S.warn(P, 4.5, 0.7, c)
					end },
					{ 2.25, function()
						st.wob = 0.3
						S.anim(0.45, function(a)
							st.fall = a * a
						end)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PATAPUNF!", c = POSTS[1], size = 1.4 })
						S.shake(P, 0.6)
						S.show("props", P + UP * 1, { c = cS, c2 = POSTS[3], n = 6, mode = "cube" })
						S.hit(u, P, 4.5, 8 * k, { knock = 12, up = 8, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						S.fade(body, 0.4)
						S.fade(glass, 0.4)
						for i = 1, N do
							S.fade(cards[i], 0.4)
						end
					end },
				})
			end, "scroll_infinito")
		end,
	}
end
