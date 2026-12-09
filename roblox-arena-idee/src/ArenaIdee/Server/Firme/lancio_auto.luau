-- LANCIO DELL'AUTO (stella Q, uproot): davanti a te salta fuori dalla strada una macchinina rossa da
-- giocattolo, con la grossa chiavetta a molla sul tetto. La sollevi sopra la testa e la lanci: "VAI,
-- PICCOLA!". A meta' volo si apre un PARACADUTE a spicchi, "PLOF!", e lei scende dondolando sopra il nemico
-- (il cerchio e' l'avviso). "SNIP!": il paracadute vola via, la macchinina cade sulle gomme morbide e
-- rimbalza, "BOING!". Poi la chiavetta gira, fa due giri di pista attorno a lui suonando "PIRIPI-PIRIPI'!"
-- e se ne va contenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 40, 40)
	local GREY = Color3.fromRGB(140, 145, 155)
	local SKY = Color3.fromRGB(110, 200, 255)
	local WHITE = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 60))
			local L = 4.2
			local car = S.prop("car", "car", { cR, cG }, 2.6)
			S.remove(car, L)
			local key = S.part({ size = Vector3.new(0.3, 1.4, 2), color = Color3.fromRGB(230, 190, 60), mat = "Metal", life = L })
			local chute = S.part({ shape = "Ball", size = Vector3.new(7, 3.4, 7), color = SKY, mat = "Fabric", transp = 1, life = L })
			local cords = {}
			for i = 1, 4 do
				cords[i] = S.part({ size = Vector3.new(0.12, 0.12, 4), color = WHITE, transp = 1, life = L })
			end
			local O = G.pos(u)
			local d = dir
			local st = { p = S.ground(O + d * 4) - UP * 2.5, yaw = 0, sway = 0, keyA = 0, chute = false }
			S.loop(function(dt, t)
				if not (car.Parent and S.alive(rec)) then
					return false
				end
				st.keyA = st.keyA + dt * 4
				local cf = S.face(st.p, d) * CFrame.Angles(0, st.yaw, math.sin(t * 3) * st.sway)
				S.place(car, cf)
				key.CFrame = cf * CFrame.new(0, 2.6, 0) * CFrame.Angles(0, 0, st.keyA)
				if st.chute then
					local top = cf.Position + UP * 6
					chute.CFrame = CFrame.new(top)
					for i = 1, 4 do
						local a = i * math.pi / 2 + math.pi / 4
						local low = cf.Position + UP * 1.6 + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.2
						local hi = top + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 - UP * 0.5
						cords[i].Size = Vector3.new(0.12, 0.12, (hi - low).Magnitude)
						cords[i].CFrame = CFrame.lookAt((hi + low) / 2, hi)
					end
				end
				return true
			end, L)
			S.fx("uproot", { pos = S.ground(O + d * 4), r = 4 })
			-- esce dalla strada e sale sopra la testa
			local up0 = st.p
			S.anim(0.4, function(a)
				st.p = up0:Lerp(G.pos(u) + UP * 5, S.ease.out(a))
			end)
			S.say(car, "VAI, PICCOLA!", cR, 0.6)
			local P
			S.seq({
				{ 0.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					P = S.ground(e and G.pos(e) or (G.pos(u) + d * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local from = st.p
					local mid = P + UP * 11
					S.anim(0.5, function(a)
						st.p = from:Lerp(mid, a) + UP * (5 * 4 * a * (1 - a))
						st.yaw = a * math.pi * 2
					end)
				end },
				{ 0.95, function()
					if not (P and S.alive(rec)) then
						return
					end
					st.chute = true
					st.sway = 0.35
					chute.Transparency = 0
					for i = 1, 4 do
						cords[i].Transparency = 0
					end
					S.show("label", P + UP * 18, { tx = "PLOF!", c = SKY, size = 1 })
					S.warn(P, 4, 1, c)
					local from = st.p
					S.anim(0.85, function(a)
						st.p = from:Lerp(P + UP * 5, a)
					end)
				end },
				{ 1.8, function()
					if not (P and S.alive(rec)) then
						return
					end
					st.chute = false
					st.sway = 0
					S.say(P + UP * 9, "SNIP!", WHITE, 0.4)
					S.fly(chute, chute.Position, chute.Position + UP * 14 + d * 6, 0.6, 0, function()
						chute.Transparency = 1
					end)
					for i = 1, 4 do
						cords[i].Transparency = 1
					end
					local from = st.p
					S.anim(0.15, function(a)
						st.p = from:Lerp(P + UP * 1.2, a * a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1.3 })
						S.fx("pulse", { c = c, pos = P, r = 4 })
						S.hit(u, P, 4, 13 * k, { knock = 25, up = 24, stun = 0.5, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.p = P + UP * (1.2 + 3 * math.sin(a * math.pi))
						end)
						S.warn(P, 6, 0.75, Color3.fromRGB(255, 120, 60))
					end)
				end },
				{ 2.75, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.say(car, "PIRIPI-PIRIPI'!", c, 0.8)
					S.show("confetti", P + UP * 3, { c = cR, c2 = c, n = 12 })
					S.anim(0.7, function(a)
						local ang = a * math.pi * 4
						st.p = P + UP * 1.2 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4.5
						st.yaw = -ang
					end)
					S.hit(u, P, 6, 5 * k, { knock = 30, fx = item.fx, bag = rec })
				end },
				{ 3.5, function()
					if not car.Parent then
						return
					end
					local from = st.p
					S.anim(0.4, function(a)
						st.p = from + d * 10 * a
					end)
					S.fade(car, 0.5)
					S.fade(key, 0.5)
				end },
			})
		end,
	}
end
