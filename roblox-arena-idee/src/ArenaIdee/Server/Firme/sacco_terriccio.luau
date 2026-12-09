-- SACCO DI TERRICCIO (stella Q, bomb): il sacco che scoppia e fa piovere zolle resta. In piu' ne arriva un
-- altro con due piedini che fa la CORSA COI SACCHI fino al nemico: "UNO! DUE! TRE!", tre balzi goffi, ognuno
-- col suo cerchio dove atterra. All'ultimo balzo gli piomba davanti, "TRAGUARDO!", si gonfia tutto
-- (il cerchio grande e' l'avviso)... e si strappa: "SBRAAAP!", una fontana di terriccio ricopre tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SACK = Color3.fromRGB(110, 80, 50)
	local LABEL = Color3.fromRGB(80, 160, 70)
	local SOIL = Color3.fromRGB(70, 50, 35)
	local FEET = Color3.fromRGB(240, 190, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SACK
			local cL = item.colors[2] or LABEL
			local c = G.fxColor(item.fx, SOIL)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = O + d * 3
				local L = 3.5
				local bag = S.part({ size = Vector3.new(2.4, 3.2, 1.8), color = cS, mat = "Fabric", life = L })
				local band = S.part({ size = Vector3.new(2.45, 1, 1.85), color = cL, mat = "Fabric", life = L })
				local knot = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cS, mat = "Fabric", life = L })
				local fl = S.part({ size = Vector3.new(0.7, 0.4, 1.1), color = FEET, life = L })
				local fr = S.part({ size = Vector3.new(0.7, 0.4, 1.1), color = FEET, life = L })
				-- st.pos = punto a terra; st.h = altezza del salto; st.sq = schiacciamento; st.fat = gonfiore
				local st = { pos = A, h = 0, sq = 1, fat = 1 }
				S.loop(function(dt, t)
					if not bag.Parent then
						return false
					end
					local w = 2.4 * st.fat / math.sqrt(st.sq)
					local hh = 3.2 * st.sq
					local base = st.pos + UP * st.h
					local cf = S.face(base + UP * (0.4 + hh / 2), d)
					bag.Size = Vector3.new(w, hh, 1.8 * st.fat)
					bag.CFrame = cf
					band.Size = Vector3.new(w + 0.05, 1, 1.8 * st.fat + 0.05)
					band.CFrame = cf
					knot.CFrame = cf * CFrame.new(0, hh / 2 + 0.3, 0)
					local wig = (st.fat > 1.05) and math.sin(t * 50) * 0.08 or 0
					bag.CFrame = cf * CFrame.Angles(0, 0, wig)
					fl.CFrame = S.face(base + UP * 0.2 + Vector3.new(-d.Z, 0, d.X) * 0.6 + d * 0.3, d)
					fr.CFrame = S.face(base + UP * 0.2 - Vector3.new(-d.Z, 0, d.X) * 0.6 + d * 0.3, d)
					return S.alive(rec)
				end, L)
				local stops = { A:Lerp(P, 0.4), A:Lerp(P, 0.72), P - d * 1.5 }
				local words = { "UNO!", "DUE!", "TRE!" }
				-- un balzo: accovacciato, su, giu' col suo cerchio
				local function hop(i, t0)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.pos
						local to = stops[i]
						S.warn(to + d * 0.5, 3, 0.6, c)
						S.say(bag, words[i], cL, 0.4)
						S.anim(0.15, function(a)
							st.sq = 1 - 0.3 * a
						end, function()
							S.anim(0.45, function(a)
								st.sq = 0.7 + 0.5 * math.sin(a * math.pi)
								st.pos = from:Lerp(to, a)
								st.h = 5 * 4 * a * (1 - a)
							end, function()
								st.h = 0
								st.sq = 0.75
								S.anim(0.12, function(a)
									st.sq = 0.75 + 0.25 * a
								end)
								S.show("label", to + UP * 4.5, { tx = "BUM!", c = cS, size = 0.7 })
								S.show("smoke", to + UP * 0.5, { c = SOIL, n = 2, r = 1.2 })
								if S.alive(rec) and u.alive then
									S.hit(u, to + d * 0.5, 3, 3 * k, { knock = 8, fx = item.fx, bag = rec })
								end
							end)
						end)
					end, "sacco_terriccio balzo")
				end
				hop(1, 0.05)
				hop(2, 0.7)
				hop(3, 1.35)
				S.seq({
					{ 2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(bag, "TRAGUARDO!", cL, 0.6)
						S.warn(P, 6, 0.75, c)
						S.anim(0.7, function(a)
							st.fat = 1 + 0.5 * a
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SBRAAAP!", c = c, size = 1.4 })
						S.show("props", st.pos + UP * 3, { mode = "ball", c = SOIL, n = 14, size = 0.5 })
						S.show("smoke", P + UP, { c = SOIL, n = 6, r = 4 })
						S.fx("thud", { pos = P, r = 6 })
						S.hit(u, P, 6, 8 * k, { slow = 2, knock = 10, up = 6, fx = item.fx, bag = rec })
						bag.Transparency = 1
						band.Transparency = 1
						S.fade(knot, 0.3)
						S.fade(fl, 0.3)
						S.fade(fr, 0.3)
						local heap = S.part({ shape = "Ball", size = Vector3.new(6, 1.6, 6), color = SOIL, mat = "Ground", life = 0.9 })
						heap.CFrame = CFrame.new(st.pos)
						S.fade(heap, 0.8)
					end },
				})
			end, "sacco_terriccio")
		end,
	}
end
