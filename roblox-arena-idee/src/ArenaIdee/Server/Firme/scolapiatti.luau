-- SCOLAPIATTI (stella N, build): la torretta che spara piatti come frisbee resta. In piu' accanto a te ne
-- spunta un secondo coi piatti appena lavati, ancora tutti insaponati: "ANCORA PIENI DI SAPONE!". Tre piatti
-- si alzano col velo di sapone che luccica e si agitano come bacchette per le bolle: ognuno soffia una
-- BOLLA che galleggia fino al nemico e gli scoppia addosso, "PLOP!" (il cerchio avvisa). Alla fine i tre
-- piatti soffiano insieme una bolla gigante: "SCIAF!", e lui vola via tutto bagnato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(195, 200, 210)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SOAP = Color3.fromRGB(170, 225, 255)
	local FILM = { Color3.fromRGB(255, 170, 230), Color3.fromRGB(170, 255, 220), Color3.fromRGB(190, 200, 255) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SILVER
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, SOAP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 15))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local R = S.ground(me + side * 4 + d)
				local L = 3.8
				local tray = S.part({ size = Vector3.new(4, 0.3, 2), color = cS, mat = "Metal", life = L, cf = S.face(R + UP * 0.6, side) })
				local plates, films, home = {}, {}, {}
				for i = 1, 3 do
					home[i] = R + UP * (3 + i * 0.4) + side * ((i - 2) * 2.4) + d * 1.5
					plates[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.2, 2.2), color = cW, life = L })
					films[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.22, 1.6, 1.6), color = FILM[i], neon = true, transp = 0.45, life = L })
				end
				local st = { wave = 0, rise = 0 }
				S.loop(function(dt, t)
					if not tray.Parent then
						return false
					end
					for i = 1, 3 do
						local p = R + UP * 1.5 + (home[i] - R - UP * 1.5) * st.rise
						local cf = CFrame.lookAt(p, P + UP * 2) * CFrame.Angles(math.sin(t * 6 + i) * st.wave, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
						plates[i].CFrame = cf
						films[i].CFrame = cf
						films[i].Color = FILM[(math.floor(t * 4 + i) % 3) + 1]
					end
					return S.alive(rec)
				end, L)
				S.say(tray, "ANCORA PIENI DI SAPONE!", c, 0.8)
				S.anim(0.4, function(a)
					st.rise = S.ease.out(a)
					st.wave = 0.6 * a
				end)
				-- una bolla da un piatto fino al nemico
				local function bubble(i, size, time, onPop)
					local from = home[i]
					local b = S.part({ shape = "Ball", size = Vector3.new(size, size, size), color = FILM[i], mat = "Glass", transp = 0.5, life = time + 0.5, cf = CFrame.new(from) })
					S.fly(b, from, P + UP * (size * 0.5), time, 2, function()
						if b.Parent then
							S.fx("pop", { c = c, pos = b.Position, r = size })
							S.remove(b)
						end
						if S.alive(rec) and u.alive then
							onPop()
						end
					end)
				end
				S.warn(P, 3.5, 0.7, c)
				for i = 1, 3 do
					G.after(0.3 + (i - 1) * 0.3, function()
						if not S.alive(rec) then
							return
						end
						bubble(i, 1.8, 0.75, function()
							S.show("label", P + UP * 5, { tx = "PLOP!", c = FILM[i], size = 0.7 })
							S.hit(u, P, 3.5, 2.5 * k, { knock = 2, slow = 0.8, fx = item.fx, bag = rec })
						end)
					end, "scolapiatti bolla")
				end
				-- la bolla gigante, soffiata da tutti e tre i piatti
				G.after(1.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(tray, "TUTTI INSIEME!", cS, 0.6)
					S.warn(P, 5, 0.95, c)
					local mid = (home[1] + home[3]) / 2
					local big = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SOAP, mat = "Glass", transp = 0.5, life = 2, cf = CFrame.new(mid) })
					S.anim(0.4, function(a)
						if big.Parent then
							local s = 1 + 4.5 * a
							big.Size = Vector3.new(s, s, s)
						end
					end, function()
						S.fly(big, mid, P + UP * 2.5, 0.5, 2, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.remove(big)
							S.show("label", P + UP * 6, { tx = "SCIAF!", c = c, size = 1.4 })
							S.show("props", P + UP * 2, { c = SOAP, n = 10, mode = "ball" })
							S.fx("geyser", { c = SOAP, pos = P, r = 4 })
							S.hit(u, P, 5, 8 * k, { knock = 16, up = 12, fx = item.fx, bag = rec })
						end)
					end)
				end, "scolapiatti bollona")
				G.after(3.2, function()
					S.say(tray, "...PULITI!", cS, 0.6)
					S.fade(tray, 0.5)
					for i = 1, 3 do
						S.fade(plates[i], 0.5)
						S.fade(films[i], 0.5)
					end
				end, "scolapiatti via")
			end, "scolapiatti bolle")
		end,
	}
end
