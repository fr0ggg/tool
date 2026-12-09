-- CAPPELLONE (stella Q, summon): dai fiori del cappello escono le farfalle che confondono, come sempre. In piu'
-- il CAPPELLONE a tesa larga ti vola via di testa e si posa davanti al nemico: la tesa si divide in due e
-- diventa un paio di ALI, i fiori fanno da antenne: "SONO UNA FARFALLA!". Alza le ali piano piano,
-- "FRUUU..." (il cerchio e' l'avviso), poi un gran battito d'ali soffia via il nemico tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local YELLOW = Color3.fromRGB(255, 220, 80)
	local STRAW = Color3.fromRGB(240, 225, 180)

	return {
		onSpawn = function(rec)
			G.after(0.25, function()
				if not S.alive(rec) then
					return
				end
				local u = S.owner(rec)
				local e = u and u.alive and S.enemy(u, 60)
				if not e then
					return
				end
				local item = rec.item
				local k = S.mul(item)
				local cP = item.colors[1] or PINK
				local cY = item.colors[2] or YELLOW
				local c = G.fxColor(item.fx, cP)
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local Q = P - d * 6 + UP * 4
				local L = 3.6
				local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = STRAW, mat = "Fabric", life = L })
				local crown = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 3.4, 3.4), color = STRAW, mat = "Fabric", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.6, 3.6), color = cP, life = L })
				local wings, ant = {}, {}
				for i = 1, 4 do
					local big = i <= 2
					wings[i] = S.part({ size = Vector3.new(big and 4.6 or 3, 0.25, big and 3.6 or 2.6), color = big and STRAW or cP, mat = "Fabric", transp = 1, life = L })
				end
				for i = 1, 2 do
					ant[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i == 1) and cY or cP, transp = 1, life = L })
				end
				-- pos: centro del cappello; ali: 0 tesa intera, 1 ali aperte; flap: angolo delle ali
				local st = { pos = G.pos(u) + UP * 4, ali = 0, flap = 0 }
				S.loop(function(dt, t)
					if not crown.Parent then
						return false
					end
					local base = CFrame.lookAt(st.pos, st.pos + d)
					local s = 1 - st.ali
					brim.Size = Vector3.new(0.3, 7 * s + 0.01, 7 * s + 0.01)
					brim.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
					crown.CFrame = base * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
					band.CFrame = base * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local fl = st.flap + math.sin(t * 9) * 0.15 * st.ali
					for i = 1, 4 do
						local side = (i % 2 == 1) and 1 or -1
						local big = i <= 2
						local wgt = wings[i]
						wgt.Transparency = (st.ali > 0.05) and 0.05 or 1
						wgt.CFrame = base * CFrame.new(side * 1.4, 0.6, big and -0.6 or 1.4) * CFrame.Angles(0, 0, side * fl)
							* CFrame.new(side * (big and 2.3 or 1.5) * st.ali, 0, 0)
					end
					for i = 1, 2 do
						local side = (i == 1) and 1 or -1
						ant[i].Transparency = (st.ali > 0.05) and 0 or 1
						ant[i].CFrame = base * CFrame.new(side * 0.9, 3.4 + math.sin(t * 6 + i) * 0.2, -1.4)
					end
					return S.alive(rec)
				end, L)
				S.say(crown, "VOLA VIA, CAPPELLO!", cY, 0.6)
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(Q, S.ease.inOut(a)) + UP * 2 * math.sin(a * math.pi)
				end)
				S.seq({
					{ 0.6, function()
						S.anim(0.4, function(a)
							st.ali = S.ease.back(a)
						end)
						S.show("sparkle", Q, { c = cP, c2 = cY, n = 10 })
						S.say(Q + UP * 4, "SONO UNA FARFALLA!", cP, 0.8)
					end },
					{ 1.1, function()
						S.warn(P, 5, 0.9, c)
						S.say(Q + UP * 5, "FRUUU...", STRAW, 0.7)
						S.anim(0.8, function(a)
							st.flap = 1.1 * S.ease.out(a)
						end)
					end },
					{ 2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.flap = 1.1 - 1.8 * a
						end)
						S.show("label", P + UP * 7, { tx = "FRUUU!", c = cP, size = 1.3 })
						S.show("confetti", P + UP * 3, { c = cP, c2 = cY, n = 16 })
						S.fx("cone", { c = c, dir = d, from = Q, range = 12 })
						local _, list = S.hit(u, P, 5, 9 * k, { knock = 32, up = 8, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.5, 1, u)
						end
					end },
					{ 2.3, function()
						local p0 = st.pos
						S.anim(1, function(a)
							st.pos = p0 + UP * 9 * a - d * 3 * a
						end)
					end },
					{ 3, function()
						S.fade(crown, 0.5)
						S.fade(band, 0.5)
						S.fade(brim, 0.5)
						for i = 1, 4 do
							S.fade(wings[i], 0.5)
						end
						for i = 1, 2 do
							S.fade(ant[i], 0.5)
						end
					end },
				})
			end, "cappellone_fiori")
		end,
	}
end
