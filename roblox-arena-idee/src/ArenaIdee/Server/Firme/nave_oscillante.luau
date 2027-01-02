-- NAVE OSCILLANTE (stella M, melee): sopra il nemico si monta il portale del luna park e la nave ci dondola
-- sotto come un pendolo: a ogni passaggio in basso spazza la corsia (il cerchio si accende prima), e in
-- cima i passeggeri invisibili urlano "OOOH!" e "AAAH!". All'oscillazione piu' alta la nave resta un attimo
-- sospesa e dal parapetto vola giu' un SALVAGENTE a strisce che si infila attorno al nemico: "UOMO IN
-- MARE!". Poi l'ultima passata con tutta la forza, "SPLAAASH!", e lui resta col mal di mare, verde e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(235, 235, 240)
	local SICK = Color3.fromRGB(120, 220, 90)
	local LEN = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(150, 95, 50)
			local cB = item.colors[2] or Color3.fromRGB(210, 40, 40)
			local c = G.fxColor(item.fx, Color3.fromRGB(110, 200, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4.6
				local T = P + UP * (LEN + 2)
				local all = {}
				for s = -1, 1, 2 do
					for f = -1, 1, 2 do
						local foot = P + side * s * 5 + d * f * 4
						local mid = (foot + T + side * s * 5) / 2
						all[#all + 1] = S.part({ size = Vector3.new(0.6, (T + side * s * 5 - foot).Magnitude, 0.6), color = FRAME, mat = "Metal", life = L, cf = CFrame.lookAt(mid, T + side * s * 5) * CFrame.Angles(math.pi / 2, 0, 0) })
					end
				end
				all[#all + 1] = S.part({ shape = "Cylinder", size = Vector3.new(10.5, 0.8, 0.8), color = FRAME, mat = "Metal", life = L, cf = CFrame.lookAt(T, T + side) * CFrame.Angles(0, math.pi / 2, 0) })
				local arms = {}
				for s = 1, 2 do
					arms[s] = S.part({ size = Vector3.new(0.4, LEN, 0.4), color = cB, mat = "Metal", life = L })
					all[#all + 1] = arms[s]
				end
				local ship = S.model(item, { height = 4.5 })
				S.remove(ship, L)
				local ring = {}
				for i = 1, 6 do
					ring[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i % 2 == 0) and cB or Color3.new(1, 1, 1), life = L })
					all[#all + 1] = ring[i]
				end
				local st = { ang = 0, ringAt = nil }
				local base = S.face(T, d)
				S.loop(function(dt, t)
					if not (S.alive(rec) and arms[1].Parent) then
						return false
					end
					local cf = base * CFrame.Angles(st.ang, 0, 0)
					for s = 1, 2 do
						arms[s].CFrame = cf * CFrame.new((s == 1) and 2 or -2, -LEN / 2, 0)
					end
					if ship.Parent then
						S.place(ship, cf * CFrame.new(0, -LEN - 0.5, 0))
					end
					local rc = st.ringAt or (cf * CFrame.new(0, -LEN + 2.5, 0)).Position
					for i = 1, 6 do
						local a = i * math.pi / 3 + t * 2
						ring[i].CFrame = CFrame.new(rc + Vector3.new(math.cos(a) * 1.6, 0, math.sin(a) * 1.6))
					end
					return true
				end, L)
				S.fx("build", { c = FRAME, pos = P, r = 5 })
				S.say(T + UP * 2, "SI SALPA!", cA, 0.6)
				-- oscillazioni: inizio, durata, angolo d'arrivo (passa in basso a meta')
				local swings = { { 0.3, 0.4, -0.5 }, { 0.7, 0.8, 0.8 }, { 1.5, 0.8, -1.2 }, { 2.6, 0.7, 1.4 }, { 3.3, 0.6, 0 } }
				local prev = 0
				for i = 1, #swings do
					local sw = swings[i]
					local from = prev
					G.after(sw[1], function()
						if S.alive(rec) then
							S.anim(sw[2], function(a)
								st.ang = from + (sw[3] - from) * S.ease.inOut(a)
							end)
						end
					end, "nave dondola")
					prev = sw[3]
				end
				local cries = { { 0.7, "OOOH!" }, { 1.5, "AAAH!" }, { 2.3, "OOOOOH!" } }
				for i = 1, 3 do
					G.after(cries[i][1], function()
						if ship.Parent then
							S.say(ship, cries[i][2], cB, 0.5)
						end
					end, "nave urla")
				end
				-- passaggi in basso: momento, raggio, danno, testo
				local passes = { { 1.1, 4.5, 4, "SWOOSH!" }, { 1.9, 4.5, 5, "SWOOSH!" }, { 2.95, 5, 9, "SPLAAASH!" } }
				for i = 1, 3 do
					local ps = passes[i]
					G.after(ps[1] - 0.6, function()
						if S.alive(rec) then
							S.warn(P, ps[2], 0.6, (i == 3) and Color3.fromRGB(255, 100, 80) or c)
						end
					end, "nave avviso")
					G.after(ps[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = ps[4], c = (i == 3) and c or cA, size = (i == 3) and 1.5 or 0.9 })
						S.fx("cone", { c = c, dir = d, from = P - d * 3, range = 7 })
						if i < 3 then
							S.hit(u, P - d * 2, ps[2], ps[3] * k, { knock = 14, up = 4, fx = item.fx, bag = rec })
						else
							S.fx("geyser", { c = c, pos = P, r = 4 })
							S.shake(P, 1)
							local _, list = S.hit(u, P - d * 2, ps[2], ps[3] * k, { knock = 34, up = 16, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.8, 1, u)
								S.show("tint", list[j].u, { c = SICK, dur = 1.8 })
								S.show("label", G.pos(list[j].u) + UP * 6, { tx = "MAL DI MARE...", c = SICK, size = 0.8 })
							end
						end
					end, "nave passa")
				end
				-- il salvagente cade dal parapetto mentre la nave e' sospesa in cima
				G.after(2.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local from = ring[1].Position
					local aim = e and e.alive and S.ground(G.pos(e)) or P
					S.warn(aim, 2.5, 0.5, cB)
					S.anim(0.5, function(a)
						st.ringAt = from:Lerp(aim + UP * 1.2, a) + UP * 4 * math.sin(a * math.pi)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", aim + UP * 4, { tx = "UOMO IN MARE!", c = cB, size = 1 })
						local _, list = S.hit(u, aim, 2.5, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "glue", 0.8, 1, u)
						end
					end)
				end, "nave salvagente")
				G.after(4, function()
					for i = 1, #all do
						if all[i].Parent then
							S.fade(all[i], 0.5)
						end
					end
					if ship.Parent then
						S.fade(ship, 0.5)
					end
				end, "nave via")
			end, "nave_oscillante")
		end,
	}
end
