-- GABBIA DI FULMINI (stella M, build): la gabbia di saette che chiude e fulmina resta. In piu' dal cielo
-- scende sul nemico un CESTELLO DELLA LOTTERIA tutto di sbarre elettriche, con la manovella: "CLANG!",
-- lui resta chiuso dentro come una pallina. "GIRA, GIRA!": il cestello gira sempre piu' veloce e le sbarre
-- crepitano "BZZT!". Alla fine si ferma, lo sportello si apre e il nemico viene sputato fuori come il
-- numero estratto: "ESTRATTO IL...!", con il suo numero che gli salta sopra la testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(110, 210, 255)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local RED = Color3.fromRGB(220, 50, 50)
	local BARS = 6
	local RAD = 3.4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[2] or CYAN
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.2
				local W = 5
				local axisCF = CFrame.lookAt(P, P + d) * CFrame.Angles(0, math.pi / 2, 0)
				local bars, ends = {}, {}
				for i = 1, BARS do
					bars[i] = S.part({ size = Vector3.new(W, 0.25, 0.25), color = cB, neon = true, life = L })
				end
				for i = 1, 2 do
					ends[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, RAD * 2.1, RAD * 2.1), color = RED, transp = 0.35, life = L })
				end
				local crank = S.part({ size = Vector3.new(0.4, 2.2, 0.4), color = GOLD, mat = "Metal", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = RED, life = L })
				local st = { y = 14, rot = 0, speed = 0, door = 0 }
				S.loop(function(dt)
					if not bars[1].Parent then
						return false
					end
					st.rot = st.rot + dt * st.speed
					local base = CFrame.new(P + UP * (RAD + 0.4 + st.y)) * (axisCF - axisCF.Position)
					for i = 1, BARS do
						local a = st.rot + i * math.pi * 2 / BARS
						local open = (i == 1) and st.door or 0
						bars[i].CFrame = base * CFrame.new(0, math.cos(a) * (RAD + open * 2), math.sin(a) * (RAD + open * 2))
					end
					ends[1].CFrame = base * CFrame.new(W / 2, 0, 0)
					ends[2].CFrame = base * CFrame.new(-W / 2, 0, 0)
					local hand = base * CFrame.new(W / 2 + 0.6, 0, 0) * CFrame.Angles(st.rot, 0, 0)
					crank.CFrame = hand * CFrame.new(0, 1.1, 0)
					knob.CFrame = hand * CFrame.new(0.5, 2.2, 0)
					return S.alive(rec)
				end, L)
				S.say(P + UP * 12, "CHI SI ESTRAE?", GOLD, 0.8)
				S.warn(P, RAD + 0.4, 0.8, c)
				S.anim(0.6, function(a)
					st.y = 14 * (1 - a * a)
				end)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "CLANG!", c = GOLD, size = 1.1 })
						S.fx("thud", { pos = P, r = 4 })
						local _, list = S.hit(u, P, RAD + 0.4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.2, 1, u)
						end
						S.warn(P, RAD + 0.4, 1.2, c)
						S.say(P + UP * 10, "GIRA, GIRA!", GOLD, 1)
						S.anim(1.2, function(a)
							st.speed = 2 + 14 * a
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "BZZT!", c = c, size = 1 })
						S.show("sparkle", P + UP * 3, { c = c, n = 10 })
						S.hit(u, P, RAD + 0.4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.speed = 0
						S.anim(0.15, function(a)
							st.door = a
						end)
						local num = math.random(1, 90)
						S.show("label", P + UP * 9, { tx = "ESTRATTO IL " .. num .. "!", c = GOLD, size = 1.3 })
						S.fx("bolt", { c = c, from = P + UP * 6, to = P + d * 6 })
						local _, list = S.hit(u, P, RAD + 0.4, 8 * k, { knock = 40, up = 18, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.show("holo", list[i].u, { tx = tostring(num), c = GOLD })
						end
					end },
					{ 2.6, function()
						for i = 1, BARS do
							S.fade(bars[i], 0.4)
						end
						S.fade(ends[1], 0.4)
						S.fade(ends[2], 0.4)
						S.fade(crank, 0.4)
						S.fade(knob, 0.4)
					end },
				})
			end, "cestello")
		end,
	}
end
