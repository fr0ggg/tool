-- CROQUEMBOUCHE (stella P, build): la torre di bigne' da cui sorvegli l'arena resta. In piu' accanto a te
-- sale una piramide di bigne' dorati e un filo di caramello ci gira attorno: "FILO D'ORO!". Poi i bigne'
-- saltano via dalla cima uno alla volta e piovono attorno al nemico, "POP! POP!" (ogni cerchietto avvisa).
-- Il filo di caramello vola sopra di lui e diventa una GABBIA DI ZUCCHERO che lo chiude dentro, finche'
-- "CROC!": la gabbia si spezza in mille briciole lucide.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PUFF = Color3.fromRGB(225, 170, 95)
	local CARAMEL = Color3.fromRGB(240, 175, 50)
	-- i bigne' della piramide: anello (raggio, altezza, quanti)
	local LAYERS = { { 2.2, 0.9, 4 }, { 1.4, 2.4, 3 }, { 0.7, 3.8, 2 }, { 0, 5.1, 1 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PUFF
			local cK = item.colors[2] or CARAMEL
			local c = G.fxColor(item.fx, cK)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local A = S.ground(G.pos(u) + side * 5)
			local L = 4.4
			local puffs = {}
			for li = 1, #LAYERS do
				local ly = LAYERS[li]
				for j = 1, ly[3] do
					local a = j * math.pi * 2 / ly[3] + li
					local home = A + UP * ly[2] + Vector3.new(math.cos(a), 0, math.sin(a)) * ly[1]
					local p = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.4, 1.5), color = cP, life = L })
					p.CFrame = CFrame.new(home - UP * 6)
					puffs[#puffs + 1] = { p = p, home = home }
				end
			end
			local rings = {}
			for i = 1, 3 do
				rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 5, 5), color = cK, neon = true, transp = 0.2, life = L })
			end
			local st = { rise = 0, cage = nil, cageS = 1, on = true }
			S.loop(function(dt, t)
				if not (st.on and rings[1].Parent) then
					return false
				end
				for i = 1, #puffs do
					local q = puffs[i]
					if not q.gone then
						q.p.CFrame = CFrame.new(q.home - UP * 6 * (1 - st.rise))
					end
				end
				for i = 1, 3 do
					local ctr = st.cage or (A + UP * (1 + i * 1.5))
					local s = (st.cage and 6.5 or (5.2 - i * 1.1)) * st.cageS
					rings[i].Size = Vector3.new(0.15, s, s)
					local tilt = st.cage and (i * math.pi / 3) or 0.3
					rings[i].CFrame = CFrame.new(ctr + UP * (st.cage and 3 or 0)) * CFrame.Angles(0, t * 4 + i * 2, tilt) * CFrame.Angles(0, 0, math.pi / 2)
				end
				return S.alive(rec)
			end, L)
			S.anim(0.4, function(a)
				st.rise = S.ease.back(a)
			end)
			S.say(A + UP * 7.5, "FILO D'ORO!", cK, 0.8)
			G.after(0.35, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				-- quattro bigne' dalla cima: 3 attorno al nemico, l'ultimo dritto su di lui
				local spots = { P + side * 3, P - side * 3, P + dir * 3, P }
				for n = 1, 4 do
					local q = puffs[#puffs - n + 1]
					local to = spots[n]
					G.after(0.1 + (n - 1) * 0.2, function()
						if not (S.alive(rec) and q.p.Parent) then
							return
						end
						q.gone = true
						S.warn(to, 2.6, 0.6, c)
						S.fly(q.p, q.p.Position, to + UP * 0.7, 0.6, 7, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", to + UP * 4, { tx = "POP!", c = cP, size = 0.9 })
							S.show("props", to + UP, { mode = "ball", c = cP, c2 = cK, n = 4, size = 0.5 })
							S.hit(u, to, 2.6, 3 * k, { knock = 5, fx = item.fx, bag = rec })
							S.fade(q.p, 0.2)
						end, 1)
					end, "croquembouche bigne")
				end
				S.seq({
					{ 1.0, function()
						if not S.alive(rec) then
							return
						end
						-- la gabbia va dove il nemico e' adesso (poi resta ferma: avviso e colpo nello stesso punto)
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						st.cage = P
						st.cageS = 0.3
						S.anim(0.6, function(a)
							st.cageS = 0.3 + 0.7 * S.ease.out(a)
						end)
						S.warn(P, 3.5, 0.6, c)
						S.say(P + UP * 8, "GABBIA DI ZUCCHERO!", cK, 0.8)
					end },
					{ 1.6, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
							S.warn(P, 4.5, 0.75, c)
						end
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CROC!", c = cK, size = 1.5 })
						S.show("sparkle", P + UP * 3, { c = cK, n = 14 })
						S.show("props", P + UP * 3, { mode = "wedge", c = cK, n = 10, size = 0.4 })
						S.hit(u, P, 4.5, 8 * k, { knock = 16, up = 8, fx = item.fx, bag = rec })
						for i = 1, 3 do
							S.fade(rings[i], 0.2)
						end
					end },
					{ 2.9, function()
						for i = 1, #puffs do
							if not puffs[i].gone then
								S.fade(puffs[i].p, 0.4)
							end
						end
					end },
					{ 3.5, function()
						st.on = false
					end },
				})
			end, "croquembouche")
		end,
	}
end
