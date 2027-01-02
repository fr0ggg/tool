-- CAPPELLO DA PESCATORE (stella Q, throw): lanci il cappello come un amo e tiri a te chi prende, come
-- sempre. In piu' sotto il nemico si allarga una pozza d'acqua e dal cielo cade un cappello gigante a
-- testa in giu', "PLOF!": la tesa diventa una BARCHETTA con lui dentro, con tanto di vela. Ma il mare si
-- agita: "MARE MOSSO!", la barchetta dondola a destra e a sinistra sempre di piu' e lo sballotta (il cerchio
-- e' l'avviso), finche' si rovescia del tutto: "UOMO IN MARE!", e lui finisce a mollo lontano. "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(215, 195, 150)
	local GREEN = Color3.fromRGB(50, 110, 60)
	local WATER = Color3.fromRGB(80, 160, 230)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BEIGE
				local cG = item.colors[2] or GREEN
				local c = G.fxColor(item.fx, WATER)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.1
				local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = WATER, transp = 0.2, life = L, cf = CFrame.new(P + UP * 0.05) * FLAT })
				local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 7, 7), color = cB, mat = "Fabric", life = L })
				local crown = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 4.2, 4.2), color = cB, mat = "Fabric", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.3, 4.3), color = cG, life = L })
				local mast = S.part({ size = Vector3.new(0.25, 3, 0.25), color = cG, life = L })
				local sail = S.part({ shape = "Wedge", size = Vector3.new(0.1, 2.4, 1.6), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
				-- y: caduta; tilt: dondolio (attorno alla direzione d); flip: rovesciata
				local st = { y = 16, tilt = 0 }
				S.loop(function()
					if not brim.Parent then
						return false
					end
					local cf = CFrame.lookAt(P + UP * (0.5 + st.y), P + UP * (0.5 + st.y) + d) * CFrame.Angles(0, 0, st.tilt)
					brim.CFrame = cf * FLAT
					crown.CFrame = cf * CFrame.new(0, -0.9, 0) * FLAT
					band.CFrame = cf * CFrame.new(0, -0.4, 0) * FLAT
					mast.CFrame = cf * CFrame.new(0, 1.7, 3)
					sail.CFrame = cf * CFrame.new(0, 1.9, 2.1)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					local r = 0.5 + 9 * S.ease.out(a)
					pond.Size = Vector3.new(0.1, r, r)
				end)
				S.warn(P, 3.5, 0.6, c)
				S.anim(0.6, function(a)
					st.y = 16 * (1 - a * a)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "PLOF!", c = cB, size = 1.1 })
					S.show("props", P + UP, { mode = "ball", c = WATER, n = 8, size = 0.4 })
					S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				end)
				S.seq({
					{ 0.7, function()
						S.show("bubble", P + UP * 6, { tx = "MARE MOSSO!", c = cG })
						S.anim(1.1, function(a)
							st.tilt = math.sin(a * math.pi * 3) * (0.15 + 0.35 * a)
						end)
						S.warn(P, 4.5, 1.25, c)
					end },
					-- ogni ondata lo sballotta da un lato
					{ 1.05, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P + side * 3, 3.5, 2 * k, { knock = 8, fx = item.fx, bag = rec })
						end
					end },
					{ 1.45, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P - side * 3, 3.5, 2 * k, { knock = 10, fx = item.fx, bag = rec })
						end
					end },
					{ 1.8, function()
						local t0 = st.tilt
						S.anim(0.3, function(a)
							st.tilt = t0 + (math.pi - t0) * a * a
						end)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "UOMO IN MARE!", c = cG, size = 1.2 })
						S.show("props", P + UP * 2, { mode = "ball", c = WATER, c2 = Color3.new(1, 1, 1), n = 14, size = 0.5 })
						S.show("ring", P + UP * 0.3, { c = WATER, r = 5 })
						S.shake(P, 0.4)
						S.hit(u, P - side * 2, 4.5, 8 * k, { knock = 32, up = 12, fx = item.fx, bag = rec })
						S.say(P + UP * 4, "SPLASH!", WATER, 0.5)
					end },
					{ 2.4, function()
						for _, p in ipairs({ pond, brim, crown, band, mast, sail }) do
							S.fade(p, 0.4)
						end
						if u.alive then
							S.say(u.model, "BUONA PESCA!", cB, 0.6)
						end
					end },
				})
			end, "cappello_da_pescatore")
		end,
	}
end
