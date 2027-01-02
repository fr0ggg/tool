-- RUOTA DI PIETRA (stella R, throw): la ruota di pietra che rotola e schiaccia resta. In piu' arriva il
-- PROTOTIPO, la primissima ruota della storia... ma e' QUADRATA! Si ribalta goffa verso il nemico,
-- "TUNC! TUNC!", e l'ultimo ribaltone gli cade addosso: "TONF!". "MMH... TROPPI SPIGOLI": uno scalpello
-- la smussa, "TIC! TAC! TIC!", gli spigoli saltano via e diventa finalmente tonda: "ECCO, ROTONDA!".
-- E parte rotolando a tutta velocita' sopra di lui lungo la corsia d'avviso: "INVENTATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 145, 135)
	local DARK = Color3.fromRGB(95, 90, 85)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or STONE
				local cD = item.colors[2] or DARK
				local c = G.fxColor(item.fx, Color3.fromRGB(200, 170, 110))
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local S0 = O + d * 3
				local D = math.max(6, (Vector3.new(P.X, 0, P.Z) - Vector3.new(S0.X, 0, S0.Z)).Magnitude)
				local step = D / 3
				local side = math.clamp(step, 2.5, 5) * (item.size or 1)
				local L = 3.9
				local cube = S.part({ size = Vector3.new(side, side, side), color = cS, mat = "Slate", life = L })
				local st = { base = S0, th = 0 }
				local face = CFrame.lookAt(Vector3.new(), d)
				local function putCube()
					if not cube.Parent then
						return
					end
					local h = step / 2
					local edge = st.base + d * h
					local th = st.th
					local r = d * (-h * math.cos(th) + h * math.sin(th)) + UP * (h * math.cos(th) + h * math.sin(th))
					cube.CFrame = CFrame.new(edge + r + UP * (side / 2 - h)) * face * CFrame.Angles(-th, 0, 0)
				end
				putCube()
				S.say(cube, "LA PRIMA RUOTA!", cS, 0.7)
				S.warn(P, 3.5, 1.2, c)
				local function flop(t0, i)
					G.after(t0, function()
						if not (S.alive(rec) and cube.Parent) then
							return
						end
						S.anim(0.22, function(a)
							st.th = (math.pi / 2) * a * a
							putCube()
						end, function()
							st.base = S0 + d * (step * i)
							st.th = 0
							putCube()
							S.fx("thud", { pos = st.base, r = 2 })
							if i < 3 then
								S.show("label", st.base + UP * (side + 2), { tx = "TUNC!", c = cS, size = 0.8 })
							elseif u.alive then
								S.show("label", P + UP * 6, { tx = "TONF!", c = cD, size = 1.3 })
								S.shake(P, 1)
								S.hit(u, P, 3.5, 6 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
							end
						end)
					end, "ruota quadrata")
				end
				flop(0.3, 1)
				flop(0.65, 2)
				flop(1.0, 3)
				local E = P + d * 12
				S.seq({
					{ 1.35, function()
						S.say(cube, "MMH... TROPPI SPIGOLI", Color3.new(1, 1, 1), 0.7)
						for i = 0, 3 do
							S.warn(P + d * (3 * i), 3, 1.2, c)
						end
					end },
					{ 1.6, function()
						local words = { "TIC!", "TAC!", "TIC!" }
						for i = 1, 3 do
							G.after((i - 1) * 0.2, function()
								if not cube.Parent then
									return
								end
								local corner = cube.Position + UP * (side / 2) + Vector3.new(-d.Z, 0, d.X) * ((i == 2) and side / 2 or -side / 2)
								S.show("label", corner + UP * 2, { tx = words[i], c = cS, size = 0.8 })
								S.show("props", corner, { c = cD, n = 4, mode = "wedge", dur = 0.5 })
							end, "ruota scalpello")
						end
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if cube.Parent then
							cube:Destroy()
						end
						local R = side * 0.6
						local wheel = S.part({ shape = "Cylinder", size = Vector3.new(side * 0.55, R * 2, R * 2), color = cS, mat = "Slate", life = 1.6 })
						local hub = S.part({ shape = "Cylinder", size = Vector3.new(side * 0.6, R * 0.5, R * 0.5), color = cD, mat = "Slate", life = 1.6 })
						S.say(P + UP * (R * 2 + 2), "ECCO, ROTONDA!", cS, 0.6)
						S.fx("poof", { c = cS, pos = P + UP * R, r = 2 })
						local seen = {}
						local A = P - d * 1
						local last = A
						S.anim(0.6, function(a)
							local p = A:Lerp(E, a)
							local cf = CFrame.new(p + UP * R) * face * CFrame.Angles(-a * 10, 0, 0)
							if wheel.Parent then
								wheel.CFrame = cf
								hub.CFrame = cf
							end
							if S.alive(rec) and u.alive then
								S.sweep(u, last + UP * 2, p + UP * 2, R + 0.5, 8 * k, { knock = 24, up = 6, fx = item.fx, bag = rec }, seen)
							end
							last = p
						end, function()
							S.say(E + UP * 4, "INVENTATA!", cS, 0.6)
							S.fade(wheel, 0.3)
							S.fade(hub, 0.3)
						end)
					end },
				})
			end, "ruota_di_pietra")
		end,
	}
end
