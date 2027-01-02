-- MANETTE (stella F, throw): "FERMO LI'!": a terra si accende la riga di tiro e le manette partono
-- roteando. Se prendono il nemico "CLIC!": accanto a lui cade dal cielo una palla di ferro e una catena
-- gli lega la caviglia. Se prova ad allontanarsi la catena lo tira indietro ("TIRA!"); poi la palla si
-- solleva da sola sopra di lui (cerchio d'avviso) e ricade: "BONG!". Infine le manette si aprono: "CLAC".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local IRON = Color3.fromRGB(45, 45, 50)
	local BLUE = Color3.fromRGB(80, 140, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or STEEL)
			local RANGE, SPEED = 40, (item.p and item.p.speed) or 85
			local cuffs = {}
			for i = 1, 2 do
				cuffs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = c, mat = "Metal", life = 5.5 })
			end
			local link = S.part({ size = Vector3.new(0.2, 0.2, 0.2), color = STEEL, mat = "Metal", life = 5.5 })
			local st = { pos = G.pos(u) + UP * 1.5, spin = 0 }
			local function putCuffs(p, hold)
				for i = 1, 2 do
					local off = (i == 1) and -0.7 or 0.7
					if cuffs[i].Parent then
						cuffs[i].CFrame = CFrame.new(p) * CFrame.Angles(0, st.spin, 0) * CFrame.new(off, 0, 0) * CFrame.Angles(0, hold and 0 or st.spin, 0)
					end
				end
			end
			local function rope(p, a, b)
				local d = (b - a).Magnitude
				if d > 0.05 and p.Parent then
					p.Size = Vector3.new(0.25, 0.25, d)
					p.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end
			local function finish()
				for i = 1, 2 do
					S.fade(cuffs[i], 0.3)
				end
				S.fade(link, 0.3)
				if st.ball then
					S.fade(st.ball, 0.4)
				end
			end
			local d, from
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					local P = e and G.pos(e) or (G.pos(u) + dir * 20)
					d = G.flatDir(G.pos(u), P)
					from = G.pos(u) + UP * 1.5
					putCuffs(from + UP * 1.5, true)
					S.part({ size = Vector3.new(1.4, 0.1, RANGE), color = BLUE, neon = true, transp = 0.5, life = 0.55,
						cf = S.face(S.ground(G.pos(u)) + d * (RANGE / 2) + UP * 0.08, d) })
					S.say(u.model, "FERMO LI'!", BLUE, 0.7)
				end },
				-- le manette partono
				{ 0.75, function()
					if not (S.alive(rec) and u.alive) then
						finish()
						return
					end
					local pos, gone, seen = from, 0, {}
					S.loop(function(dt)
						if not S.alive(rec) then
							return false
						end
						local nxt = pos + d * SPEED * dt
						gone = gone + SPEED * dt
						st.spin = st.spin + dt * 18
						local list = S.sweep(u, pos, nxt, 1.8, 5 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec }, seen)
						pos = nxt
						putCuffs(pos)
						if list[1] then
							st.v = list[1]
							return false
						end
						if gone >= RANGE then
							S.say(pos, "MANCATO...", STEEL, 0.7)
							finish()
							return false
						end
						return true
					end, 1)
				end },
				-- CLIC! palla al piede
				{ 1.3, function()
					local v = st.v
					if not (v and v.alive and S.alive(rec)) then
						return
					end
					S.show("label", G.pos(v) + UP * 5, { tx = "CLIC!", c = c, size = 1.1 })
					local side = Vector3.new(-d.Z, 0, d.X)
					local B = S.ground(G.pos(v) + side * 5)
					st.B = B
					S.warn(B, 2.2, 0.5, IRON)
					local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = IRON, mat = "Metal", life = 4.5 })
					st.ball = ball
					S.fly(ball, B + UP * 25, B + UP * 1.3, 0.5, 0, function()
						S.fx("thud", { pos = B, r = 2 })
						S.hit(u, B, 2.2, 3 * k, { knock = 20, fx = item.fx, bag = rec, skip = { [v] = true } })
					end)
					S.status(v, "slow", 2.4, 0.5, u)
					-- la catena: se si allontana, lo tira indietro
					local tug = 0
					S.loop(function(dt, t)
						if not (S.alive(rec) and v.alive and ball.Parent) or t > 3.6 then
							return false
						end
						local ankle = G.pos(v) - UP * 2.5
						putCuffs(ankle + UP * 0.4, true)
						rope(link, ankle, ball.Position)
						if t > 0.5 and t < 2 then
							local off = G.pos(v) - ball.Position
							local fl = Vector3.new(off.X, 0, off.Z)
							if fl.Magnitude > 7 then
								G.pull(v, -fl.Unit * math.min(fl.Magnitude - 7, 30 * dt))
								if t > tug then
									tug = t + 0.8
									S.say(ball, "TIRA!", c, 0.5)
								end
							end
						end
						return true
					end, 3.7)
				end },
				-- la palla si solleva e ricade: BONG!
				{ 2.6, function()
					local v, ball = st.v, st.ball
					if not (v and v.alive and ball and ball.Parent and S.alive(rec)) then
						return
					end
					local P = S.ground(G.pos(v))
					S.warn(P, 3, 0.7, IRON)
					local p0 = ball.Position
					S.fly(ball, p0, P + UP * 10, 0.4, 2)
					G.after(0.7, function()
						if not (ball.Parent and S.alive(rec)) then
							return
						end
						S.fly(ball, ball.Position, P + UP * 1.3, 0.15, 0, function()
							S.show("label", P + UP * 5, { tx = "BONG!", c = STEEL, size = 1.3 })
							S.shake(P, 1)
							S.hit(u, P, 3, 8 * k, { knock = 25, up = 25, fx = item.fx, bag = rec })
						end)
					end, "manette")
				end },
				{ 4.2, function()
					local v = st.v
					if v and v.alive then
						S.say(G.pos(v) + UP * 1, "CLAC", STEEL, 0.6)
					end
					finish()
				end },
			})
		end,
	}
end
