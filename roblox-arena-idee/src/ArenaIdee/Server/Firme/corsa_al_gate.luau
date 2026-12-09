-- CORSA AL GATE (stella P, move): scatti col trolley dall'altra parte, come sempre. Poi sotto il nemico si
-- stende un TAPIS ROULANT dell'aeroporto, col corrimano nero e le strisce che corrono: lo porta via verso
-- una montagna di valigie in fondo, che traballa: "TROPPI BAGAGLI!". Le strisce diventano rosse (l'avviso)
-- e la montagna crolla: le valigie scivolano giu' per tutto il tapis roulant al contrario e travolgono chi
-- c'e' sopra: "SBADABAM!". Dall'altoparlante: "ATTENZIONE, FINE DEL TAPIS ROULANT".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(60, 62, 70)
	local RAIL = Color3.fromRGB(20, 20, 24)
	local YEL = Color3.fromRGB(255, 205, 40)
	local LEN = 18

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if w or not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(220, 40, 50)
			local cB = item.colors[2] or Color3.fromRGB(30, 30, 35)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 60, 50))
			local L = 3.6
			G.after(0.3, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 70)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				-- il nastro parte un po' prima del nemico e finisce oltre, dove aspettano le valigie
				local A = P - d * 5
				local B = A + d * LEN
				local F = S.face(A:Lerp(B, 0.5) + UP * 0.2, d)
				local st = { len = 0, speed = 6, red = false }
				local plate = S.part({ size = Vector3.new(5, 0.3, 1), color = DARK, mat = "DiamondPlate", life = L })
				local railL = S.part({ size = Vector3.new(0.4, 0.4, 1), color = RAIL, life = L })
				local railR = S.part({ size = Vector3.new(0.4, 0.4, 1), color = RAIL, life = L })
				local comb = S.part({ size = Vector3.new(5, 0.35, 0.8), color = Color3.fromRGB(200, 200, 210), mat = "Metal", transp = 1, life = L })
				local stripes = {}
				for i = 1, 5 do
					stripes[i] = S.part({ size = Vector3.new(4.6, 0.1, 0.5), color = YEL, neon = true, transp = 1, life = L })
				end
				-- la montagna di valigie in fondo
				local bags = {}
				local cols = { cA, cB, YEL }
				for i = 1, 3 do
					bags[i] = S.part({ size = Vector3.new(3, 2, 1.4 + i * 0.2), color = cols[i], life = L })
					bags[i].CFrame = S.face(B + d * 2 + UP * (1 + (i - 1) * 2), d)
				end
				local off = 0
				S.loop(function(dt, t)
					if not (plate.Parent and u.alive) then
						return false
					end
					local half = LEN * st.len / 2
					local cf = S.face(A + d * half + UP * 0.2, d)
					plate.Size = Vector3.new(5, 0.3, math.max(0.2, LEN * st.len))
					plate.CFrame = cf
					railL.Size = Vector3.new(0.4, 0.4, math.max(0.2, LEN * st.len))
					railR.Size = railL.Size
					railL.CFrame = cf * CFrame.new(-2.7, 2.4, 0)
					railR.CFrame = cf * CFrame.new(2.7, 2.4, 0)
					if st.len >= 1 then
						off = (off + st.speed * dt) % (LEN / 5)
						for i = 1, 5 do
							local z = -LEN / 2 + (i - 1) * LEN / 5 + off
							stripes[i].CFrame = F * CFrame.new(0, 0.2, -z)
							stripes[i].Transparency = 0
							stripes[i].Color = st.red and c or YEL
						end
						comb.CFrame = F * CFrame.new(0, 0.1, -LEN / 2 + 0.4)
						comb.Transparency = 0
						-- chi sta sul nastro viene portato verso le valigie
						if math.floor(t * 4) ~= math.floor((t - dt) * 4) then
							local list = S.targets(u.team, A:Lerp(B, 0.5), LEN / 2 + 2)
							for j = 1, #list do
								local tp = G.pos(list[j].u)
								local rel = tp - A
								local along = rel:Dot(d)
								local lat = (rel - d * along)
								if along > -1 and along < LEN and Vector3.new(lat.X, 0, lat.Z).Magnitude < 3.2 then
									G.knock(list[j].u, d * st.speed * 1.6)
								end
							end
						end
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.len = a
				end)
				S.fx("build", { c = YEL, pos = P, r = 4 })
				S.say(P + UP * 7, "TAPIS ROULANT!", YEL, 0.7)
				S.seq({
					{ 0.4, function()
						S.anim(0.8, function(a)
							st.speed = 6 + 10 * a
						end)
					end },
					{ 0.8, function()
						if bags[3].Parent then
							S.say(bags[3], "TROPPI BAGAGLI!", cA, 0.8)
							S.anim(0.8, function(a)
								local wob = math.sin(a * 30) * 0.15 * a
								for i = 1, 3 do
									bags[i].CFrame = S.face(B + d * 2 + UP * (1 + (i - 1) * 2), d) * CFrame.Angles(wob * i, 0, 0)
								end
							end)
						end
					end },
					{ 1.0, function()
						st.red = true
						S.warn(A:Lerp(B, 0.3), 3.5, 0.95, c)
						S.warn(A:Lerp(B, 0.65), 3.5, 0.95, c)
						S.say(A + UP * 7, "ATTENZIONE, FINE DEL TAPIS ROULANT", Color3.fromRGB(240, 240, 240), 1.2)
					end },
					{ 1.95, function()
						if not u.alive then
							return
						end
						local seen = {}
						for i = 1, 3 do
							local from = bags[i].Position
							S.fly(bags[i], from, A + UP * 1 + d * (i - 1) * 1.5, 0.45, 1.5, nil, 1)
						end
						local prev = B + UP * 1
						S.anim(0.45, function(a)
							local cur = B:Lerp(A, a) + UP * 1
							S.sweep(u, prev, cur, 3.2, 10 * k, { knock = 22, up = 8, stun = 0.4, fx = item.fx, bag = bag }, seen)
							prev = cur
						end)
						S.show("label", P + UP * 6, { tx = "SBADABAM!", c = cA, size = 1.3 })
						S.shake(P, 0.6)
					end },
					{ 2.9, function()
						for _, p in ipairs({ plate, railL, railR, comb }) do
							S.fade(p, 0.4)
						end
						for i = 1, 5 do
							S.fade(stripes[i], 0.3)
						end
						for i = 1, 3 do
							S.fade(bags[i], 0.4)
						end
					end },
				})
			end, "corsa tapis")
		end,
	}
end
