-- BORSA FRIGO (stella P, throw): il lancio che si apre in cubetti e bibite gelate resta. In piu' accanto al
-- nemico atterra una seconda borsa frigo, il coperchio si spalanca e i CUBETTI DI GHIACCIO scappano fuori
-- con la faccina: "FA CALDO!". Saltellano fino al nemico, "TIC TIC TIC", e gli si siedono attorno in cerchio
-- (l'avviso): "BRRR!", lui resta gelato. Poi la borsa grida "TUTTI DENTRO!" e scivola a riprenderli,
-- spazzandolo via insieme ai cubetti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local N = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(90, 170, 230)
			local cW = item.colors[2] or Color3.fromRGB(245, 245, 250)
			local c = G.fxColor(item.fx, ICE)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local B = S.ground(P + side * 7)
				local box = S.part({ size = Vector3.new(4, 2.6, 2.8), color = cB, life = L })
				local band = S.part({ size = Vector3.new(4.1, 0.4, 2.9), color = cW, life = L })
				local lid = S.part({ size = Vector3.new(4.2, 0.5, 3), color = cW, life = L })
				local cubes = {}
				for i = 1, N do
					cubes[i] = { p = S.part({ size = Vector3.new(1.1, 1.1, 1.1), color = c, mat = "Glass", transp = 0.25, life = L }), pos = B + UP * 1 }
				end
				local st = { pos = B + UP * 12, lid = 0 }
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					local cf = S.face(st.pos + UP * 1.3, -side)
					box.CFrame = cf
					band.CFrame = cf * CFrame.new(0, 0.6, 0)
					lid.CFrame = cf * CFrame.new(0, 1.3, 1.4) * CFrame.Angles(st.lid, 0, 0) * CFrame.new(0, 0, -1.5)
					for i = 1, N do
						local cu = cubes[i]
						cu.p.CFrame = CFrame.new(cu.pos) * CFrame.Angles(0, t * 2 + i, math.sin(t * 9 + i) * 0.2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.pos = (B + UP * 12):Lerp(B, a * a)
				end, function()
					S.fx("thud", { pos = B, r = 3 })
					S.anim(0.25, function(a)
						st.lid = 1.9 * S.ease.back(a)
					end)
					S.say(B + UP * 5, "FA CALDO!", c, 0.7)
				end)
				-- i cubetti saltellano fino al nemico e si mettono in cerchio
				for i = 1, N do
					local ang = (i / N) * math.pi * 2
					local goal = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3 + UP * 0.6
					G.after(0.45 + i * 0.08, function()
						local cu = cubes[i]
						local from = B + UP * 2.5
						S.anim(0.6, function(a)
							cu.pos = from:Lerp(goal, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 1.5
						end)
					end, "frigo cubetti")
				end
				S.seq({
					{ 0.7, function()
						S.say(P + UP * 4, "TIC TIC TIC", c, 0.5)
						S.warn(P, 4, 0.8, c)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BRRR!", c = c, size = 1.2 })
						S.show("sparkle", P + UP * 2, { c = ICE, n = 10 })
						local _, list = S.hit(u, P, 4, 6 * k, { knock = 0, fx = item.fx, bag = rec })
						for n = 1, #list do
							S.status(list[n].u, "freeze", 0.9)
						end
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(B + UP * 5, "TUTTI DENTRO!", cB, 0.6)
						local Q = S.ground(P - side * 8)
						S.warn(P, 3.5, 0.7, c)
						for i = 1, 2 do
							S.warn(B:Lerp(Q, i / 3), 2.5, 0.7, c)
						end
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(P - side * 8)
						local seen = {}
						local last = B
						S.anim(0.5, function(a)
							st.pos = B:Lerp(Q, S.ease.inOut(a))
							for i = 1, N do
								if (cubes[i].pos - st.pos).Magnitude < 3.5 then
									cubes[i].pos = st.pos + UP * 2.6
								end
							end
							S.sweep(u, last, st.pos, 3, 7 * k, { knock = 24, slow = 1.2, fx = item.fx, bag = rec }, seen)
							last = st.pos
						end, function()
							st.lid = 0
							S.show("label", Q + UP * 6, { tx = "SLAM!", c = cW, size = 1 })
							S.show("smoke", Q, { c = ICE, n = 5 })
						end)
					end },
					{ 3.5, function()
						for _, p in ipairs({ box, band, lid }) do
							S.fade(p, 0.3)
						end
						for i = 1, N do
							S.fade(cubes[i].p, 0.3)
						end
					end },
				})
			end, "borsa_frigo")
		end,
	}
end
