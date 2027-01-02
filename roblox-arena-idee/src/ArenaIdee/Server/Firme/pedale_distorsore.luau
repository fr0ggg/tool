-- PEDALE DISTORSORE (stella P, trap): il pedale da posare che distorce chi ci passa sopra resta. In piu' ne
-- salta fuori un secondo, arancione, che si trascina dietro il cavo come una codina e va dal nemico a
-- saltelli come un ranocchio: "PESTAMI!". Si ferma ai suoi piedi e aspetta... "NESSUNO MI PESTA?". Allora
-- fa da solo: "PESTO IO!", salta in alto (il cerchio e' l'avviso) e gli atterra sul piede col pulsante,
-- "CLAC!": la lucina passa dal rosso al verde e il nemico viene tutto DiStOrTo, sfarfalla e ronza "BZZZ!"
-- due volte. Poi il pedale torna a saltelli da dove e' venuto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 120, 30)
	local BLK = Color3.fromRGB(25, 25, 30)
	local RED = Color3.fromRGB(255, 40, 40)
	local GREEN = Color3.fromRGB(60, 255, 90)
	local CHROME = Color3.fromRGB(210, 215, 225)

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
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local cB = item.colors[2] or BLK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 230, 80))
			local L = 4.1
			local side0 = Vector3.new(-dir.Z, 0, dir.X)
			local home = S.ground(G.pos(u) + side0 * 3)
			local body = S.part({ size = Vector3.new(2.4, 1.1, 3.2), color = cO, mat = "Metal", life = L })
			local sw = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.9, 0.9), color = CHROME, mat = "Metal", life = L })
			local led = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = RED, neon = true, life = L })
			local knobA = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.6, 0.6), color = cB, life = L })
			local knobB = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.6, 0.6), color = cB, life = L })
			local cable = S.part({ size = Vector3.new(0.22, 0.22, 1), color = cB, life = L })
			local st = { p = home + UP * 0.55, d = dir, press = 0, knob = 0 }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local cf = CFrame.lookAt(st.p, st.p + st.d)
				body.CFrame = cf
				sw.CFrame = cf * CFrame.new(0, 0.7 - st.press * 0.3, -0.8) * CFrame.Angles(0, 0, math.pi / 2)
				led.CFrame = cf * CFrame.new(0, 0.6, 0.2)
				knobA.CFrame = cf * CFrame.new(-0.6, 0.65, 1) * CFrame.Angles(0, st.knob, math.pi / 2)
				knobB.CFrame = cf * CFrame.new(0.6, 0.65, 1) * CFrame.Angles(0, -st.knob, math.pi / 2)
				-- il cavo-codina: dal retro del pedale a un punto che lo segue strisciando
				local back = (cf * CFrame.new(0, -0.2, 1.6)).Position
				local tailEnd = back - st.d * 3 + Vector3.new(0, -0.3, 0)
				local len = (tailEnd - back).Magnitude
				cable.Size = Vector3.new(0.22, 0.22, len)
				cable.CFrame = CFrame.lookAt((back + tailEnd) / 2, tailEnd) * CFrame.new(math.sin(t * 12) * 0.15, 0, 0)
				return S.alive(rec)
			end, L)
			S.say(body, "PESTAMI!", cO, 0.7)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = st.p
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.d = d
				local near = P - d * 3 + UP * 0.55
				-- tre saltelli da ranocchio
				for i = 1, 3 do
					G.after((i - 1) * 0.32, function()
						if not S.alive(rec) then
							return
						end
						local from = st.p
						local to = A:Lerp(near, i / 3)
						S.anim(0.28, function(a)
							st.p = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 2.2
						end, function()
							S.show("label", to + UP * 2.5, { tx = "CLIC", c = cO, size = 0.6 })
						end)
					end, "pedale salto")
				end
				local Q = P
				S.seq({
					{ 1.05, function()
						S.say(body, "NESSUNO MI PESTA?", cO, 0.6)
						S.anim(0.4, function(a)
							st.knob = a * 3
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						Q = S.ground(e and e.alive and G.pos(e) or P)
						S.say(body, "PESTO IO!", RED, 0.7)
						S.warn(Q, 3.6, 0.75, c)
						local from = st.p
						S.anim(0.7, function(a)
							st.p = from:Lerp(Q + UP * 0.9, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 7
						end)
					end },
					{ 2.22, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.press = 1
						led.Color = GREEN
						S.show("label", Q + UP * 6, { tx = "CLAC!", c = CHROME, size = 1.1 })
						local _, list = S.hit(u, Q, 3.6, 7 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.show("glitch", list[i].u, { c = cO, c2 = GREEN, dur = 1.1 })
						end
						S.show("label", Q + UP * 9, { tx = "DiStOrTo!", c = c, size = 1.2 })
						S.warn(Q, 4, 1.1, c)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = "BZZZ!", c = c, size = 0.9 })
						S.hit(u, Q, 4, 3 * k, { knock = 4, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = "BZZZ!", c = c, size = 1 })
						S.hit(u, Q, 4, 3 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
						st.press = 0
						led.Color = RED
						local from = st.p
						S.anim(0.4, function(a)
							st.p = from:Lerp(Q - d * 6 + UP * 0.55, a) + UP * math.sin(a * math.pi) * 3
						end)
					end },
				})
			end, "pedale")
			G.after(3.75, function()
				local all = { body, sw, led, knobA, knobB, cable }
				for i = 1, #all do
					S.fade(all[i], 0.3)
				end
			end, "pedale via")
		end,
	}
end
