-- FIBBIONE (stella Q, throw): il fibbione che vola in curva e fa TONK resta. In piu' un secondo fibbione
-- d'oro atterra in piedi accanto al nemico e comincia a ROTOLARE attorno a lui sul bordo, come una moneta
-- lanciata sul tavolo: gira in tondo sempre piu' stretto e sempre piu' inclinato, "TONK... TONK.. TONK.",
-- finche' non si affloscia piatto proprio sopra di lui: "TONKTONKTONK-TONK!" (i cerchi sono l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local LEATHER = Color3.fromRGB(120, 75, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cG = item.colors[1] or GOLD
				local cL = item.colors[2] or LEATHER
				local c = G.fxColor(item.fx, cG)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local R0, D = 5, 3.6
				local L = 3
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, D, D), color = cG, mat = "Metal", life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.6, D * 0.55, D * 0.55), color = cL, mat = "Fabric", life = L })
				local prong = S.part({ size = Vector3.new(0.7, D * 0.5, 0.3), color = cG, mat = "Metal", life = L })
				-- th = angolo attorno al nemico, r = raggio, lean = inclinazione verso il centro
				local st = { th = 0, r = R0, lean = 0.1, roll = 0, flying = true, at = G.pos(u) + UP * 3 }
				S.loop(function(dt, t)
					if not disc.Parent then
						return false
					end
					local cf
					if st.flying then
						cf = CFrame.new(st.at) * CFrame.Angles(0, t * 12, 0)
					else
						local rad = side * math.cos(st.th) + d * math.sin(st.th)
						local tan = -side * math.sin(st.th) + d * math.cos(st.th)
						local hgt = (D / 2) * math.cos(st.lean) + 0.1
						local pos = P + rad * st.r + UP * hgt
						cf = CFrame.lookAt(pos, pos + tan) * CFrame.Angles(0, 0, st.lean) * CFrame.Angles(-st.roll, 0, 0)
					end
					disc.CFrame = cf
					hole.CFrame = cf
					prong.CFrame = cf * CFrame.new(0, 0, 0)
					return true
				end, L)
				local start = P + side * R0 + UP * (D / 2)
				S.anim(0.45, function(a)
					st.at = (G.pos(u) + UP * 3):Lerp(start, a) + UP * (6 * 4 * a * (1 - a))
				end, function()
					st.flying = false
				end)
				S.warn(P, R0 + 1.2, 1.1, c)
				S.say(P + UP * 6, "TONK...", cG, 0.5)
				local seen = {}
				local last = start
				G.after(0.45, function()
					S.anim(1.5, function(a, dt)
						st.th = st.th + (4 + 14 * a) * (dt or 0.03)
						st.r = R0 * (1 - a)
						st.lean = 0.1 + 1.35 * a * a
						st.roll = st.roll + 0.3
						local now = P + (side * math.cos(st.th) + d * math.sin(st.th)) * st.r + UP
						if a < 0.7 and S.alive(rec) and u.alive then
							S.sweep(u, last, now, 1.6, 3 * k, { knock = 8, bag = rec }, seen)
						end
						last = now
					end)
				end, "fibbione rotola")
				S.seq({
					{ 1.0, function()
						S.say(P + UP * 6, "TONK.. TONK.", cG, 0.5)
						S.warn(P, 3, 0.9, c)
					end },
					{ 1.95, function()
						st.lean = math.pi / 2
						st.r = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TONKTONKTONK-TONK!", c = cG, size = 1.2 })
						S.show("ring", P + UP * 0.2, { c = cG, r = 3, n = 3 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3, 8 * k, { knock = 10, up = 6, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 2.5, function()
						S.fade(disc, 0.3)
						S.fade(hole, 0.3)
						S.fade(prong, 0.3)
					end },
				})
			end, "fibbione moneta")
		end,
	}
end
