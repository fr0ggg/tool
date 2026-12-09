-- ALBERO SECCO (stella J, build): i rami secchi che ingabbiano restano. In piu' vicino al nemico spunta un
-- vecchio albero spoglio che scricchiola ("CREEEAK..."). Dal ramo piu' alto si stacca la sua ULTIMA FOGLIA,
-- che scende dondolando piano piano proprio sul nemico (il cerchio e' l'avviso). Appena tocca terra,
-- "tic.", sei rami secchi gli crollano attorno come una gabbia; poi il tronco fa "CRAAACK!" e l'albero
-- intero gli cade addosso come un birillo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(85, 65, 50)
	local LEAF = Color3.fromRGB(230, 140, 40)
	local GREY = Color3.fromRGB(140, 135, 130)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cBark = item.colors[1] or BARK
			local c = G.fxColor(item.fx, LEAF)
			local st = {}
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(G.pos(u), st.P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					st.Q = S.ground(st.P + side * 9)
					st.fall = G.flatDir(st.Q, st.P)
					local ok, m = pcall(S.model, item, { height = 10 })
					if ok and m then
						st.m = m
						S.remove(m, 4.2)
						st.base = S.face(st.Q, st.fall)
						S.place(m, st.base - UP * 10)
						S.fx("uproot", { pos = st.Q, r = 3 })
						S.anim(0.4, function(a)
							if m.Parent then
								S.place(m, st.base - UP * 10 * (1 - S.ease.out(a)))
							end
						end)
						S.say(m, "CREEEAK...", GREY, 1)
					end
				end },
				{ 0.6, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					-- l'ultima foglia scende dondolando: avviso fermo sotto di lei
					S.warn(st.P, 3.6, 1.3, c)
					S.say(st.Q + UP * 12, "L'ULTIMA FOGLIA...", LEAF, 1)
					local from = st.Q + UP * 10 + st.fall * 1.5
					local leaf = S.part({ size = Vector3.new(0.9, 0.08, 1.3), color = LEAF, life = 1.6, cf = CFrame.new(from) })
					S.anim(1.1, function(a)
						if leaf.Parent then
							local p = from:Lerp(st.P + UP * 0.2, a) + Vector3.new(-st.fall.Z, 0, st.fall.X) * math.sin(a * math.pi * 3) * 1.5
							leaf.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 4, math.sin(a * math.pi * 3) * 0.6)
						end
					end, function()
						S.fade(leaf, 0.4)
					end)
				end },
				{ 1.7, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					local P = st.P
					S.show("label", P + UP * 3, { tx = "tic.", c = LEAF, size = 0.6 })
					for i = 1, 6 do
						local a = i * math.pi / 3
						local foot = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2
						local twig = S.part({ size = Vector3.new(0.4, 6, 0.4), color = cBark, mat = "Wood", life = 2.4 })
						S.anim(0.2, function(t)
							if twig.Parent then
								local tilt = (1 - t) * 1.4 + 0.3
								twig.CFrame = CFrame.lookAt(foot, P) * CFrame.Angles(-tilt, 0, 0) * CFrame.new(0, 3, 0) + UP * 8 * (1 - t)
							end
						end)
						G.after(1.6, function()
							S.fade(twig, 0.5)
						end, "albero ramo")
					end
					G.after(0.2, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CRIC CRAC!", c = cBark, size = 0.9 })
						S.hit(u, P, 3.6, 5 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = rec })
					end, "albero gabbia")
				end },
				{ 2.05, function()
					if not (S.alive(rec) and u.alive and st.m and st.m.Parent) then
						return
					end
					local P = st.P
					S.say(st.m, "CRAAACK!", cBark, 0.8)
					S.warn(P, 4, 0.75, c)
					local lane = S.part({ size = Vector3.new(3, 0.12, 9), color = c, neon = true, transp = 0.6, life = 0.8, shadow = false,
						cf = S.face((st.Q + P) / 2 + UP * 0.1, st.fall) })
					S.fade(lane, 0.75)
					S.anim(0.3, function(a)
						if st.m.Parent then
							S.place(st.m, st.base * CFrame.Angles(0, 0, math.sin(a * math.pi * 4) * 0.05))
						end
					end)
					G.after(0.35, function()
						S.anim(0.4, function(a)
							if st.m.Parent then
								S.place(st.m, st.base * CFrame.Angles(-math.pi / 2 * a * a, 0, 0))
							end
						end, function()
							if not (u.alive and S.alive(rec)) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TOOONF!", c = cBark, size = 1.4 })
							S.fx("thud", { pos = P, r = 4 })
							S.shake(P, 0.8)
							S.hit(u, P, 4, 10 * k, { knock = 20, up = 12, fx = item.fx, bag = rec })
							if st.m.Parent then
								S.fade(st.m, 0.8)
							end
						end)
					end, "albero cade")
				end },
			})
		end,
	}
end
