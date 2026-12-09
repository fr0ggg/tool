-- VIDEOCHIAMATA (stella L, build): il portatile col microfono acceso e il fischio che stordisce resta. In piu'
-- sopra il nemico spunta un fumettone bianco, "MI SENTITE?", che arriva tutto A SCATTI: salta da un punto
-- all'altro come una chiamata che si blocca. Poi si spezza in tre blocchi di sillabe, "MI-", "SEN-", "-TITE?",
-- che gli cadono in testa uno dopo l'altro, ognuno col suo cerchio d'avviso; l'ultimo, il piu' grosso, lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLUE = Color3.fromRGB(60, 160, 255)
	local GREY = Color3.fromRGB(120, 125, 135)
	local WORDS = { "MI-", "SEN-", "-TITE?" }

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
			local cN = item.colors[2] or BLUE
			local cG = item.colors[1] or GREY
			local c = G.fxColor(item.fx, cN)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local function where()
					if e and e.alive then
						return S.ground(G.pos(e))
					end
					return S.ground(spot)
				end
				local d = G.flatDir(G.pos(u), where())
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 1.0
				local cloud = S.part({ size = Vector3.new(8, 3.6, 0.6), color = WHITE, life = L })
				local edge = S.part({ size = Vector3.new(8.4, 4, 0.4), color = cN, neon = true, life = L })
				local tail = S.part({ size = Vector3.new(1.2, 1.2, 0.5), color = WHITE, life = L })
				local st = { home = where() + UP * 11, j = 0 }
				st.p = st.home
				-- il fumetto segue il nemico ma salta a scatti, come una chiamata che si blocca
				S.loop(function(dt, t)
					if not cloud.Parent then
						return false
					end
					st.j = st.j + dt
					if st.j > 0.16 then
						st.j = 0
						st.home = where() + UP * 11
						st.p = st.home + side * (math.random() * 3 - 1.5) + UP * (math.random() * 1.6 - 0.8)
					end
					local cf = S.face(st.p, -d)
					cloud.CFrame = cf
					edge.CFrame = cf * CFrame.new(0, 0, 0.1)
					tail.CFrame = cf * CFrame.new(-2, -2.1, 0) * CFrame.Angles(0, 0, 0.8)
					return S.alive(rec)
				end, L)
				S.say(cloud, "MI SENTITE?", cN, 0.9)
				S.show("glitch", st.home, { c = cN, n = 4, dur = 0.8 })
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local home = st.home
					S.show("label", home + UP * 3, { tx = "A SCATTI!", c = cN, size = 1.1 })
					S.fx("poof", { c = WHITE, pos = home, r = 4 })
					for i = 1, 3 do
						local big = i == 3
						local sz = big and 3.4 or 2.4
						local from = home + side * ((i - 2) * 3)
						local blk = S.part({ size = Vector3.new(sz, sz, sz), color = big and cN or WHITE, life = 1.5 + i * 0.4 })
						blk.CFrame = CFrame.new(from)
						S.say(blk, WORDS[i], big and WHITE or cG, 0.7 + i * 0.4)
						-- ogni sillaba prende la mira quando compare il suo cerchio, poi cade dopo 0,6 s
						G.after((i - 1) * 0.4, function()
							if not (S.alive(rec) and u.alive and blk.Parent) then
								return
							end
							local P = where()
							local R = big and 5 or 4
							S.warn(P, R, 0.6, c)
							G.after(0.3, function()
								if not blk.Parent then
									return
								end
								S.anim(0.3, function(a)
									blk.CFrame = CFrame.new(from:Lerp(P + UP * (sz / 2), a * a)) * CFrame.Angles(a * 2, a * 3, 0)
								end, function()
									if not (S.alive(rec) and u.alive) then
										return
									end
									S.fx("thud", { pos = P, r = R })
									if big then
										S.show("label", P + UP * 6, { tx = "BLOCCATO!", c = cN, size = 1.3 })
										S.shake(P, 0.4)
										S.hit(u, P, R, 7 * k, { knock = 20, up = 8, stun = 0.6, fx = item.fx, bag = rec })
									else
										S.hit(u, P, R, 3 * k, { knock = 4, fx = item.fx, bag = rec })
									end
									S.fade(blk, 0.35)
								end)
							end, "videochiamata caduta")
						end, "videochiamata sillaba")
					end
				end, "videochiamata")
			end, "videochiamata")
		end,
	}
end
