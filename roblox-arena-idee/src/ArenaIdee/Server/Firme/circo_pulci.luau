-- CIRCO DELLE PULCI (stella M, summon): le otto pulci ammaestrate saltano e pizzicano come sempre. In piu'
-- spunta la CARROZZINA DORATA del loro numero, che parte da sola verso il nemico... ma sopra vola una
-- grande lente d'ingrandimento e dentro si vedono tre pulcine che la tirano saltellando: "TIRATE, PULCI!".
-- Arrivata da lui (cerchio d'avviso) la carrozzina lo tampona, "PIC!", poi le pulcine gli saltano addosso
-- e gli fanno il SOLLETICO ("IH IH IH!"): lui ride confuso. Inchino finale, con la bandierina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local GLASS = Color3.fromRGB(190, 230, 255)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cF = item.colors[1] or Color3.fromRGB(110, 70, 40)
			local cR = item.colors[2] or Color3.fromRGB(200, 40, 60)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 150, 200))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				A = A + d * 3
				local stop = P - d * 2.4
				local T = 3.4
				local cart = S.part({ size = Vector3.new(1.6, 1.1, 2.2), color = GOLD, mat = "Metal", life = T })
				local seat = S.part({ size = Vector3.new(1.4, 0.8, 0.8), color = cR, mat = "Fabric", life = T })
				local flag = S.part({ size = Vector3.new(0.08, 0.6, 0.9), color = cR, life = T })
				local wheels = {}
				for i = 1, 4 do
					wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = cR, life = T })
				end
				local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.4, 3.4), color = GLASS, mat = "Glass", transp = 0.55, life = T })
				local rimL = S.part({ size = Vector3.new(0.3, 0.3, 2.2), color = GOLD, mat = "Metal", life = T })
				local fleas = {}
				for i = 1, 3 do
					fleas[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.3, 0.45), color = cF, life = T })
				end
				local st = { pos = A, jump = false, bow = 0 }
				S.loop(function(dt, t)
					if not cart.Parent then
						return false
					end
					local b = CFrame.lookAt(st.pos + UP * 0.9, st.pos + UP * 0.9 + d)
					cart.CFrame = b
					seat.CFrame = b * CFrame.new(0, 0.8, 0.5)
					flag.CFrame = b * CFrame.new(0, 1.3 - st.bow * 0.4, 0.9) * CFrame.Angles(math.sin(t * 9) * 0.3, 0, 0)
					for i = 1, 4 do
						wheels[i].CFrame = b * CFrame.new((i <= 2) and -0.85 or 0.85, -0.5, (i % 2 == 1) and -0.7 or 0.7) * CFrame.Angles(-t * 8, 0, 0)
					end
					local front = st.pos + d * 2
					if not st.jump then
						for i = 1, 3 do
							local off = Vector3.new(-d.Z, 0, d.X) * (i - 2) * 0.5
							local hop = math.abs(math.sin(t * 14 + i * 1.7)) * 0.5
							fleas[i].CFrame = CFrame.lookAt(front + off + UP * (0.2 + hop), front + off + UP * (0.2 + hop) + d)
						end
					end
					local lp = front + UP * 2.6
					lens.CFrame = CFrame.lookAt(lp, lp + d) * CFrame.Angles(-0.5, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					rimL.CFrame = CFrame.lookAt(lp - d * 2.7, lp)
					return t < T
				end, T)
				S.fx("poof", { c = GOLD, pos = A + UP, r = 2 })
				S.say(lens, "TIRATE, PULCI!", GOLD, 0.8)
				S.anim(1.1, function(a)
					st.pos = A:Lerp(stop, S.ease.inOut(a))
				end)
				S.seq({
					{ 0.5, function()
						S.warn(P, 4, 0.9, c)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "PIC!", c = GOLD, size = 1.1 })
						S.fx("pop", { c = GOLD, pos = P + UP, r = 3 })
						S.hit(u, P, 4, 6 * k, { knock = 10, fx = item.fx, bag = rec })
						st.jump = true
						for i = 1, 3 do
							S.fly(fleas[i], fleas[i].Position, P + UP * (2.5 + i * 0.4), 0.3, 2)
						end
						S.warn(P, 3.6, 0.6, c)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 5, "IH IH IH!", c, 0.8)
						S.show("glyphs", P + UP * 3, { tx = "~", c = c, n = 6, mode = "orbit" })
						local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 3, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.6, 1, u)
						end
					end },
					{ 2.35, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 3.6, 2 * k, { knock = 6, up = 6, fx = item.fx, bag = rec })
						end
						for i = 1, 3 do
							if fleas[i].Parent then
								S.fly(fleas[i], fleas[i].Position, st.pos + d * 1.2 + UP * 1.2, 0.35, 2)
							end
						end
					end },
					{ 2.75, function()
						st.bow = 1
						S.show("label", st.pos + UP * 3, { tx = "TA-DAN!", c = GOLD, size = 0.8 })
						for _, p in ipairs({ cart, seat, flag, lens, rimL, wheels[1], wheels[2], wheels[3], wheels[4], fleas[1], fleas[2], fleas[3] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "circo pulci")
		end,
	}
end
