-- PENNA ROSSA (stella M, strike): sopra il nemico compare la parola "ERORE" e una penna rossa gigante la
-- legge picchiettando, "VEDIAMO UN PO'...". Manca una lettera! La penna lancia giu' un enorme segno di
-- inserimento a punta "^" che gli cade in testa: "MANCA UNA R!". Poi lo sottolinea due volte, due righe rosse
-- per terra che gli passano sotto i piedi. Infine la penna si drizza e diventa un punto esclamativo: "ATTENZIONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 30, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cR)
			local L = 3.6
			local body = S.part({ shape = "Cylinder", size = Vector3.new(6, 1.1, 1.1), color = cR, life = L })
			local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.2, 1.2), color = cW, life = L })
			local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cR, neon = true, life = L })
			local cap = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.25, 1.25), color = cR, mat = "Glass", life = L })
			local st = { pos = S.ground(spot) + UP * 18, pt = Vector3.new(0.3, -1, 0).Unit, capOff = false }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local pt = st.pt
				local side = Vector3.new(1, 0, 0)
				if math.abs(pt.X) > 0.9 then
					side = Vector3.new(0, 0, 1)
				end
				local cf = CFrame.lookAt(st.pos - pt * 3.4, st.pos, side) * CFrame.Angles(0, math.pi / 2, 0)
				body.CFrame = cf
				band.CFrame = cf * CFrame.new(-1.6, 0, 0)
				tip.CFrame = CFrame.new(st.pos)
				if not st.capOff then
					cap.CFrame = cf * CFrame.new(-3.4, 0, 0)
				end
				return true
			end, L)
			local P = S.ground(spot)
			local d = dir
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local fd = G.flatDir(G.pos(u), P)
				if fd.Magnitude > 0.1 then
					d = fd
				end
				S.say(P + UP * 9, "ERORE", cW, 1.3)
				S.warn(P, 3.5, 0.75, c)
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from:Lerp(P + UP * 11 - d * 3, S.ease.out(a)) + UP * math.abs(math.sin(a * math.pi * 3)) * 0.8
				end, function()
					S.say(body, "VEDIAMO UN PO'...", cR, 0.6)
				end)
			end, "penna rossa")
			S.seq({
				{ 0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- il segno di inserimento: due stecche a V rovesciata che cadono a punta in giu'... sul nemico
					local side = Vector3.new(-d.Z, 0, d.X)
					local arms = {}
					for i = 1, 2 do
						arms[i] = S.part({ size = Vector3.new(0.7, 4, 0.7), color = cR, neon = true, life = 1.4 })
					end
					S.anim(0.25, function(a)
						local top = P + UP * (14 - 9.5 * a * a)
						for i = 1, 2 do
							local s = i == 1 and 1 or -1
							arms[i].CFrame = S.face(top - side * s * 1, d) * CFrame.fromAxisAngle(d, s * 0.5) * CFrame.new(0, -1.8, 0)
						end
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7, { tx = "MANCA UNA R!", c = cR, size = 1.1 })
						S.say(P + UP * 9, "ERRORE", cR, 0.8)
						S.hit(u, P, 3.5, 6 * k, { knock = 4, stun = 0.5, fx = item.fx, bag = rec })
						S.fade(arms[1], 0.4)
						S.fade(arms[2], 0.4)
					end)
				end },
				{ 1.15, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					for j = 1, 2 do
						local off = d * (j == 1 and -0.8 or 0.8)
						local A = P + off - side * 7
						local lane = S.part({ size = Vector3.new(14, 0.06, 1.2), color = c, neon = true, transp = 0.6, life = 0.7, cf = S.face(P + off + UP * 0.08, d) })
						G.after(0.6 + (j - 1) * 0.3, function()
							S.fade(lane, 0.1)
							if not u.alive then
								return
							end
							local seen = {}
							local prev = A
							local line = S.part({ size = Vector3.new(0.2, 0.2, 1.4), color = cR, neon = true, life = 1.2 })
							S.anim(0.2, function(a)
								local now = A + side * 14 * a
								st.pos = now + UP * 0.8
								st.pt = (side * 0.5 - UP).Unit
								line.Size = Vector3.new(math.max(0.2, 14 * a), 0.2, 1.4)
								line.CFrame = S.face(A:Lerp(now, 0.5) + UP * 0.12, d)
								S.sweep(u, prev + UP, now + UP, 2, 3 * k, { knock = 3, fx = item.fx, bag = rec }, seen)
								prev = now
							end, function()
								S.fade(line, 0.6)
							end)
							if j == 2 then
								S.show("label", P + UP * 6, { tx = "SOTTOLINEATO!", c = cR, size = 1 })
							end
						end, "penna riga")
					end
				end },
				{ 2.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local from = st.pos
					S.anim(0.3, function(a)
						st.pos = from:Lerp(P + UP * 9, a)
						st.pt = (d * 0.05 - UP).Unit
					end)
					S.say(P + UP * 13, "ATTENZIONE!", cR, 0.9)
					S.warn(P, 5, 0.7, c)
				end },
				{ 3.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local from = st.pos
					S.anim(0.12, function(a)
						st.pos = from:Lerp(P + UP * 2.2, a * a)
					end, function()
						if not u.alive then
							return
						end
						st.capOff = true
						S.fly(cap, cap.Position, P + d * 2.5 + UP * 0.6, 0.35, 3)
						S.show("label", P + UP * 8, { tx = "!", c = cR, size = 2 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 5, 9 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
						S.fade(body, 0.4)
						S.fade(band, 0.4)
						S.fade(tip, 0.4)
						S.fade(cap, 0.6)
					end)
				end },
			})
		end,
	}
end
