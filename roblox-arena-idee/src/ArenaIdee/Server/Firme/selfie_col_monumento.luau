-- SELFIE COL MONUMENTO (stella R, strike): tiri fuori il bastone dei selfie e lontano, alle spalle del nemico,
-- sale da terra una TORRE inventata a fasce bianche e color pietra con la cupoletta. "LA PRENDO CON DUE
-- DITA!": e' la classica foto in prospettiva, e dal cielo scendono un pollice e un indice giganti col guanto
-- bianco... ma sbagliano mira e PIZZICANO il nemico (il cerchio e' l'avviso): "PIZZICATO!", lui resta appeso a
-- mezz'aria. Sul telefono parte il conto alla rovescia, "CLIC!", flash. Poi l'indice si carica e gli da' un
-- buffetto che lo spedisce via: "TIC!". E tu guardi la foto: "LA TORRE E' VENUTA BENISSIMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 243, 235)
	local STONE = Color3.fromRGB(200, 185, 150)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local PHONE = Color3.fromRGB(35, 35, 45)
	local SEG, SH = 3, 2.4
	local H = 0.6 + SEG * SH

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
			local stick = S.part({ size = Vector3.new(0.16, 0.16, 3), color = PHONE, mat = "Metal", life = 3.7 })
			local phone = S.part({ size = Vector3.new(0.9, 1.6, 0.12), color = PHONE, life = 3.7 })
			S.loop(function()
				if not (phone.Parent and u.root) then
					return false
				end
				local cf = u.root.CFrame * CFrame.new(1.2, 1.5, -1) * CFrame.Angles(0.6, 0.4, 0)
				stick.CFrame = cf * CFrame.new(0, 0, -1.5)
				phone.CFrame = cf * CFrame.new(0, 0.5, -3.1) * CFrame.Angles(0, math.pi, 0)
				return u.alive
			end, 3.7)
			S.say(u.model, "LA PRENDO CON DUE DITA!", STONE, 1)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cA = item.colors[1] or WHITE
				local cB = item.colors[2] or STONE
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 70))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- la torre sta lontana, dietro il nemico, e resta sempre dritta
				local B = P + d * 12 + side * 2
				local L = 3.4
				local segs = {}
				for i = 1, SEG do
					segs[i] = S.part({ size = Vector3.new(2.4 - i * 0.2, SH, 2.4 - i * 0.2), color = (i % 2 == 1) and cA or cB, mat = "Marble", life = L })
				end
				local dome = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cB, mat = "Marble", life = L })
				local palm = S.part({ size = Vector3.new(2.6, 2.4, 1.2), color = GLOVE, life = L })
				local thumb = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.9, 0.9), color = GLOVE, life = L })
				local index = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.85, 0.85), color = GLOVE, life = L })
				-- y: salita della torre; hy: altezza della mano; gap: apertura delle dita; cock: indice caricato
				local st = { y = -H, hy = 30, gap = 2.6, cock = 0, at = P }
				local face = CFrame.lookAt(Vector3.new(0, 0, 0), -d)
				S.loop(function(dt, t)
					if not palm.Parent then
						return false
					end
					for i = 1, SEG do
						segs[i].CFrame = CFrame.new(B + UP * (st.y + 0.6 + SH * (i - 0.5)))
					end
					dome.CFrame = CFrame.new(B + UP * (st.y + H + 0.6))
					local hc = CFrame.new(st.at + UP * (4.2 + st.hy)) * face
					palm.CFrame = hc * CFrame.new(0, 2.4, 0.6)
					thumb.CFrame = hc * CFrame.new(-st.gap / 2 - 0.4, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2 - 0.2)
					index.CFrame = hc * CFrame.new(st.gap / 2 + 0.4, 0.4, 0) * CFrame.Angles(st.cock, 0, math.pi / 2 + 0.2)
					return true
				end, L)
				S.anim(0.5, function(a)
					st.y = -H * (1 - S.ease.back(a))
				end)
				S.fx("uproot", { pos = B, r = 2.5 })
				local victim
				S.seq({
					{ 0.4, function()
						S.warn(P, 3, 0.75, c)
						S.anim(0.6, function(a)
							st.hy = 30 * (1 - S.ease.out(a))
						end)
					end },
					{ 1.0, function()
						S.anim(0.15, function(a)
							st.gap = 2.6 - 1.6 * a
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PIZZICATO!", c = c, size = 1.2 })
						S.fx("pop", { c = GLOVE, pos = P + UP * 4, r = 2 })
						local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, up = 12, stun = 1.2, fx = item.fx, bag = rec })
						victim = list and list[1] and list[1].u
						S.anim(0.4, function(a)
							st.hy = 1.5 * a
						end)
						S.show("count", phone, { n = 3, tx = "CLIC!", c = cA, c2 = c, dur = 1 })
					end },
					{ 1.3, function()
						-- la mano segue chi ha pizzicato
						S.loop(function()
							if not palm.Parent or st.cock < 0 then
								return false
							end
							if victim and victim.alive then
								local vp = G.pos(victim)
								st.at = st.at:Lerp(Vector3.new(vp.X, P.Y, vp.Z), 0.3)
							end
							return true
						end, 1.2)
					end },
					{ 1.6, function()
						S.warn(S.ground(st.at), 3.4, 0.7, c)
						S.say(palm, "UN BUFFETTO...", GLOVE, 0.5)
						S.anim(0.5, function(a)
							st.gap = 1 + 1.6 * a
							st.cock = 0.9 * a
						end)
					end },
					{ 2.15, function()
						S.show("flash", P, { c = Color3.new(1, 1, 1), r = 30 })
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(st.at)
						st.cock = -0.8
						S.show("label", Q + UP * 6, { tx = "TIC!", c = c, size = 1.4 })
						S.shake(Q, 0.5)
						S.hit(u, Q - d * 2, 3.4, 9 * k, { knock = 34, up = 8, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						S.say(u.model, "LA TORRE E' VENUTA BENISSIMO!", STONE, 0.9)
						S.anim(0.4, function(a)
							st.hy = 1.5 + 25 * a * a
						end)
					end },
					{ 3.0, function()
						for _, p in ipairs({ segs[1], segs[2], segs[3], dome }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "selfie_col_monumento")
		end,
	}
end
