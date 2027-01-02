-- STAMPANTE 3D (stella L, build): il fortino stampato in pochi secondi resta. In piu' sotto i piedi del nemico
-- scivola il PIATTO MAGNETICO della stampante e l'ugello ci stampa sopra, strato dopo strato, un bordino di
-- plastica attorno alle sue scarpe: "STAMPA 30%... 70%... 100%!". Il primo strato e' perfetto e lo incolla
-- al piatto (il cerchio avvisa). Poi va staccata la stampa: il piatto si flette, "FLEX!", e lo fa sobbalzare;
-- infine la testina passa rasoterra sul piatto e lo spinge giu' con tutto il bordino: "STAMPA STACCATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 240)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local PLATE = Color3.fromRGB(45, 45, 52)
	local NR = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cO = item.colors[2] or ORANGE
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + (dir or Vector3.new(0, 0, -1)) * 14))
				local f = G.flatDir(G.pos(u), P)
				if f.Magnitude < 0.1 then
					f = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-f.Z, 0, f.X)
				local A = S.ground(G.pos(u) + f * 3)
				local L = 4.1
				local nozzle = S.part({ size = Vector3.new(0.9, 1.1, 0.9), color = cO, mat = "Metal", life = L })
				local hot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(255, 90, 40), neon = true, life = L })
				local halves = {}
				for s = 1, 2 do
					halves[s] = S.part({ size = Vector3.new(3.5, 0.15, 7), color = PLATE, mat = "Slate", life = L })
				end
				-- il bordino stampato: otto pezzi in cerchio attorno alle scarpe, alti st.h
				local rim = {}
				for i = 1, NR do
					rim[i] = S.part({ size = Vector3.new(1.3, 0.05, 0.5), color = (i % 2 == 0) and cO or cW, transp = 1, life = L })
				end
				local st = { np = A + UP * 2, slide = 0, h = 0, flex = 0, out = 0 }
				S.loop(function(dt, t)
					if not nozzle.Parent then
						return false
					end
					nozzle.CFrame = CFrame.new(st.np)
					hot.CFrame = CFrame.new(st.np - UP * 0.65)
					local C = A:Lerp(P, st.slide)
					local phi = st.flex
					local hh = 3.5 * math.sin(phi)
					local H = C + UP * (0.1 + hh)
					for s = 1, 2 do
						local sg = (s == 1) and 1 or -1
						local X = side * math.cos(phi) - UP * (sg * math.sin(phi))
						local Y = UP * math.cos(phi) + side * (sg * math.sin(phi))
						halves[s].CFrame = CFrame.fromMatrix(H + side * (sg * 1.75 * math.cos(phi)) - UP * (1.75 * math.sin(phi)), X, Y)
					end
					for i = 1, NR do
						local p = rim[i]
						if p.Parent then
							local a = i / NR * math.pi * 2
							local w = Vector3.new(math.cos(a), 0, math.sin(a))
							local at = C + w * 1.6 + side * st.out + UP * (0.18 + st.h / 2 + hh * 0.7)
							p.Size = Vector3.new(1.3, math.max(0.05, st.h), 0.5)
							p.CFrame = CFrame.lookAt(at, at + Vector3.new(-w.Z, 0, w.X))
						end
					end
					return S.alive(rec)
				end, L)
				S.say(A + UP * 4, "STAMPA IN CORSO...", cO, 0.9)
				S.show("label", P + UP * 4, { tx = "PIATTO MAGNETICO!", c = cW, size = 0.7 })
				S.anim(0.4, function(a)
					st.slide = S.ease.out(a)
				end)
				S.anim(0.55, function(a)
					st.np = A:Lerp(P, a) + side * (math.sin(a * math.pi * 6) * 1.2) + UP * 1.4
				end)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, NR do
							rim[i].Transparency = 0
						end
						S.warn(P, 3.2, 0.75, c)
						-- l'ugello gira attorno alle scarpe e il bordino cresce strato dopo strato
						S.anim(1, function(a)
							st.h = 1.3 * a
							local ang = a * math.pi * 12
							st.np = P + UP * (st.h + 0.9) + (side * math.cos(ang) + f * math.sin(ang)) * 1.6
						end)
					end },
					{ 0.85, function()
						S.show("label", P + UP * 7, { tx = "STAMPA 30%", c = cO, size = 0.7 })
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7.5, { tx = "70%... PRIMO STRATO PERFETTO!", c = cO, size = 0.8 })
						local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.3, 1, u)
						end
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "100%!", c = cO, size = 1.1 })
						S.fade(hot, 0.3)
						local p0 = st.np
						S.anim(0.4, function(a)
							st.np = p0:Lerp(P - side * 5 + UP * 1, a) + UP * (2 * math.sin(a * math.pi))
						end)
						S.say(P + UP * 6, "ORA VA STACCATA...", cW, 0.6)
						S.warn(P, 3.4, 0.85, c)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- il piatto flessibile si piega e torna giu' di scatto
						S.anim(0.12, function(a)
							st.flex = 0.35 * a
						end, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 5, { tx = "FLEX!", c = cW, size = 1 })
								S.hit(u, P, 3.4, 3 * k, { knock = 0, up = 12, stun = 0.3, fx = item.fx, bag = rec })
							end
							S.anim(0.25, function(a)
								st.flex = 0.35 * (1 - S.ease.bounce(a))
							end)
						end)
					end },
					{ 2.6, function()
						S.warn(P, 3.8, 0.85, c)
					end },
					{ 3.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- la testina passa rasoterra sul piatto e spinge via la stampa
						local done = false
						S.anim(0.3, function(a)
							st.np = (P - side * 5):Lerp(P + side * 7, a) + UP * 0.9
							if a > 0.4 then
								st.out = (a - 0.4) * 10
							end
							if not done and a >= 0.45 then
								done = true
								if S.alive(rec) and u.alive then
									S.show("label", P + UP * 6, { tx = "STAMPA STACCATA!", c = cO, size = 1.3 })
									S.show("props", P + UP * 1.5, { mode = "cube", c = cW, c2 = cO, n = 10, size = 0.5 })
									S.hit(u, P - side * 1.5, 3.8, 9 * k, { knock = 28, up = 8, fx = item.fx, bag = rec })
								end
							end
						end)
					end },
					{ 3.85, function()
						for i = 1, NR do
							S.fade(rim[i], 0.25)
						end
						S.fade(halves[1], 0.25)
						S.fade(halves[2], 0.25)
						S.fade(nozzle, 0.25)
					end },
				})
			end, "stampante_3d")
		end,
	}
end
