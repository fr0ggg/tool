-- ZOLFO (stella J, bomb): il sasso di zolfo vola ai piedi del nemico, "TUNK!", e diventa un UOVO gigante
-- giallastro che traballa: escono righine verdi di puzza e tre moscerini ci ronzano attorno (il cerchio
-- verde e' l'avviso). "CRIC... CRAC...": la cima salta, "PUZZONEEE!", la nube di uova marce stordisce
-- chi c'e' dentro; la nuvola resta ancora un attimo ("BLEAH!") e i moscerini se ne vanno via ronzando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EGG = Color3.fromRGB(232, 218, 150)
	local STINK = Color3.fromRGB(150, 210, 60)
	local FLY = Color3.fromRGB(25, 25, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, STINK)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local R = 5.5 * sz
			local P
			local st = { wob = 0, open = false }
			local egg, cap, crack, cloud
			local lines, flies = {}, {}
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
					S.warn(P, R, 1.6, c)
					local rock = S.model(item, { height = 2 * sz })
					S.remove(rock, 1)
					S.fly(rock, G.pos(u) + UP * 2, P + UP, 0.55, 7, function()
						S.remove(rock)
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TUNK!", c = item.colors[1] or EGG, size = 0.8 })
						S.fx("poof", { c = item.colors[1] or EGG, pos = P + UP, r = 2 })
						egg = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.6, 2.8) * sz, color = EGG, life = 3.4 })
						cap = S.part({ shape = "Ball", size = Vector3.new(2.3, 1.8, 2.3) * sz, color = EGG, life = 3.4 })
						crack = S.part({ size = Vector3.new(2.5, 0.12, 2.5) * sz, color = c, neon = true, transp = 0.4, life = 1.2 })
						for i = 1, 3 do
							lines[i] = S.part({ size = Vector3.new(0.18, 1.4, 0.18), color = c, neon = true, transp = 0.2, life = 3.4 })
							flies[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = FLY, life = 3.4 })
						end
						S.loop(function(dt, t)
							if not (egg and egg.Parent) then
								return false
							end
							local tilt = math.sin(t * 22) * 0.18 * st.wob
							local base = CFrame.new(P) * CFrame.Angles(tilt, 0, tilt * 0.6)
							egg.CFrame = base * CFrame.new(0, 1.3 * sz, 0)
							if crack.Parent then
								crack.CFrame = base * CFrame.new(0, 2.2 * sz, 0)
							end
							if not st.open and cap.Parent then
								cap.CFrame = base * CFrame.new(0, 2.6 * sz, 0)
							end
							for i = 1, 3 do
								local a = i * 2.1
								local f = (t * 0.9 + i / 3) % 1
								if lines[i].Parent then
									lines[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.2 * sz
										+ UP * (2.5 + f * 3) * sz) * CFrame.Angles(0, 0, math.sin(t * 8 + i) * 0.5)
									lines[i].Transparency = 0.2 + f * 0.8
								end
								local b = t * 7 + i * 2.1
								if flies[i].Parent and not st.gone then
									flies[i].CFrame = CFrame.new(P + Vector3.new(math.cos(b), 0, math.sin(b)) * 2.6 * sz
										+ UP * (3.6 + math.sin(t * 13 + i) * 0.5) * sz)
								end
							end
							return S.alive(rec)
						end, 3.4)
						S.anim(1, function(a)
							st.wob = a
						end)
						S.say(P + UP * 6, "BZZZ...", FLY, 0.6)
					end)
				end },
				{ 1.25, function()
					if S.alive(rec) and P then
						S.say(P + UP * 6, "CRIC... CRAC...", c, 0.6)
					end
				end },
				-- la cima salta: PUZZONEEE
				{ 1.85, function()
					if not (S.alive(rec) and u.alive and egg) then
						return
					end
					st.open = true
					S.remove(crack)
					S.fly(cap, cap.Position, P + UP * 9 + Vector3.new(2, 0, 1), 0.6, 3, nil, 2)
					S.fade(cap, 0.7)
					S.show("label", P + UP * 6, { tx = "PUZZONEEE!", c = c, size = 1.4 })
					S.show("smoke", P + UP * 2, { c = c, r = R })
					S.fx("cloud", { c = c, pos = P, r = R, time = 1.4 })
					S.say(u.model, "TAPPATEVI IL NASO!", c, 0.8)
					local _, list = S.hit(u, P, R, 8 * k, { knock = 16, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						local v = list[i].u
						if v.alive then
							S.status(v, "confuse", 1.5, 1, u)
							S.show("label", v, { tx = "CHE PUZZA!", c = c, size = 0.7 })
						end
					end
					cloud = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c, transp = 0.6, life = 1.8, cf = CFrame.new(P + UP * 2) })
					S.anim(0.5, function(a)
						if cloud.Parent then
							local s = 2 + (R * 1.6 - 2) * S.ease.out(a)
							cloud.Size = Vector3.new(s, s * 0.6, s)
						end
					end)
					S.warn(P, R, 0.75, c)
				end },
				-- la nube resta ancora un attimo
				{ 2.6, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.say(P + UP * 5, "BLEAH!", c, 0.6)
					S.hit(u, P, R, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				end },
				-- i moscerini se ne vanno
				{ 3.0, function()
					st.gone = true
					for i = 1, #flies do
						if flies[i].Parent then
							S.fly(flies[i], flies[i].Position, flies[i].Position + Vector3.new(i * 3 - 6, 6, 4), 0.6, 2)
							S.fade(flies[i], 0.6)
						end
					end
					if egg then
						S.fade(egg, 0.5)
					end
					for i = 1, #lines do
						S.fade(lines[i], 0.4)
					end
					if cloud and cloud.Parent then
						S.fade(cloud, 0.5)
					end
				end },
			})
		end,
	}
end
