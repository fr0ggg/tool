-- MARCHINGEGNO (stella I, strike): davanti a te si monta una reazione a catena. Una biglia scende dallo
-- scivolo ("TIC TAC..."), cade sull'altalena, l'altalena fa volare una palla da bowling fino alla TORRE DI
-- CASSE che e' spuntata accanto al nemico. "TOC!": la torre traballa ("OH OH..."), per terra si accende la
-- striscia dove cadra' e poi crolla tutta di lato sul nemico: "CRAAASH!", casse che rimbalzano dappertutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local COPPER = Color3.fromRGB(200, 120, 70)
	local DARK = Color3.fromRGB(40, 40, 50)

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
			local wood = item.colors[2] or WOOD
			local copper = item.colors[1] or COPPER
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
			local d0 = dir or S.dir(u)
			local O = S.ground(G.pos(u) + d0 * 3)
			local L = 4.2
			-- ingranaggio, scivolo, biglia, fulcro e asse dell'altalena
			local gear = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = copper, mat = "Metal", life = L,
				cf = S.face(O - d0 * 1.5 + UP * 3.4, d0) })
			local ramp = S.part({ shape = "Wedge", size = Vector3.new(1.4, 2.2, 4), color = wood, mat = "Wood", life = L,
				cf = S.face(O + UP * 1.1, d0) })
			local marble = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(80, 200, 255), mat = "Glass", life = L })
			local Fc = O + d0 * 4.6 + UP * 1.1
			S.part({ shape = "Wedge", size = Vector3.new(1, 1.1, 1.2), color = copper, mat = "Metal", life = L, cf = S.face(Fc - UP * 0.55, d0) })
			local plank = S.part({ size = Vector3.new(1, 0.25, 5.4), color = wood, mat = "Wood", life = L })
			local bowl = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = DARK, life = L })
			local st = { tilt = -0.3 }
			local function seesaw()
				local cf = S.face(Fc, d0) * CFrame.Angles(st.tilt, 0, 0)
				plank.CFrame = cf
				return cf
			end
			bowl.CFrame = seesaw() * CFrame.new(0, 0.9, -2.2)
			S.spin(gear, 3, 2, "x")
			S.say(gear, "TIC TAC...", copper, 0.9)
			local P, side, pivot, crates = nil, nil, nil, {}
			local function tower(th)
				local cf0 = CFrame.lookAt(pivot, pivot + d0) * CFrame.Angles(0, 0, th)
				for i = 1, #crates do
					if crates[i].Parent then
						crates[i].CFrame = cf0 * CFrame.new(1.2, 1.2 + 2.4 * (i - 1), 0)
					end
				end
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (O + d0 * 16))
					local d = G.flatDir(O, P)
					if d.Magnitude > 0.1 then
						d0 = d
					end
					side = CFrame.lookAt(P, P + d0).RightVector
					pivot = P + side * 3.8
					for i = 1, 4 do
						crates[i] = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = (i % 2 == 0) and wood or copper, mat = "Wood", life = L })
					end
					tower(0)
					S.fx("build", { c = wood, pos = pivot + side * 1.2, r = 2 })
					-- la striscia dove cadra' la torre (avviso che resta acceso fino al crollo)
					S.part({ size = Vector3.new(3, 0.1, 9.6), color = c, neon = true, transp = 0.5, life = 2.1,
						cf = CFrame.lookAt(pivot - side * 4.8 + UP * 0.08, pivot - side * 9.6 + UP * 0.08) })
					S.warn(P, 3, 2, c)
					-- la biglia scende dallo scivolo
					local A = O - d0 * 1.8 + UP * 2.6
					local B = O + d0 * 2.2 + UP * 0.6
					S.anim(0.45, function(a)
						marble.CFrame = CFrame.new(A:Lerp(B, a * a))
					end, function()
						S.fly(marble, B, Fc - d0 * 2.4 + UP * 1.3, 0.2, 1)
					end)
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", Fc + UP * 3, { tx = "TIC!", c = copper, size = 0.8 })
					S.anim(0.15, function(a)
						st.tilt = -0.3 + 0.6 * a
						seesaw()
					end)
					local from = bowl.Position
					local to = pivot + side * 1.2 + UP * 1.2
					S.fly(bowl, from, to, 0.7, 9, function()
						S.show("label", to + UP * 3, { tx = "TOC!", c = c, size = 1 })
						S.fx("pop", { c = DARK, pos = to, r = 1.5 })
						S.remove(bowl)
					end, 2)
				end },
				{ 1.6, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.say(pivot + UP * 11, "OH OH...", c, 0.7)
					S.anim(0.3, function(a)
						tower(-0.1 * math.sin(a * math.pi * 3))
					end, function()
						S.anim(0.45, function(a)
							tower(math.pi / 2 * a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "CRAAASH!", c = c, size = 1.4 })
							S.shake(P, 1.2)
							S.fx("quake", { pos = P, r = 8 })
							S.show("props", P + UP * 2, { mode = "cube", c = wood, c2 = copper, n = 10 })
							S.line(u, pivot - side * 0.5, pivot - side * 9.6, 1.8, 14 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = rec })
							for i = 1, #crates do
								S.fade(crates[i], 0.7)
							end
							S.fade(plank, 0.6)
							S.fade(ramp, 0.6)
							S.fade(gear, 0.6)
							S.fade(marble, 0.6)
						end)
					end)
				end },
			})
		end,
	}
end
