-- FRUTTETO (stella Q, strike): scuoti gli alberi e la frutta matura piove in testa ai nemici, come sempre.
-- In piu' tra te e il nemico spunta un FILARE di quattro alberelli da frutto. Una mela gigante passa di
-- albero in albero: ogni alberello si piega all'indietro come una catapulta e la lancia al vicino, "TUA!",
-- "TUA!", "TUA!" (la striscia e il cerchio sono l'avviso). L'ultimo la scaglia sul nemico: "BONK!", e la
-- mela si spacca in tante melette che rimbalzano tutt'attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(120, 80, 45)
	local LEAF = Color3.fromRGB(70, 160, 60)
	local RED = Color3.fromRGB(220, 40, 40)
	local NT = 4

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
			local cR = item.colors[1] or RED
			local cL = item.colors[2] or LEAF
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = G.pos(u)
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local dist = Vector3.new(P.X - A.X, 0, P.Z - A.Z).Magnitude
				local step = math.max(2.2, (dist - 8) / (NT - 1))
				local L = 3.9
				local T, trunk, crown, st = {}, {}, {}, { sink = 5, bend = {} }
				for i = 1, NT do
					T[i] = S.ground(A + d * (3 + (i - 1) * step))
					trunk[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.6, 0.6), color = BARK, mat = "Wood", life = L })
					crown[i] = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cL, mat = "Grass", life = L })
					st.bend[i] = 0
				end
				local function top(i)
					return (CFrame.lookAt(T[i], T[i] + d) * CFrame.Angles(st.bend[i], 0, 0) * CFrame.new(0, 3.6 - st.sink, 0)).Position
				end
				S.loop(function(dt, t)
					if not trunk[1].Parent then
						return false
					end
					for i = 1, NT do
						local F = CFrame.lookAt(T[i], T[i] + d) * CFrame.Angles(st.bend[i] + math.sin(t * 3 + i) * 0.03, 0, 0) * CFrame.new(0, -st.sink, 0)
						trunk[i].CFrame = F * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
						crown[i].CFrame = F * CFrame.new(0, 3.6, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.sink = 5 * (1 - S.ease.back(a))
				end)
				S.fx("uproot", { pos = T[2], r = 3 })
				local mid = (A + P) / 2 + UP * 0.1
				S.part({ size = Vector3.new(2.5, 0.1, dist), cf = CFrame.lookAt(mid, mid + d), color = c, neon = true, transp = 0.6, life = 1.6 })
				local apple = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cR, life = L })
				apple.CFrame = CFrame.new(T[1] + UP * 5.5)
				S.say(T[1] + UP * 7, "PRONTI? PASSA!", cL, 0.6)
				local Q = P
				for i = 1, NT do
					local t0 = 0.45 + (i - 1) * 0.45
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.22, function(a)
							st.bend[i] = 0.6 * S.ease.out(a)
						end, function()
							S.anim(0.25, function(a)
								st.bend[i] = 0.6 - 1.0 * S.ease.elastic(a) + 0.4 * a
							end)
							local from = apple.Position
							if i < NT then
								S.show("label", from + UP * 2.5, { tx = "TUA!", c = cR, size = 0.8 })
								S.fly(apple, from, top(i + 1) + UP * 1.9, 0.3, 3)
							else
								S.say(from + UP * 2, "AL VOLO!", cR, 0.5)
								S.fly(apple, from, Q + UP * 1, 0.4, 6)
							end
						end)
					end, "frutteto passa")
				end
				-- l'ultimo lancio: avviso sul punto d'arrivo (fermo)
				G.after(1.45, function()
					Q = S.ground((e and e.alive) and G.pos(e) or P)
					S.warn(Q, 4, 1.0, c)
				end, "frutteto avviso")
				G.after(2.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", Q + UP * 6, { tx = "BONK!", c = cR, size = 1.3 })
					S.fx("pop", { c = cR, pos = Q + UP, r = 3 })
					S.hit(u, Q, 4, 10 * k, { stun = 0.6, knock = 8, fx = item.fx, bag = rec })
					apple.Transparency = 1
					for j = 1, 6 do
						local a = j * math.pi / 3
						local m = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = (j % 2 == 0) and cR or cL, cf = CFrame.new(Q + UP), life = 1.2 })
						S.fly(m, Q + UP, S.ground(Q + Vector3.new(math.cos(a), 0, math.sin(a)) * 6.5) + UP * 0.4, 0.5, 3)
					end
					S.warn(Q, 7, 0.55, c)
				end, "frutteto bonk")
				G.after(3.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", Q + UP * 5, { tx = "TIC TOC TUC!", c = cL, size = 0.8 })
					S.hit(u, Q, 7, 4 * k, { knock = 12, fx = item.fx, bag = rec })
					for i = 1, NT do
						S.fade(trunk[i], 0.4)
						S.fade(crown[i], 0.4)
					end
				end, "frutteto melette")
			end, "frutteto")
		end,
	}
end
