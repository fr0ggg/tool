-- FORMICA TESSITRICE (stella N, build): il fortino di foglie cucite si costruisce come sempre. In piu' dal
-- fortino parte una CATENA DI FORMICHE che si tengono per le zampe fino al nemico: ai suoi lati spuntano
-- due foglie enormi e le formiche "TIRA! TIRA!" le chiudono sopra di lui come una tenda (il cerchio e'
-- l'avviso). "CUCITO!": una cucitura bianca di seta lo tiene dentro. Ma la seta non regge: "STRAPP!", le
-- foglie si riaprono di scatto come una molla e lo sparano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ANT = Color3.fromRGB(150, 70, 30)
	local SILK = Color3.fromRGB(250, 250, 240)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cL = item.colors[1] or Color3.fromRGB(80, 160, 60)
			local cL2 = item.colors[2] or Color3.fromRGB(150, 220, 110)
			local c = G.fxColor(item.fx, cL2)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local F = S.ground(spot or G.pos(u))
				local P = S.ground(e and G.pos(e) or (F + dir * 14))
				local d = G.flatDir(F, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.3
				local leaves, ants, stitch = {}, {}, {}
				for i = 1, 2 do
					leaves[i] = S.part({ size = Vector3.new(5.2, 0.3, 6.5), color = (i == 1) and cL or cL2, mat = "Grass", life = L })
				end
				for i = 1, N do
					ants[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = ANT, life = L })
				end
				for i = 1, 4 do
					stitch[i] = S.part({ size = Vector3.new(0.25, 0.25, 1.4), color = SILK, neon = true, transp = 1, life = L })
				end
				-- ang = quanto sono chiuse le foglie (0 piatte, 0.95 tenda chiusa), chain = quanto e' lunga la catena
				local st = { ang = 0, chain = 0 }
				S.loop(function(dt, t)
					if not leaves[1].Parent then
						return false
					end
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						local inward = -side * s
						local H = P + side * s * 3.2 + UP * 0.2
						local vx = inward * math.cos(st.ang) + UP * math.sin(st.ang)
						local vy = -inward * math.sin(st.ang) + UP * math.cos(st.ang)
						leaves[i].CFrame = CFrame.fromMatrix(H + vx * 2.6, vx, vy)
					end
					local A = F + d * 2
					local B = P - d * 3.5
					for i = 1, N do
						local f = (i / N) * st.chain
						local wig = math.sin(t * 12 + i) * 0.25
						ants[i].CFrame = CFrame.new(A:Lerp(B, f) + side * wig + UP * (0.4 + math.abs(math.sin(t * 10 + i)) * 0.3))
					end
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.chain = a
				end)
				S.say(F + UP * 5, "TIRA! TIRA!", ANT, 0.9)
				S.warn(P, 3.5, 1.1, c)
				S.seq({
					{ 0.4, function()
						S.anim(0.7, function(a)
							st.ang = 0.95 * S.ease.inOut(a)
						end)
					end },
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 4 do
							stitch[i].Transparency = 0
							stitch[i].CFrame = S.face(P + UP * 4.3 + d * (i - 2.5) * 1.5, side) * CFrame.Angles(0, (i % 2 == 0) and 0.7 or -0.7, 0)
						end
						S.show("label", P + UP * 8, { tx = "CUCITO!", c = SILK, size = 1.1 })
						S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
						S.warn(P, 4.5, 0.7, c)
					end },
					{ 1.5, function()
						S.say(P + UP * 7, "...CRIC... CRAC...", SILK, 0.5)
						S.anim(0.3, function(a)
							st.ang = 0.95 + math.sin(a * 30) * 0.05
						end)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 4 do
							S.fly(stitch[i], stitch[i].Position, stitch[i].Position + UP * 4 + d * (i - 2.5) * 3, 0.4, 2, nil, 2)
							S.fade(stitch[i], 0.4)
						end
						S.show("label", P + UP * 8, { tx = "STRAPP!", c = cL2, size = 1.4 })
						S.show("props", P + UP * 2, { mode = "wedge", c = cL, c2 = cL2, n = 8 })
						S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 28, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.ang = 0.95 * (1 - S.ease.elastic(a)) - 0.1 * a
						end)
						S.anim(0.5, function(a)
							st.chain = 1 - a
						end)
					end },
					{ 2.8, function()
						S.fade(leaves[1], 0.4)
						S.fade(leaves[2], 0.4)
					end },
				})
			end, "tessitrice catena")
		end,
	}
end
