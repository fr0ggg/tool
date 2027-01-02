-- SPOILER (stella F, colpo dall'alto): un libro rosso si apre davanti a te all'ultima pagina: "VUOI SAPERE
-- COME FINISCE?". Guarda dove sta andando il nemico piu' vicino e ti svela il futuro: proprio li' compare
-- una sua copia grigia gia' stesa a terra con la scritta "FINE" (il cerchio d'avviso). Poi si chiude il
-- sipario: due tende rosse scorrono sul punto "SIPARIO!" e chi c'e' finito dentro resta a bocca aperta,
-- stordito ("NOOO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(180, 20, 30)
	local GHOST = Color3.fromRGB(190, 190, 200)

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RED)
			local dark = item.colors[2] or Color3.fromRGB(25, 20, 25)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
			-- il libro che si apre (due copertine a cerniera, pagine bianche)
			local face = S.dir(u, nil)
			local bookAt = G.pos(u) + face * 3 + UP * 2.5
			local hinge = S.face(bookAt, face) * CFrame.Angles(math.rad(-70), 0, 0)
			local left = S.part({ size = Vector3.new(1.6, 2.2, 0.15), color = c, life = 2.2 })
			local right = S.part({ size = Vector3.new(1.6, 2.2, 0.15), color = c, life = 2.2 })
			local function book(a)
				local ang = math.rad(80) * a
				if left.Parent then
					left.CFrame = hinge * CFrame.Angles(0, ang, 0) * CFrame.new(-0.8, 0, 0)
					right.CFrame = hinge * CFrame.Angles(0, -ang, 0) * CFrame.new(0.8, 0, 0)
				end
			end
			book(0)
			S.anim(0.35, function(a)
				book(S.ease.back(a))
			end)
			S.say(left, "VUOI SAPERE COME FINISCE?", c, 1.1)
			-- guarda dove va il nemico (due rilievi) e prevede il punto
			local e, p1
			G.after(0.15, function()
				e = S.enemy(u, 45)
				p1 = e and G.pos(e)
			end, "spoiler occhiata")
			G.after(0.35, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local at = S.ground(spot)
				if e and e.alive and p1 then
					local p2 = G.pos(e)
					local v = Vector3.new(p2.X - p1.X, 0, p2.Z - p1.Z) / 0.2
					-- oltre 40 studs/s non e' una corsa ma un teletrasporto: niente previsione
					-- (spostamento massimo sotto il raggio: chi si ferma resta comunque al bordo del cerchio)
					local ahead = (v.Magnitude < 40) and v * 0.7 or Vector3.new()
					if ahead.Magnitude > R * 0.6 then
						ahead = ahead.Unit * R * 0.6
					end
					at = S.ground(p2 + ahead)
				end
				-- la copia grigia gia' stesa, con la scritta FINE
				local lie = S.face(at + UP * 0.6, face) * CFrame.Angles(math.rad(-90), 0, 0)
				local body = S.part({ size = Vector3.new(2, 2.6, 1), cf = lie, color = GHOST, transp = 0.5, life = 1.6 })
				local headP = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), cf = lie * CFrame.new(0, 2, 0), color = GHOST, transp = 0.5, life = 1.6 })
				S.show("holo", at + UP * 2, { tx = "FINE", c = c, dur = 1 })
				S.warn(at, R, 1, c)
				-- le tende: entrano dai lati e si chiudono sul punto
				local side = Vector3.new(-face.Z, 0, face.X)
				local curtL = S.part({ size = Vector3.new(R, 8, 0.4), color = c, mat = "Fabric", life = 2.2 })
				local curtR = S.part({ size = Vector3.new(R, 8, 0.4), color = c, mat = "Fabric", life = 2.2 })
				local rod = S.part({ size = Vector3.new(R * 4, 0.35, 0.35), cf = S.face(at + UP * 8.2, face), color = Color3.fromRGB(200, 160, 60), mat = "Metal", life = 2.2 })
				S.anim(1, function(a)
					local off = R * (1.6 - 1.1 * S.ease.inOut(a))
					if curtL.Parent then
						curtL.CFrame = S.face(at + UP * 4 + side * off, face) * CFrame.Angles(0, 0, math.sin(a * 20) * 0.03)
						curtR.CFrame = S.face(at + UP * 4 - side * off, face) * CFrame.Angles(0, 0, -math.sin(a * 20) * 0.03)
					end
				end)
				G.after(1, function()
					S.remove(body)
					S.remove(headP)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.12, function(a)
						local off = R * 0.5 * (1 - a)
						if curtL.Parent then
							curtL.CFrame = S.face(at + UP * 4 + side * off, face)
							curtR.CFrame = S.face(at + UP * 4 - side * off, face)
						end
					end)
					S.show("label", at + UP * 9.5, { tx = "SIPARIO!", c = Color3.fromRGB(255, 215, 80), size = 1.4 })
					S.fx("thud", { pos = at, r = R })
					local _, list = S.hit(u, at, R, 10 * k, { knock = 20, stun = 1, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.show("bubble", list[i].u, { tx = "NOOO!", c = dark })
					end
					G.after(0.6, function()
						S.fade(curtL, 0.4)
						S.fade(curtR, 0.4)
						S.fade(rod, 0.4)
					end)
				end, "spoiler sipario")
			end, "spoiler futuro")
			G.after(1.6, function()
				S.fade(left, 0.3)
				S.fade(right, 0.3)
			end)
		end,
	}
end
