-- FLOPPY (stella L, throw): il dischetto volteggia e si pianta come sempre. In piu' un FLOPPY gigante
-- vola girando e si pianta in piedi accanto al nemico, "TAC!". La linguetta di metallo scorre, si apre e
-- sopra parte la barra "SALVATAGGIO..." (il cerchio sotto il nemico avvisa). A fine barra: "DISCO PIENO!",
-- il dischetto non ce la fa piu' e sputa fuori una pioggia di cubetti di dati che gli cadono addosso.
-- Poi "CLACK! ESPULSO!": il floppy salta fuori dal terreno e sparisce girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local SILVER = Color3.fromRGB(195, 200, 210)
	local LABEL = Color3.fromRGB(245, 245, 235)
	local BITS = { Color3.fromRGB(80, 220, 120), Color3.fromRGB(80, 170, 255), Color3.fromRGB(255, 220, 70) }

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
			local cB = item.colors[1] or BLACK
			local cS = item.colors[2] or SILVER
			local c = G.fxColor(item.fx, BITS[1])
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(P + side * 3.2)
				local L = 3.2
				local body = S.part({ size = Vector3.new(5, 5, 0.4), color = cB, life = L })
				local shutter = S.part({ size = Vector3.new(2.2, 1.7, 0.5), color = cS, mat = "Metal", life = L })
				local label = S.part({ size = Vector3.new(3.8, 2.2, 0.48), color = LABEL, life = L })
				local st = { cf = S.face(G.pos(u) + UP * 3, d), open = 0 }
				S.loop(function()
					if not body.Parent then
						return false
					end
					body.CFrame = st.cf
					shutter.CFrame = st.cf * CFrame.new(-0.4 + st.open * 1.6, 1.5, 0)
					label.CFrame = st.cf * CFrame.new(0, -1.1, 0)
					return S.alive(rec)
				end, L)
				local face = S.face(A + UP * 1.6, d)
				local from = G.pos(u) + UP * 3
				S.anim(0.3, function(a)
					st.cf = CFrame.new(from:Lerp(face.Position, a) + UP * 3 * math.sin(a * math.pi)) * (face - face.Position) * CFrame.Angles(0, a * math.pi * 4, 0)
				end, function()
					st.cf = face
					S.show("label", A + UP * 5, { tx = "TAC!", c = cS, size = 0.8 })
					S.fx("thud", { pos = A, r = 2 })
				end)
				S.warn(P, 4, 1.3, c)
				S.seq({
					{ 0.35, function()
						S.anim(0.3, function(a)
							st.open = a
						end)
						S.show("meter", body, { tx = "SALVATAGGIO", c = c, c2 = cS, dur = 0.9 })
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(body, "DISCO PIENO!", BITS[3], 0.8)
						S.shake(A, 0.3)
						for i = 1, 6 do
							local cube = S.part({ size = Vector3.new(0.9, 0.9, 0.9), color = BITS[(i % 3) + 1], neon = true, life = 0.9 })
							local a = i * math.pi / 3
							local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2 + UP * 0.5
							S.fly(cube, A + UP * 3, to, 0.3 + 0.03 * i, 5, function()
								S.fade(cube, 0.2)
							end)
						end
						S.show("glyphs", P + UP * 2, { tx = "01", c = c, n = 10 })
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BIT BIT BIT!", c = c, size = 1.2 })
						S.hit(u, P, 4, 9 * k, { knock = 14, up = 8, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.0, function()
						S.say(A + UP * 6, "CLACK! ESPULSO!", cS, 0.8)
						local top = st.cf
						S.anim(0.6, function(a)
							st.cf = top * CFrame.new(0, 7 * a, 0) * CFrame.Angles(0, a * math.pi * 3, 0)
							st.open = 1 - a
						end)
						S.fade(body, 0.7)
						S.fade(shutter, 0.7)
						S.fade(label, 0.7)
					end },
				})
			end, "floppy")
		end,
	}
end
