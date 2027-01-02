-- NOTA SUL REGISTRO (stella P, strike): il fulmine rosso che blocca resta. In piu' sotto il nemico si apre
-- il registro gigante e una penna rossa ci scrive sopra... ma invece della nota scrive una NOTA MUSICALE!
-- "OPS, REGISTRO SBAGLIATO!": la nota salta fuori dalla pagina e gli rimbalza addosso tre volte cantando
-- "DO!", "RE!", "MI!" (ogni salto ha il suo cerchio), poi chiude con un grande "FAAA!" che lo fa volare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local PAPER = Color3.fromRGB(250, 245, 228)
	local INK = Color3.fromRGB(35, 30, 45)
	local SINGS = { "DO!", "RE!", "MI!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cP = item.colors[2] or PAPER
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				-- il registro aperto per terra
				local pages = {}
				for s = -1, 1, 2 do
					pages[#pages + 1] = S.part({ size = Vector3.new(4.2, 0.25, 5.6), cf = S.face(P + side * (s * 2.2) + UP * 0.15, d), color = cP, life = L })
				end
				pages[3] = S.part({ size = Vector3.new(0.4, 0.3, 5.8), cf = S.face(P + UP * 0.2, d), color = cR, life = L })
				-- la nota (ancora invisibile) e la penna che la disegna
				local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.4, 1.8), color = INK, transp = 1, life = L })
				local stem = S.part({ size = Vector3.new(0.3, 3.4, 0.3), color = INK, transp = 1, life = L })
				local flag = S.part({ size = Vector3.new(1.4, 0.35, 0.3), color = INK, transp = 1, life = L })
				local pen = S.part({ size = Vector3.new(0.45, 3.2, 0.45), color = cR, life = 1.2 })
				local st = { pos = P + UP * 0.9, spin = 0, pen = true }
				S.loop(function(dt, t)
					if not head.Parent then
						return false
					end
					local base = S.face(st.pos, d) * CFrame.Angles(0, st.spin, 0)
					head.CFrame = base
					stem.CFrame = base * CFrame.new(0.8, 1.7, 0)
					flag.CFrame = base * CFrame.new(1.4, 3.1, 0) * CFrame.Angles(0, 0, -0.5)
					if st.pen and pen.Parent then
						pen.CFrame = CFrame.new(P + UP * 2.4 + side * (math.cos(t * 14) * 0.9) + d * (math.sin(t * 11) * 0.7)) * CFrame.Angles(0.4, 0, 0.3)
					end
					return true
				end, L)
				S.say(P + UP * 4, "SCRIVO UNA NOTA...", cR, 0.7)
				local parts = { head, stem, flag }
				for i = 1, 3 do
					G.after(0.15 + i * 0.15, function()
						if parts[i].Parent then
							parts[i].Transparency = 0
						end
					end, "nota disegna")
				end
				G.after(0.7, function()
					st.pen = false
					if pen.Parent then
						S.fly(pen, pen.Position, pen.Position + UP * 10 - d * 4, 0.4, 2)
					end
					S.say(P + UP * 5, "OPS, REGISTRO SBAGLIATO!", cR, 0.8)
				end, "nota ops")
				-- tre salti cantati e il gran finale
				local function hop(i, at)
					G.after(at, function()
						if not (S.alive(rec) and u.alive and head.Parent) then
							return
						end
						local big = i == 4
						local Q = (e and e.alive) and S.ground(G.pos(e)) or P
						local r = big and 4.5 or 3
						S.warn(Q, r, 0.55, c)
						local from = st.pos
						S.anim(0.5, function(a)
							st.pos = from:Lerp(Q + UP * 0.9, a) + UP * math.sin(a * math.pi) * (big and 9 or 5)
							st.spin = st.spin + (big and 0.4 or 0.15)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							if big then
								S.show("label", Q + UP * 6, { tx = "FAAA!", c = cR, size = 1.5 })
								S.show("ring", Q + UP, { c = cR, n = 3, r = 6 })
								S.hit(u, Q, r, 9 * k, { knock = 30, up = 22, fx = item.fx, bag = rec })
							else
								S.show("label", Q + UP * 5, { tx = SINGS[i], c = c, size = 0.8 + i * 0.15 })
								S.hit(u, Q, r, 3 * k, { knock = 4, fx = item.fx, bag = rec })
							end
						end)
					end, "nota salto")
				end
				hop(1, 0.9)
				hop(2, 1.5)
				hop(3, 2.1)
				hop(4, 2.7)
				G.after(3.4, function()
					for i = 1, 3 do
						S.fade(pages[i], 0.3)
						S.fade(parts[i], 0.3)
					end
				end, "nota fine")
			end, "nota_registro")
		end,
	}
end
