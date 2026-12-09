-- ALTALENA A BILICO (stella J, trappola): da terra spuntano TRE altalene a bilico in fila verso il nemico,
-- come i pezzi di un domino da parco giochi. Dal cielo cade un pallone sulla prima: "TIC!" la punta
-- scatta e lo passa alla seconda, "TAC!", poi alla terza, "TOC!". L'ultima ha la punta sotto i piedi del
-- nemico (cerchio d'avviso): lo fa saltare, "HOPLA'!", e il pallone ricade dritto sulla sua testa: "BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 180, 80)
	local YELLOW = Color3.fromRGB(250, 210, 50)
	local BALL = Color3.fromRGB(235, 60, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local plankC = item.colors[1] or GREEN
			local baseC = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, baseC)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local HL = 3.5 * sz
				local centers = { P - d * (HL * 2 + 9), P - d * (HL + 4.5), P - d * (HL - 0.5) }
				local planks, pivots, ang = {}, {}, { -0.3, -0.3, -0.3 }
				for i = 1, 3 do
					pivots[i] = S.part({ shape = "Wedge", size = Vector3.new(1.4, 1.3, 1.6) * sz, color = baseC, life = 3.4 })
					planks[i] = S.part({ size = Vector3.new(1.3, 0.3, HL * 2) * sz / sz, color = plankC, mat = "Wood", life = 3.4 })
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8) * sz, color = item.colors[3] or BALL, life = 3.4 })
				ball.Transparency = 1
				local st = { rise = 0 }
				local function plankCF(i)
					return S.face(centers[i] + UP * (1.3 * sz + st.rise * 0 + (st.rise - 1) * 3), d) * CFrame.Angles(ang[i], 0, 0)
				end
				local function nearEnd(i)
					return plankCF(i):PointToWorldSpace(Vector3.new(0, 0.3 + 0.9 * sz, HL - 0.6))
				end
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.loop(function(dt, t)
					if not (planks[1].Parent and S.alive(rec)) then
						return false
					end
					for i = 1, 3 do
						pivots[i].CFrame = S.face(centers[i] + UP * (0.65 * sz + (st.rise - 1) * 3), d)
						planks[i].CFrame = plankCF(i)
					end
					return t < 3.3
				end, 3.4)
				local R = 3.6 * sz
				S.warn(P, R, 1.6, c)
				local function flip(i, word)
					S.anim(0.12, function(a)
						ang[i] = -0.3 + 0.6 * a
					end)
					S.show("label", centers[i] + UP * 4, { tx = word, c = plankC, size = 0.8 })
					S.fx("thud", { pos = centers[i], r = 1.5 })
				end
				local words = { "TIC!", "TAC!", "TOC!" }
				local function hop(i)
					if not (S.alive(rec) and ball.Parent) then
						return
					end
					flip(i, words[i])
					if i < 3 then
						S.fly(ball, ball.Position, nearEnd(i + 1), 0.35, 3.5, function()
							hop(i + 1)
						end, 1)
					else
						-- la punta sotto il nemico scatta in alto
						S.show("label", P + UP * 6, { tx = "HOPLA'!", c = c, size = 1.1 })
						if u.alive then
							S.hit(u, P, R, 4 * k, { knock = 0, up = 18, fx = item.fx, bag = rec })
						end
						S.fly(ball, ball.Position, P + UP * 15, 0.45, 0, function()
							S.warn(P, 3 * sz, 0.65, BALL)
							S.say(P + UP * 10, "...OCCHIO!", BALL, 0.6)
							G.after(0.2, function()
								if not (S.alive(rec) and ball.Parent) then
									return
								end
								S.fly(ball, ball.Position, P + UP * 1.2, 0.45, 0, function()
									S.show("label", P + UP * 7, { tx = "BONK!", c = BALL, size = 1.4 })
									S.fx("pop", { c = ball.Color, pos = P + UP, r = 3 })
									if u.alive then
										S.hit(u, P, 3 * sz, 9 * k, { knock = 10, stun = 1, fx = item.fx, bag = rec })
									end
									S.fly(ball, P + UP * 1.2, S.ground(P + d * 9) + UP, 0.6, 5, function()
										S.fade(ball, 0.3)
									end, 2)
								end)
							end, "bilico palla giu")
						end)
					end
				end
				-- il pallone cade dal cielo sulla prima altalena
				G.after(0.45, function()
					if not (S.alive(rec) and ball.Parent) then
						return
					end
					ball.Transparency = 0
					S.say(centers[1] + UP * 6, "PALLA!", BALL, 0.6)
					local top = nearEnd(1)
					S.fly(ball, top + UP * 14, top, 0.4, 0, function()
						hop(1)
					end)
				end, "bilico palla")
				G.after(3.0, function()
					for i = 1, 3 do
						S.fade(planks[i], 0.3)
						S.fade(pivots[i], 0.3)
					end
				end, "bilico via")
			end, "bilico")
		end,
	}
end
