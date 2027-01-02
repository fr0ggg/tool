-- TOMBOLA (stella G, strike): accanto a te compare il cestello della tombola che gira "GIRA, GIRA!".
-- Ne saltano fuori tre palline numerate, una alla volta: ognuna vola sul nemico (cerchio d'avviso) e
-- gli rimbalza in testa col suo numero, mentre il cestello annuncia "AMBO!" e "TERNO!". Alla fine
-- "TOMBOLA!": dal cielo cade di piatto una cartella gigante proprio sopra di lui, tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 40)
	local CREAM = Color3.fromRGB(250, 245, 225)
	local BRASS = Color3.fromRGB(210, 170, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or RED)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local C = S.ground(G.pos(u) + side * 4 + dir * 1) + UP * 3
			local drum = S.part({ shape = "Cylinder", size = Vector3.new(3, 3.4, 3.4), color = BRASS, mat = "ForceField", life = 4.5 })
			local rimA = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.6, 3.6), color = c, mat = "Metal", life = 4.5 })
			local rimB = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.6, 3.6), color = c, mat = "Metal", life = 4.5 })
			local crank = S.part({ size = Vector3.new(0.3, 2, 0.3), color = BRASS, mat = "Metal", life = 4.5 })
			local stand = S.part({ size = Vector3.new(0.5, 3, 3), color = Color3.fromRGB(110, 70, 40), mat = "Wood", life = 4.5, cf = S.face(C - UP * 1.5, side) })
			local st = { ang = 0, speed = 3 }
			S.loop(function(dt)
				if not (S.alive(rec) and drum.Parent) then
					return false
				end
				st.ang = st.ang + st.speed * dt
				local base = S.face(C, side) * CFrame.Angles(0, math.rad(90), 0)
				drum.CFrame = base * CFrame.Angles(st.ang, 0, 0)
				rimA.CFrame = base * CFrame.new(1.6, 0, 0) * CFrame.Angles(st.ang, 0, 0)
				rimB.CFrame = base * CFrame.new(-1.6, 0, 0) * CFrame.Angles(st.ang, 0, 0)
				crank.CFrame = base * CFrame.new(2, 0, 0) * CFrame.Angles(st.ang, 0, 0) * CFrame.new(0, 0.9, 0)
				return true
			end, 4.4)
			S.say(drum, "GIRA, GIRA!", c, 0.8)
			S.anim(0.6, function(a)
				st.speed = 3 + 15 * a
			end)
			local calls = { "", "AMBO!", "TERNO!" }
			local E
			local function target()
				if not (E and E.alive) then
					E = S.enemy(u, 55)
				end
				return S.ground(E and G.pos(E) or (G.pos(u) + dir * 18))
			end
			for i = 1, 3 do
				G.after(0.3 + i * 0.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local P = target()
					local num = math.random(1, 90)
					S.warn(P, 2.8, 0.6, c)
					local b = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = CREAM, life = 1.4 })
					S.say(b, tostring(num), RED, 1)
					S.fly(b, C + UP * 1.5, P + UP * 0.8, 0.6, 10, function()
						S.show("label", P + UP * 5, { tx = tostring(num), c = RED, size = 1 })
						S.hit(u, P, 2.8, 4 * k, { knock = 12, up = 12, fx = item.fx, bag = rec })
						S.fly(b, P + UP * 0.8, P + UP * 0.8 + dir * 4, 0.4, 4)
						S.fade(b, 0.4)
						if calls[i] ~= "" then
							S.say(drum, calls[i], c, 0.6)
						end
					end)
				end, "tombola")
			end
			-- TOMBOLA! la cartella gigante
			G.after(1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local P = target()
				S.warn(P, 4.5, 0.7, RED)
				st.speed = 2
				local card = S.part({ size = Vector3.new(9, 0.4, 6), color = CREAM, mat = "SmoothPlastic", life = 2.2 })
				local frame = S.part({ size = Vector3.new(9.4, 0.3, 6.4), color = c, life = 2.2 })
				local function putCard(y, tilt)
					if card.Parent then
						card.CFrame = S.face(P + UP * y, dir) * CFrame.Angles(math.rad(tilt), 0, 0)
						frame.CFrame = card.CFrame * CFrame.new(0, -0.1, 0)
					end
				end
				S.anim(0.7, function(a)
					putCard(30 - 22 * a, 60 * (1 - a))
				end, function()
					S.anim(0.12, function(a)
						putCard(8 - 7.7 * a, 0)
					end, function()
						S.show("label", P + UP * 6, { tx = "TOMBOLA!", c = RED, size = 1.4 })
						S.show("confetti", P + UP * 4, { c = RED, c2 = CREAM, n = 30 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 4.5, 8 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = rec })
						S.fade(card, 0.8)
						S.fade(frame, 0.8)
						S.fade(drum, 0.6)
						S.fade(rimA, 0.6)
						S.fade(rimB, 0.6)
						S.fade(crank, 0.6)
						S.fade(stand, 0.6)
					end)
				end)
			end, "tombola")
		end,
	}
end
