-- SCAVARE (stella G, trappola): una pala si pianta accanto al nemico e scava a tutta velocita'
-- ("SCAV SCAV SCAV!"): le palate di terra volano dietro e si ammucchiano in una montagnola. Si accende il
-- cerchio: la pala si gira e colpisce di piatto, "SBONG!". Poi rovescia tutta la montagnola addosso a chi
-- e' li' (secondo cerchio): resta sepolto fino al collo per un attimo, "SEPOLTO!", e poi la terra scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(120, 85, 50)
	local HOLE = Color3.fromRGB(45, 30, 20)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local shovel = S.model(item, { height = 5 * sz })
			S.remove(shovel, 4.2)
			S.place(shovel, S.face(S.ground(G.pos(u) + dir * 3), dir))
			local st = { swing = 0, dig = 0 }
			local P, D, Hs, M, mound
			local function put()
				if not (shovel.Parent and Hs) then
					return
				end
				S.place(shovel, S.face(Hs, D) * CFrame.Angles(math.rad(-25) + st.dig, st.swing, 0))
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 16)
					D = G.flatDir(G.pos(u), P)
					local side = Vector3.new(-D.Z, 0, D.X)
					Hs = S.ground(P + side * 4)
					M = S.ground(Hs + side * 4)
					S.fx("pit", { pos = Hs, r = 2 })
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3) * sz, color = HOLE, life = 4,
						cf = CFrame.new(Hs + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
					mound = S.part({ shape = "Ball", size = Vector3.new(1, 0.6, 1), color = DIRT, mat = "Ground", life = 4.2,
						cf = CFrame.new(M) })
					S.say(Hs + UP * 5, "SCAV SCAV SCAV!", DIRT, 1)
					-- scava: la pala va su e giu', le palate volano sulla montagnola
					local nextClod = 0
					S.loop(function(dt, t)
						if not (S.alive(rec) and shovel.Parent) or t > 1.1 then
							return false
						end
						st.dig = math.sin(t * 22) * 0.5
						put()
						if t > nextClod then
							nextClod = t + 0.25
							local clod = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = DIRT, mat = "Ground", life = 0.6 })
							S.fly(clod, Hs + UP, M + UP, 0.3, 3, function()
								S.remove(clod)
								if mound.Parent then
									local s = math.min(6 * sz, mound.Size.X + 1.2 * sz)
									mound.Size = Vector3.new(s, s * 0.55, s)
									mound.CFrame = CFrame.new(M + UP * (s * 0.1))
								end
							end)
						end
						return true
					end, 1.2)
					S.warn(P, 3.5, 1.1, c)
				end },
				-- SBONG! colpo di piatto
				{ 1.3, function()
					if not (S.alive(rec) and P) then
						return
					end
					st.dig = 0
					S.anim(0.15, function(a)
						st.swing = math.rad(-110) * a
						put()
					end)
					S.show("label", P + UP * 5, { tx = "SBONG!", c = c, size = 1.1 })
					S.hit(u, P, 3.5, 7 * k, { knock = 12, fx = item.fx, bag = rec })
				end },
				-- ora la terra: secondo cerchio
				{ 1.6, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.say(shovel, "E ORA... TERRA!", DIRT, 0.8)
					S.warn(P, 4, 0.7, DIRT)
				end },
				{ 2.3, function()
					if not (S.alive(rec) and mound and mound.Parent) then
						return
					end
					S.fly(mound, mound.Position, P + UP * 0.8, 0.3, 6, function()
						if not (S.alive(rec) and mound.Parent) then
							return
						end
						mound.Size = Vector3.new(6, 3.4, 6) * sz
						mound.CFrame = CFrame.new(P + UP * 0.8)
						S.fx("thud", { pos = P, r = 4 })
						local _, list = S.hit(u, P, 4, 5 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
						if list and list[1] then
							S.show("label", P + UP * 6, { tx = "SEPOLTO!", c = DIRT, size = 1 })
						end
					end)
				end },
				-- la terra scoppia e la pala sparisce
				{ 3.6, function()
					if mound and mound.Parent then
						S.fx("poof", { pos = mound.Position, r = 4, c = DIRT })
						S.show("props", mound.Position + UP, { mode = "cube", c = DIRT, n = 8, size = 0.5 })
						S.remove(mound)
					end
					if shovel.Parent then
						S.fade(shovel, 0.4)
					end
				end },
			})
		end,
	}
end
