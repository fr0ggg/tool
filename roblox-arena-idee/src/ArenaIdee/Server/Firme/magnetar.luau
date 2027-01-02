-- MAGNETAR (stella I, force): accanto al nemico scende una stellina viola che ronza "BZZZ...", con due
-- anelli di campo magnetico che le girano attorno: chi e' nel cerchio viene tirato verso di lei. Poi la
-- crosta si crepa, "STELLAMOTO!": una scossa fulmina tutto attorno e dai due poli escono due raggi che
-- fanno un giro completo rasoterra come un faro impazzito (il cerchio azzurro avvisa prima del giro).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 90, 255)
	local CYAN = Color3.fromRGB(120, 230, 255)
	local WHITE = Color3.fromRGB(250, 245, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or VIOLET)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local R = 8 * sz
			local BEAM = R * 1.5
			local st = { Q = nil, spin = 0, beams = false, ang = 0 }
			local star = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4) * sz, color = c, neon = true, life = 4.2,
				cf = CFrame.new(u.root.Position + UP * 10) })
			-- due anelli di campo magnetico (8 puntini ciascuno)
			local dots = {}
			for i = 1, 16 do
				dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = CYAN, neon = true, transp = 1, life = 4.2 })
			end
			-- i due raggi dei poli (prima spenti)
			local beams = {}
			for i = 1, 2 do
				beams[i] = S.part({ size = Vector3.new(0.6, 0.6, BEAM), color = CYAN, neon = true, transp = 1, life = 4.2 })
			end
			S.loop(function(dt)
				if not (star.Parent and S.alive(rec)) then
					return false
				end
				if not st.Q then
					return true
				end
				st.spin = st.spin + dt * 3
				local C = star.Position
				for i = 1, 16 do
					local ring = (i <= 8) and 1 or 2
					local a = st.spin * ((ring == 1) and 1 or -1.3) + i * math.pi / 4
					local tilt = (ring == 1) and 0.5 or -0.5
					local loc = Vector3.new(math.cos(a) * 2.6 * sz, math.sin(a) * 2.6 * sz * math.cos(tilt), math.sin(a) * 2.6 * sz * math.sin(tilt))
					dots[i].CFrame = CFrame.new(C + loc)
				end
				if st.beams then
					st.ang = st.ang + dt * (math.pi * 2 / 1.2)
				end
				for j = 1, 2 do
					local a = st.ang + (j - 1) * math.pi
					local d = Vector3.new(math.cos(a), 0, math.sin(a))
					local from = st.Q + UP * 1.8
					beams[j].CFrame = CFrame.lookAt(from + d * BEAM / 2, from + d * BEAM)
				end
				return true
			end, 4.3)
			S.seq({
				-- la stella scende accanto al nemico
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = e and S.ground(G.pos(e)) or S.front(u, 16)
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = S.dir(u)
					end
					local Q = S.ground(P + d * 3)
					S.fly(star, star.Position, Q + UP * 4, 0.4, 3, function()
						st.Q = Q
						for i = 1, 16 do
							dots[i].Transparency = 0.1
						end
					end)
					S.warn(Q, R, 1.4, c)
					S.say(Q + UP * 7, "BZZZ...", c, 1)
				end },
				-- campo magnetico: tira dentro chi e' nel cerchio
				{ 0.7, function()
					if not st.Q then
						return
					end
					local Q = st.Q
					local tick = 0
					S.loop(function(dt)
						if not (S.alive(rec) and u.alive) then
							return false
						end
						tick = tick + dt
						if tick >= 0.25 then
							tick = 0
							local list = G.targets(u.team, Q, R + 2)
							for i = 1, #list do
								local t = list[i].u
								local d = G.flatDir(G.pos(t), Q)
								if t.alive and list[i].d > 2 then
									G.knock(t, d * 16)
								end
							end
						end
						return true
					end, 0.9)
					S.show("sparkle", Q + UP * 4, { c = CYAN, n = 10 })
				end },
				-- STELLAMOTO: scossa + avviso del giro dei raggi
				{ 1.65, function()
					if not (S.alive(rec) and u.alive and st.Q) then
						return
					end
					local Q = st.Q
					S.show("label", Q + UP * 8, { tx = "STELLAMOTO!", c = c, size = 1.3 })
					S.fx("nova", { c = c, pos = Q, r = R })
					S.show("bolt", Q, { c = CYAN })
					S.shake(Q, 0.7)
					S.hit(u, Q, R, 8 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = rec })
					star.Color = WHITE
					for j = 1, 2 do
						beams[j].Transparency = 0.75
					end
					S.warn(Q, BEAM, 0.65, CYAN)
				end },
				-- il faro impazzito: un giro completo
				{ 2.3, function()
					if not (S.alive(rec) and u.alive and st.Q) then
						return
					end
					local Q = st.Q
					st.beams = true
					for j = 1, 2 do
						beams[j].Transparency = 0
					end
					S.say(star, "GIRA GIRA!", CYAN, 0.9)
					local seen = {}
					S.loop(function()
						if not (S.alive(rec) and u.alive and st.beams) then
							return false
						end
						for j = 1, 2 do
							local a = st.ang + (j - 1) * math.pi
							local d = Vector3.new(math.cos(a), 0, math.sin(a))
							S.sweep(u, Q + UP * 1.8, Q + UP * 1.8 + d * BEAM, 1.3, 4 * k, { knock = 18, fx = item.fx, bag = rec }, seen)
						end
						return true
					end, 1.2)
				end },
				-- la stella si spegne
				{ 3.55, function()
					st.beams = false
					for j = 1, 2 do
						S.fade(beams[j], 0.3)
					end
					for i = 1, 16 do
						S.fade(dots[i], 0.3)
					end
					if star.Parent then
						S.show("label", star.Position + UP * 3, { tx = "PUF!", c = WHITE, size = 0.8 })
						S.fx("pop", { c = c, pos = star.Position, r = 3 })
						S.fade(star, 0.4)
					end
				end },
			})
		end,
	}
end
