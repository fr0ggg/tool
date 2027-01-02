-- MACCHINA FOTOGRAFICA (stella D): la macchinetta fluttua davanti a te e inquadra il nemico: a terra
-- compare il riquadro del mirino, quattro bordi bianchi ("FERMI COSI'..."). CLICK! il flash bianco blocca
-- chi e' dentro in posa, ognuno con la sua faccia buffa sopra la testa (":P", "O_O"...). Dal fondo della
-- macchinetta esce la foto, che si sviluppa dal nero ai colori; poi la lanci di taglio come una lama di
-- carta che gira lungo la corsia segnata e taglia i nemici ancora in posa: "ZAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.new(1, 1, 1)
	local FACES = { ":P", "O_O", "XD", "^_^" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or Color3.fromRGB(30, 30, 35)
			local fl = G.fxColor(item.fx, WHITE)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local cam = S.model(item, { height = 1.6 * sz })
			rec.cam = cam
			S.remove(cam, 4.2)
			local function camPos()
				return G.pos(u) + UP * 3 + S.dir(u) * 2
			end
			S.place(cam, S.face(camPos(), S.dir(u)))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 30)
				local center = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u) * 12))
				local fdir = G.flatDir(G.pos(u), center)
				local side = Vector3.new(-fdir.Z, 0, fdir.X)
				local H = 5 * sz
				S.place(cam, S.face(camPos(), fdir))
				-- 1) il riquadro del mirino
				local edges = {}
				for i = 1, 4 do
					local along = (i <= 2) and side or fdir
					local off = ((i % 2 == 0) and 1 or -1) * H
					local p = center + UP * 0.1 + ((i <= 2) and fdir or side) * off
					edges[i] = S.part({ size = Vector3.new(0.3, 0.12, 2 * H), cf = CFrame.lookAt(p, p + along), color = fl, neon = true, transp = 0.2, life = 1.2 })
				end
				S.warn(center, H, 0.8, fl)
				S.say(cam, "FERMI COSI'...", c, 0.8)
				-- 2) CLICK!
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(cam, "CLICK!", fl, 0.6)
					S.flash(center, fl, H * 1.5)
					S.show("flash", center + UP * 2, { c = fl, r = H })
					for i = 1, 4 do
						S.fade(edges[i], 0.3)
					end
					local n, list = S.hit(u, center, H, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, math.min(#list, 4) do
						local t = list[i].u
						S.status(t, "freeze", 1.5, 1, u)
						S.show("label", G.pos(t) + UP * 4, { tx = FACES[i], c = fl })
					end
					-- 3) la foto esce e si sviluppa
					local photo = S.part({ size = Vector3.new(1.6, 1.9, 0.08) * sz, color = WHITE, life = 2.2 })
					local pic = S.part({ size = Vector3.new(1.3, 1.3, 0.1) * sz, color = Color3.new(0, 0, 0), life = 2.2 })
					local dev = item.colors[2] or Color3.fromRGB(110, 190, 255)
					S.anim(0.7, function(a)
						if photo.Parent then
							local cf = S.face(camPos() - UP * (0.6 + a * 1.2), fdir)
							photo.CFrame = cf
							pic.CFrame = cf * CFrame.new(0, 0.15 * sz, -0.02)
							pic.Color = Color3.new(0, 0, 0):Lerp(dev, a)
						end
					end, function()
						if not (photo.Parent and u.alive) then
							return
						end
						-- 4) la lancio di taglio lungo la corsia
						local from = camPos() - UP * 1.5
						local to = center + fdir * (H + 4) + UP * 2
						for j = 1, 3 do
							S.warn(S.ground(from:Lerp(to, j / 3)), 2.5, 0.6, fl)
						end
						S.say(u.model, "TIENI LA FOTO!", c, 0.6)
						G.after(0.6, function()
							if not (photo.Parent and u.alive) then
								return
							end
							local seen, prev = {}, from
							S.anim(0.4, function(a)
								local p = from:Lerp(to, a)
								local cf = CFrame.lookAt(p, p + fdir) * CFrame.Angles(math.pi / 2, a * 30, 0)
								photo.CFrame = cf
								pic.CFrame = cf * CFrame.new(0, 0, -0.02)
								if #S.sweep(u, prev, p, 2.2, 7 * k, { knock = 25, fx = item.fx, bag = rec }, seen) > 0 then
									S.show("label", p + UP * 2, { tx = "ZAC!", c = dev })
								end
								prev = p
							end, function()
								S.fade(photo, 0.3)
								S.fade(pic, 0.3)
							end)
						end, "foto lama")
					end)
				end, "click")
			end, "inquadra")
		end,
		onEnd = function(rec)
			if rec.cam and rec.cam.Parent then
				S.fade(rec.cam, 0.3)
			end
		end,
	}
end
