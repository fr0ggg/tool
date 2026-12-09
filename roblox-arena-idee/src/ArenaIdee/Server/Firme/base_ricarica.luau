-- BASE DI RICARICA (stella N, build): la pedana che ronza e ricarica chi le sta vicino resta. In piu' una
-- seconda base spunta accanto a te con la sua pila disegnata sopra che si riempie, "CARICA... 100%!". E'
-- TROPPO carica: il cavo con la spina striscia fuori come un serpentello fino al nemico, lo annusa
-- ("BZZ?"), e si infila nella presa per terra sotto di lui (il cerchio e' l'avviso): "SCARICA!", la
-- corrente lo scuote tutto e la pila torna giu'. La base sospira contenta: "AAAH... 1%".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 242, 245)
	local NEON = Color3.fromRGB(60, 255, 120)
	local CABLE = Color3.fromRGB(35, 35, 40)
	local NC = 8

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
			local cW = item.colors[1] or WHITE
			local cN = item.colors[2] or NEON
			local c = G.fxColor(item.fx, cN)
			local L = 3.8
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local B = S.ground(G.pos(u)) - side * 3.5
			S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.6, 3.6), color = cW, life = L, cf = CFrame.new(B + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2) })
			S.part({ shape = "Cylinder", size = Vector3.new(0.65, 2.4, 2.4), color = cN, neon = true, transp = 0.3, life = L, cf = CFrame.new(B + UP * 0.32) * CFrame.Angles(0, 0, math.pi / 2) })
			local frame = S.part({ size = Vector3.new(1.4, 2.6, 0.3), color = cW, transp = 0.5, life = L, cf = S.face(B + UP * 3.5, dir) })
			local fill = S.part({ size = Vector3.new(1.1, 0.1, 0.35), color = cN, neon = true, life = L })
			local segs = {}
			for i = 1, NC do
				segs[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = CABLE, life = L, cf = CFrame.new(B + UP * 0.5) })
			end
			local plug = S.part({ size = Vector3.new(0.8, 0.6, 1), color = cW, life = L, cf = CFrame.new(B + UP * 0.6) })
			-- lvl = carica della pila (0..1), head = posizione della spina, path = da dove parte il cavo
			local st = { lvl = 0, head = B + UP * 0.6, d = dir }
			S.loop(function(dt, t)
				if not fill.Parent then
					return false
				end
				local h = math.max(0.1, 2.3 * st.lvl)
				fill.Size = Vector3.new(1.1, h, 0.35)
				fill.CFrame = frame.CFrame * CFrame.new(0, -1.15 + h / 2, 0)
				local from = B + UP * 0.6
				local to = st.head
				local dd = to - from
				local perp = Vector3.new(-st.d.Z, 0, st.d.X)
				for i = 1, NC do
					local a = i / (NC + 1)
					segs[i].CFrame = CFrame.new(from + dd * a + perp * math.sin(a * 9 - t * 10) * 0.6 * math.min(1, dd.Magnitude / 6))
				end
				plug.CFrame = S.face(to, st.d)
				return true
			end, L)
			S.say(frame, "CARICA...", cN, 0.6)
			S.anim(0.6, function(a)
				st.lvl = a
			end, function()
				S.say(frame, "100%!", cN, 0.6)
			end)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(B, P)
				if d.Magnitude > 0.1 then
					st.d = d
				end
				local near = P - st.d * 1.5 + UP * 0.5
				S.warn(P, 3.5, 1.5, c)
				G.after(0.35, function()
					local from = st.head
					S.anim(0.7, function(a)
						st.head = from:Lerp(near, a)
					end, function()
						S.say(plug, "BZZ?", cW, 0.5)
						S.anim(0.3, function(a)
							st.head = near + UP * math.sin(a * math.pi * 2) * 0.6
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							st.head = P + UP * 0.2
							S.show("label", P + UP * 5.5, { tx = "SCARICA!", c = cN, size = 1.3 })
							S.show("bolt", P, { c = c })
							S.fx("pulse", { c = c, pos = P, r = 3.5 })
							S.hit(u, P, 3.5, 7 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = rec })
							S.anim(0.5, function(a)
								st.lvl = 1 - 0.99 * a
							end, function()
								S.say(frame, "AAAH... 1%", cW, 0.8)
							end)
						end)
					end)
				end, "ricarica cavo")
			end, "ricarica mira")
		end,
	}
end
