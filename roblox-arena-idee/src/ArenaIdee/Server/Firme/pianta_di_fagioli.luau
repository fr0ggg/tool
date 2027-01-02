-- PIANTA DI FAGIOLI (stella E): tra te e il nemico spunta un germoglio che in un secondo diventa un
-- fusto altissimo ("CRESCI!"), con un cerchietto verde dove esce. In cima si gonfiano tre baccelli
-- enormi che si piegano all'indietro come catapulte: a terra compaiono i punti dove cadranno i fagioli.
-- "SBAM!": i baccelli si aprono e sparano fagioli che rimbalzano tre volte in tutte le direzioni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 170, 60)
	local DARK = Color3.fromRGB(35, 110, 40)
	local BEAN = Color3.fromRGB(150, 90, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			local k = S.mul(item)
			local cg = item.colors[1] or GREEN
			local cd = item.colors[2] or DARK
			local cb = G.fxColor(item.fx, BEAN)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local A = S.ground(G.pos(u))
				local E = e and S.ground(G.pos(e)) or S.ground(spot)
				local f = G.flatDir(A, E)
				local dist = Vector3.new(E.X - A.X, 0, E.Z - A.Z).Magnitude
				local P = S.ground(A + f * math.max(4, dist - 6))
				local H = 9 * math.clamp(item.size or 1, 0.8, 1.4)
				S.warn(P, 2.5, 0.7, cg)
				S.say(P + UP * 2, "CRESCI!", cg, 0.7)
				local stalk = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.8, 0.8), color = cd, mat = "Grass", life = 3.6 })
				local leaves = {}
				for i = 1, 3 do
					leaves[i] = S.part({ size = Vector3.new(1.6, 0.15, 0.8), color = cg, mat = "Grass", life = 3.6 })
				end
				S.anim(1, function(a)
					local h = H * S.ease.out(a)
					if stalk.Parent then
						stalk.Size = Vector3.new(math.max(0.2, h), 0.8, 0.8)
						stalk.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, a * 3, math.pi / 2)
					end
					for i = 1, 3 do
						local ang = i * 2.1 + a * 3
						local y = h * i / 4
						if leaves[i].Parent then
							leaves[i].CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, ang, 0.3) * CFrame.new(0.9, 0, 0)
						end
					end
				end)
				G.after(0.7, function()
					if S.alive(rec) and u.alive then
						S.fx("spawn", { pos = P, r = 2.5, c = cg })
						S.hit(u, P, 2.5, 4 * k, { knock = 20, up = 30, fx = item.fx, bag = rec })
					end
				end, "firma")
				-- i baccelli si caricano: avvisi sui punti di caduta (0,7 s prima del primo)
				local top = P + UP * H
				local pods, beans = {}, {}
				G.after(1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 3 do
						local ang = math.atan2(f.Z, f.X) + (i - 1) * math.pi * 2 / 3
						local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local pod = S.part({ size = Vector3.new(0.9, 0.7, 3.2), color = cg, mat = "Grass", life = 2.6 })
						pods[i] = { p = pod, out = out }
						for j = -1, 1, 2 do
							local bd = (out + Vector3.new(-out.Z, 0, out.X) * j * 0.25).Unit
							local hops = {}
							for h = 1, 3 do
								hops[h] = S.ground(P + bd * (2.5 + h * 3.2))
								S.warn(hops[h], 2, 0.6 + h * 0.25, cb)
							end
							beans[#beans + 1] = { hops = hops, seen = {} }
						end
					end
					S.say(top + UP * 2, "TRE... DUE...", cd, 0.7)
					S.anim(0.6, function(a)
						for i = 1, 3 do
							local pd = pods[i]
							if pd.p.Parent then
								local cf = CFrame.lookAt(top, top + pd.out) * CFrame.Angles(0.4 + a * 0.9, 0, 0)
								pd.p.CFrame = cf * CFrame.new(0, 0, -1.6)
							end
						end
					end)
				end, "firma")
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", top + UP * 3, { tx = "SBAM!", c = cg })
					for i = 1, #pods do
						local pd = pods[i]
						if pd.p.Parent then
							S.anim(0.12, function(a)
								if pd.p.Parent then
									pd.p.CFrame = CFrame.lookAt(top, top + pd.out) * CFrame.Angles(1.3 - a * 1.8, 0, 0) * CFrame.new(0, 0, -1.6)
								end
							end)
							S.fade(pd.p, 0.8)
						end
					end
					for b = 1, #beans do
						local bn = beans[b]
						local ball = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 0.7), color = cb, life = 2 })
						local from = top
						for h = 1, 3 do
							G.after(0.25 * (h - 1), function()
								if not (ball.Parent and S.alive(rec)) then
									return
								end
								local to = bn.hops[h]
								S.fly(ball, from + UP * 0.4, to + UP * 0.4, 0.25, (h == 1) and 2 or 2.5, function()
									if not (S.alive(rec) and u.alive) then
										return
									end
									S.fx("pop", { pos = to, r = 1.2, c = cb })
									S.hit(u, to, 2, 4 * k, { knock = 12, fx = item.fx, bag = rec, skip = bn.seen })
									local near = S.targets(u.team, to, 2)
									for n = 1, #near do
										bn.seen[near[n].u] = true
									end
									if h == 3 then
										S.fade(ball, 0.3)
									end
								end, 1)
								from = to
							end, "firma")
						end
					end
				end, "firma")
			end, "firma")
		end,
	}
end
