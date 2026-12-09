-- LANCIA DEL FULMINE (stella M, throw): la lancia elettrica che si pianta e fulmina i vicini resta. In
-- piu' una seconda lancia si pianta proprio accanto al nemico, "TUNK!"... ma era il fulmine di qualcuno!
-- Dal cielo scende una NUVOLETTA imbronciata: "IL MIO FULMINE!". Lo afferra e tira, "NNNGH!", la lancia
-- trema e il terreno crepita (il cerchio e' l'avviso), finche' "SPLOCK!" viene via con una scossa. La
-- nuvoletta contenta fa "GRAZIE!"... e "OPS!": le scivola di mano e ricade di punta sul nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 235, 60)
	local BLUE = Color3.fromRGB(120, 200, 255)
	local CLOUD = Color3.fromRGB(120, 125, 145)
	local WHITE = Color3.new(1, 1, 1)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local c = G.fxColor(item.fx, item.colors[2] or YEL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Q = S.ground(P - d * 1.5)
				local L = 3.4
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.5, 0.5), color = cY, neon = true, life = L })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.4, 0.8), color = BLUE, neon = true, life = L })
				local cloud = {
					S.part({ shape = "Ball", size = Vector3.new(3, 2.2, 2.2), color = CLOUD, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 1.8), color = CLOUD, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 1.8), color = CLOUD, life = L }),
				}
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, life = L }),
				}
				-- st.spear = punta della lancia; st.down = punta in giu' (1) o in volo (0); st.cloud = posizione nuvola
				local st = { spear = G.pos(u) + UP * 4, tilt = 1.2, cloud = Q + UP * 22, shake = 0, hold = false }
				S.loop(function(dt, t)
					if not shaft.Parent then
						return false
					end
					local wob = math.sin(t * 45) * 0.12 * st.shake
					local base = st.hold and (st.cloud - UP * 1.2) or st.spear
					local cf = CFrame.new(base) * CFrame.Angles(st.tilt + wob, 0, wob)
					if st.hold then
						cf = CFrame.new(base) * CFrame.Angles(math.pi + wob, 0, 0)
					end
					shaft.CFrame = cf * CFrame.new(0, 3.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					tip.CFrame = cf * CFrame.new(0, -0.3, 0) * CFrame.Angles(math.pi, 0, 0)
					local ccf = CFrame.lookAt(st.cloud, st.cloud - d) * CFrame.new(math.sin(t * 30) * 0.15 * st.shake, 0, 0)
					cloud[1].CFrame = ccf
					cloud[2].CFrame = ccf * CFrame.new(-1.6, -0.3, 0)
					cloud[3].CFrame = ccf * CFrame.new(1.6, -0.3, 0)
					eyes[1].CFrame = ccf * CFrame.new(-0.5, 0.2, -1.05)
					eyes[2].CFrame = ccf * CFrame.new(0.5, 0.2, -1.05)
					return S.alive(rec)
				end, L)
				local from = st.spear
				S.anim(0.4, function(a)
					st.spear = from:Lerp(Q, a) + UP * (6 * 4 * a * (1 - a))
					st.tilt = 1.2 * (1 - a)
				end, function()
					S.fx("thud", { pos = Q, r = 2 })
					S.show("label", Q + UP * 9, { tx = "TUNK!", c = cY, size = 1 })
				end)
				S.anim(0.6, function(a)
					st.cloud = (Q + UP * 22):Lerp(Q + UP * 9.5, S.ease.out(a))
				end, function()
					S.say(cloud[1], "IL MIO FULMINE!", WHITE, 0.8)
				end)
				S.warn(Q, 4.5, 1.6, c)
				S.seq({
					{ 0.95, function()
						st.shake = 1
						S.say(Q + UP * 13, "NNNGH!", WHITE, 0.7)
						S.show("sparkle", Q + UP, { c = c, n = 8 })
						S.anim(0.6, function(a)
							st.cloud = (Q + UP * 9.5):Lerp(Q + UP * 8.2, a)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						st.hold = true
						S.show("label", Q + UP * 6, { tx = "SPLOCK!", c = c, size = 1.3 })
						S.show("props", Q + UP * 0.5, { mode = "cube", c = Color3.fromRGB(120, 90, 60), n = 6, size = 0.4 })
						S.show("ring", Q + UP * 0.3, { c = c, r = 5 })
						S.hit(u, Q, 4.5, 5 * k, { knock = 10, up = 10, stun = 0.3, fx = item.fx, bag = rec })
						local cFrom = st.cloud
						S.anim(0.35, function(a)
							st.cloud = cFrom:Lerp(P + UP * 13, a)
						end)
						S.say(P + UP * 16, "GRAZIE!", WHITE, 0.6)
					end },
					{ 2.05, function()
						S.say(P + UP * 16, "OPS!", WHITE, 0.6)
						S.warn(P, 3, 0.6, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.hold = false
						st.tilt = 0
						local top = st.cloud - UP * 1.2
						S.anim(0.25, function(a)
							st.spear = top:Lerp(P, a * a) - UP * 0.1
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("bolt", { c = c, from = P + UP * 14, to = P })
							S.show("flash", P, { c = c, r = 8 })
							S.shake(P, 0.5)
							S.hit(u, P, 3, 8 * k, { knock = 12, up = 8, stun = 0.5, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.9, function()
						S.fade(shaft, 0.3)
						S.fade(tip, 0.3)
						for i = 1, 3 do
							S.fade(cloud[i], 0.3)
						end
						S.fade(eyes[1], 0.3)
						S.fade(eyes[2], 0.3)
					end },
				})
			end, "nuvoletta e fulmine")
		end,
	}
end
