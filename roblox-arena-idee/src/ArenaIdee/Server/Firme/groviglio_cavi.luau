-- GROVIGLIO DI CAVI (stella O, trap): i cavi dietro la scrivania dove si resta impigliati restano. In piu' la
-- matassa di cavi si mette in piedi su sei zampe di cavo, come un granchio, e corre di lato fino al nemico:
-- "SCUSATE IL DISORDINE!". Li' pesta i piedi goffa, "TUMP! TUMP!" (il cerchio avvisa), ma le zampe si
-- intrecciano tra loro: "MI SONO ANNODATO!"... e il groviglio inciampa e gli rotola addosso: "PATAPUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 32)
	local GREY = Color3.fromRGB(80, 82, 88)
	local NL = 6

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or BLACK
			local c2 = item.colors[2] or GREY
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.8, 2.8), color = c1, mat = "Fabric", life = L })
				local legs = {}
				for i = 1, NL do
					legs[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = (i % 2 == 0) and c2 or c1, life = L })
				end
				-- G: punto a terra sotto la matassa; walk: passo; knot: zampe annodate (0..1); y: altezza in piu'
				local st = { G = S.ground(G.pos(u)) + side * 2, walk = 0, knot = 0, y = 0, roll = 0, legs = true }
				S.loop(function(dt, t)
					if not ball.Parent then
						return false
					end
					local C = st.G + UP * (2.6 + st.y)
					ball.CFrame = CFrame.new(C) * CFrame.Angles(st.roll, t * 2, 0)
					for i = 1, NL do
						local lg = legs[i]
						if st.legs then
							local a = (i - 0.5) / NL * math.pi * 2
							local out = Vector3.new(math.cos(a), 0, math.sin(a))
							local hip = C + out * 1.1 - UP * 0.6
							local step = math.sin(t * 18 + i * math.pi) * st.walk
							local foot = st.G + (out * 2.6 + d * step * 0.8) * (1 - st.knot) + side * st.knot * ((i % 2 == 0) and 0.4 or -0.4)
							lg.Size = Vector3.new(0.3, 0.3, (foot - hip).Magnitude + 0.2)
							lg.CFrame = CFrame.lookAt((hip + foot) / 2, foot)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(ball, "SCUSATE IL DISORDINE!", c2, 0.8)
				local A = st.G
				local B = S.ground(P - d * 2.5)
				st.walk = 1
				S.anim(0.75, function(a)
					st.G = A:Lerp(B, a) + side * math.sin(a * math.pi) * 2
				end)
				local function stomp(word)
					S.anim(0.3, function(a)
						st.y = 1.6 * math.sin(a * math.pi)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = word, c = c2, size = 1 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 4, 3 * k, { knock = 2, stun = 0.4, fx = item.fx, bag = rec })
					end)
				end
				S.seq({
					{ 0.75, function()
						st.walk = 0.3
						S.warn(P, 4, 0.75, c)
					end },
					{ 1.2, function()
						stomp("TUMP!")
					end },
					{ 1.55, function()
						S.warn(P, 4, 0.55, c)
					end },
					{ 1.8, function()
						stomp("TUMP!")
					end },
					{ 2.15, function()
						S.anim(0.4, function(a)
							st.knot = a
						end)
						st.walk = 0
						S.say(ball, "MI SONO ANNODATO!", c2, 0.8)
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 2.6, function()
						S.anim(0.3, function(a)
							st.roll = math.sin(a * math.pi * 3) * 0.4
						end)
					end },
					{ 2.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.legs = false
						for i = 1, NL do
							S.fade(legs[i], 0.3)
						end
						local g0 = st.G
						S.anim(0.25, function(a)
							st.G = g0:Lerp(P + d * 1, a)
							st.y = 1.2 * math.sin(a * math.pi)
							st.roll = a * math.pi * 2
						end)
						S.show("label", P + UP * 7, { tx = "PATAPUM!", c = c, size = 1.3 })
						S.shake(P, 0.8)
						S.hit(u, P, 4.5, 9 * k, { knock = 20, up = 8, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						S.fade(ball, 0.3)
					end },
				})
			end, "groviglio_cavi")
		end,
	}
end
