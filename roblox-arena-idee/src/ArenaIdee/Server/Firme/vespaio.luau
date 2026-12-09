-- VESPAIO (stella N, build): il vespaio appeso che spara pungiglioni a raffica resta. In piu' tre vespe
-- escono dal nido ronzando e si mettono IN FILA, attaccate una dietro l'altra, puntate sul nemico come
-- un unico PUNGIGLIONE GIGANTE (la corsia gialla per terra e' l'avviso). "PRONTI..." "ZIIING!": il
-- pungiglione sfreccia lungo la corsia e lo punge di passaggio, poi le vespe si sparpagliano e tornano a casa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WASP = Color3.fromRGB(255, 200, 40)
	local BLACK = Color3.fromRGB(30, 28, 25)
	local WING = Color3.fromRGB(230, 240, 255)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[3] or WASP
			local c = G.fxColor(item.fx, WASP)
			local L = 3.4
			local nest = S.ground(spot) + UP * 5
			local body, band, wing = {}, {}, {}
			for i = 1, 3 do
				body[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.8), color = cY, life = L })
				band[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.15, 1.15), color = BLACK, life = L })
				wing[i] = S.part({ size = Vector3.new(2, 0.08, 0.7), color = WING, transp = 0.5, life = L })
			end
			local tip = S.part({ size = Vector3.new(0.3, 0.3, 1.8), color = BLACK, transp = 1, life = L })
			-- f: 0 = ronzano liberi attorno al nido, 1 = in fila; at = punta della fila mentre vola
			local st = { f = 0, A = nest, d = dir, at = nil }
			S.loop(function(dt, t)
				if not body[1].Parent then
					return false
				end
				local head = st.at or st.A
				for i = 1, 3 do
					local a = t * 8 + i * 2.1
					local free = nest + Vector3.new(math.cos(a) * 2.2, math.sin(a * 1.3) * 0.7, math.sin(a) * 2.2)
					local p = free:Lerp(head - st.d * ((i - 1) * 1.7), st.f)
					local ahead = (st.f > 0.5) and st.d or Vector3.new(-math.sin(a), 0, math.cos(a))
					local cf = CFrame.lookAt(p, p + ahead)
					body[i].CFrame = cf
					band[i].CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					wing[i].CFrame = cf * CFrame.new(0, 0.6, 0.1) * CFrame.Angles(0, 0, math.sin(t * 60) * 0.4)
				end
				tip.Transparency = (st.f > 0.9) and 0 or 1
				tip.CFrame = CFrame.lookAt(head + st.d * 1.6, head + st.d * 3)
				return true
			end, L)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(nest, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(spot) + d * 1.5 + UP * 1.6
				local B = S.ground(P) + d * 6 + UP * 1.6
				st.d = d
				st.A = A
				S.say(body[1], "IN FILA!", cY, 0.6)
				S.anim(0.4, function(a)
					st.f = S.ease.out(a)
				end)
				local len = (Vector3.new(B.X, 0, B.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude
				local lane = S.part({ size = Vector3.new(2.6, 0.1, math.max(1, len)), color = c, neon = true, transp = 0.6, life = 1.1, cf = S.face(S.ground(A:Lerp(B, 0.5)) + UP * 0.08, d) })
				S.fade(lane, 1)
				S.warn(P, 3, 0.95, c)
				S.seq({
					{ 0.5, function()
						S.say(A + UP * 3, "PRONTI...", c, 0.5)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "ZIIING!", c = cY, size = 1.3 })
						local seen = {}
						local prev = A
						S.anim(0.3, function(a)
							local p = A:Lerp(B, a)
							st.at = p
							local hit = S.sweep(u, prev, p, 2.6, 10 * k, { knock = 18, up = 6, slow = 1, fx = item.fx, bag = rec }, seen)
							for j = 1, #hit do
								S.show("label", G.pos(hit[j]) + UP * 4, { tx = "PUNTO!", c = c, size = 0.9 })
							end
							prev = p
						end)
					end },
					{ 1.45, function()
						-- le vespe si sparpagliano e tornano al nido
						st.A = st.at or B
						st.at = nil
						S.say(st.A + UP * 2, "BZZ BZZ!", cY, 0.6)
						S.anim(0.7, function(a)
							st.f = 1 - a
						end)
					end },
					{ 2.6, function()
						for i = 1, 3 do
							S.fade(body[i], 0.3)
							S.fade(band[i], 0.3)
							S.fade(wing[i], 0.3)
						end
						S.fade(tip, 0.3)
					end },
				})
			end, "vespaio")
		end,
	}
end
