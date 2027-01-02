-- LUNA NUOVA (stella P, buff): diventi invisibile e veloce come sempre. In piu' accanto al nemico cade dal
-- cielo un pacco con il fiocco: "CONSEGNA: UNA LUNA NUOVA DI ZECCA!". Il coperchio si apre... ed e' vuoto?
-- No: la luna nuova non si vede! Si vede solo il FIOCCO REGALO che ha in testa: esce, sale e dondola
-- a mezz'aria sopra il nemico, "C'E', MA NON SI VEDE!" (il cerchio e' l'avviso). "TONK!": la luna invisibile gli
-- cade in testa e per un attimo se ne vede il contorno. Poi rimbalza dritta nel pacco: "RITORNO AL MITTENTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOX = Color3.fromRGB(70, 70, 95)
	local RIBBON = Color3.fromRGB(230, 200, 90)
	local TAG = Color3.fromRGB(250, 250, 240)
	local BOW = Color3.fromRGB(240, 90, 150)
	local GHOST = Color3.fromRGB(170, 180, 210)

	local function deliver(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or GHOST)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 5.5
		local R = 3.4
		local L = 3.4
		local box = S.part({ size = Vector3.new(4, 4, 4), color = item.colors[1] or BOX, life = L })
		local band = S.part({ size = Vector3.new(4.1, 4.1, 0.6), color = RIBBON, life = L })
		local lid = S.part({ size = Vector3.new(4.3, 0.4, 4.3), color = item.colors[1] or BOX, life = L })
		local moon = S.part({ shape = "Ball", size = Vector3.new(R, R, R), color = GHOST, transp = 1, life = L })
		-- il fiocco regalo sulla testa della luna invisibile: nodo e due asole
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = BOW, life = L })
		local loopL = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 0.5), color = BOW, life = L })
		local loopR = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 0.5), color = BOW, life = L })
		local all = { box, band, lid, moon, knot, loopL, loopR }
		-- by = altezza del pacco, lid = coperchio (0 chiuso, 1 aperto), mp = luna invisibile
		local st = { by = 18, lid = 0, mp = B + UP * 2 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local bc = B + UP * (2 + st.by)
			box.CFrame = CFrame.lookAt(bc, bc - d)
			band.CFrame = box.CFrame
			local hinge = bc + UP * 2.1 + d * 2.1
			lid.CFrame = CFrame.lookAt(hinge, hinge - d) * CFrame.Angles(st.lid * 1.9, 0, 0) * CFrame.new(0, 0, -2.15)
			moon.CFrame = CFrame.new(st.mp)
			local top = st.mp + UP * (R / 2)
			local bc0 = CFrame.lookAt(top + UP * 0.35, top + UP * 0.35 - d) * CFrame.Angles(0, 0, math.sin(t * 5) * 0.3)
			knot.CFrame = bc0
			loopL.CFrame = bc0 * CFrame.new(-0.9, 0.2, 0) * CFrame.Angles(0, 0, 0.4)
			loopR.CFrame = bc0 * CFrame.new(0.9, 0.2, 0) * CFrame.Angles(0, 0, -0.4)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.by = 18 * (1 - a * a)
		end, function()
			S.show("smoke", B, { c = RIBBON, n = 4 })
			S.say(B + UP * 6, "CONSEGNA: UNA LUNA NUOVA DI ZECCA!", RIBBON, 0.9)
		end)
		S.seq({
			{ 0.5, function()
				S.anim(0.3, function(a)
					st.lid = S.ease.back(a)
				end)
				S.show("label", B + UP * 7, { tx = "...E' VUOTA?", c = TAG, size = 0.8 })
			end },
			{ 0.85, function()
				local from = st.mp
				S.anim(0.5, function(a)
					st.mp = from:Lerp(P + UP * 11, S.ease.inOut(a))
				end)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 16, "C'E', MA NON SI VEDE!", c, 0.8)
				S.warn(P, 4, 0.8, c)
			end },
			{ 2.0, function()
				S.anim(0.15, function(a)
					st.mp = (P + UP * 11):Lerp(P + UP * (R / 2), a * a)
				end, function()
					if not u.alive then
						return
					end
					moon.Transparency = 0.2
					S.fade(moon, 0.5)
					S.show("label", P + UP * 7, { tx = "TONK!", c = c, size = 1.4 })
					S.shake(P, 0.4)
					S.hit(u, P, 4, 11 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.3, function()
				local from = st.mp
				S.anim(0.5, function(a)
					st.mp = from:Lerp(B + UP * 2, a) + UP * 6 * 4 * a * (1 - a)
				end, function()
					S.anim(0.2, function(a)
						st.lid = 1 - a
					end)
					S.show("label", B + UP * 6, { tx = "RITORNO AL MITTENTE!", c = RIBBON, size = 1 })
				end)
			end },
			{ 3.1, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.25)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				deliver(ps, item)
			end, "luna_nuova")
		end,
	}
end
