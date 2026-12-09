-- SELFIE COL MONUMENTO (stella R, strike): tiri fuori il bastone dei selfie e alle spalle del nemico sale da
-- terra una TORRE inventata, a fasce bianche e color pietra con la cupoletta in cima, che pende gia' un
-- pochino. "FACCIAMO FINTA DI REGGERLA!": dal cielo scende un DITONE col guanto bianco, come nelle foto
-- ricordo, e sul telefono parte il conto alla rovescia (il cerchio e la scia per terra sono l'avviso).
-- "CLIC!"... il dito sfiora la cima e la torre cade davvero, dritta sul nemico: "OPS!". Poi controlli la
-- foto: "E' VENUTA MOSSA... RIFACCIAMO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 243, 235)
	local STONE = Color3.fromRGB(200, 185, 150)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local PHONE = Color3.fromRGB(35, 35, 45)
	local SEG, SH = 4, 2.6
	local H = 0.8 + SEG * SH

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
			S.say(u.model, "FACCIAMO FINTA DI REGGERLA!", STONE, 1)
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
				-- la torre sta oltre il nemico e cade verso di te, passandogli sopra
				local B = P + d * 6
				local tip = B - d * H
				local L = 3.4
				local plinth = S.part({ size = Vector3.new(3.8, 0.8, 3.8), color = cB, mat = "Concrete", life = L })
				local segs = {}
				for i = 1, SEG do
					segs[i] = S.part({ size = Vector3.new(2.7 - i * 0.12, SH, 2.7 - i * 0.12), color = (i % 2 == 1) and cA or cB, mat = "Marble", life = L })
				end
				local dome = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cB, mat = "Marble", life = L })
				local palm = S.part({ size = Vector3.new(2.4, 2, 1.2), color = GLOVE, life = L })
				local finger = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.8, 0.8), color = GLOVE, life = L })
				-- y: salita; th: caduta (0 dritta, pi/2 a terra); fy: altezza del ditone
				local st = { y = -H, th = 0.08, fy = 30 }
				local look = CFrame.lookAt(B, B + d)
				S.loop(function(dt, t)
					if not plinth.Parent then
						return false
					end
					local lay = st.th / (math.pi / 2)
					local cf = CFrame.new(UP * (st.y + 1.3 * lay)) * look * CFrame.Angles(st.th, 0, 0)
					plinth.CFrame = cf * CFrame.new(0, 0.4, 0)
					for i = 1, SEG do
						segs[i].CFrame = cf * CFrame.new(0, 0.8 + SH * (i - 0.5), 0)
					end
					dome.CFrame = cf * CFrame.new(0, H + 0.9, 0)
					local top = B + UP * (H + 1.6) + d * 2.2
					palm.CFrame = CFrame.lookAt(top + UP * st.fy + d * 1.5, top + UP * st.fy + d * 1.5 - d)
					finger.CFrame = CFrame.lookAt(top + UP * st.fy, top + UP * st.fy - d) * CFrame.Angles(0, math.pi / 2, 0)
					return true
				end, L)
				S.anim(0.5, function(a)
					st.y = -H * (1 - S.ease.back(a))
				end)
				S.fx("uproot", { pos = B, r = 3 })
				S.seq({
					{ 0.5, function()
						S.warn(P, 3.4, 1.25, c)
						S.warn(B - d * (H * 0.8), 2.6, 1.25, c)
						S.show("count", phone, { n = 3, tx = "CLIC!", c = cA, c2 = c, dur = 1.2 })
						S.anim(0.7, function(a)
							st.fy = 30 * (1 - S.ease.out(a))
						end)
					end },
					{ 1.25, function()
						S.show("label", B + UP * (H + 3), { tx = "TIC!", c = GLOVE, size = 0.8 })
						S.anim(0.5, function(a)
							st.th = 0.08 + (math.pi / 2 - 0.08) * a * a
						end)
						S.anim(0.4, function(a)
							st.fy = 18 * a
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("flash", P, { c = Color3.new(1, 1, 1), r = 30 })
						S.show("label", P + UP * 6, { tx = "OPS!", c = c, size = 1.4 })
						S.fx("thud", { pos = P, r = 5 })
						S.shake(P, 0.7)
						S.show("props", tip + UP, { mode = "cube", c = cB, n = 8, size = 0.5 })
						S.line(u, B, tip, 2.4, 10 * k, { knock = 10, up = 14, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 1.95, function()
						S.anim(0.3, function(a)
							st.th = math.pi / 2 - 0.12 * math.sin(a * math.pi)
						end)
					end },
					{ 2.4, function()
						S.say(u.model, "E' VENUTA MOSSA... RIFACCIAMO?", STONE, 0.9)
					end },
					{ 2.9, function()
						for _, p in ipairs({ plinth, segs[1], segs[2], segs[3], segs[4], dome, palm, finger }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "selfie_col_monumento")
		end,
	}
end
