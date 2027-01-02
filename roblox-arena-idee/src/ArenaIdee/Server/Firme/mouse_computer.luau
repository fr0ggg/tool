-- MOUSE DEL COMPUTER (stella O, throw): il mouse lanciato col filo che ti torna in mano resta. In piu'
-- accanto al nemico atterra un MOUSE GIGANTE che si crede un topo vero: agita il filo come una coda e
-- squittisce "SQUIT! SQUIT!", poi gira la rotellina e scivola fino a lui (il cerchio avvisa). Alza il tasto
-- sinistro come una bocca, "CLIC!", e lo schiaccia giu'; poi il destro, "CLIC DESTRO!", che lo fa saltare
-- in aria. Alla fine scappa via squittendo, con la coda al vento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NT = 4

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
			local cA = item.colors[1] or Color3.fromRGB(215, 215, 220)
			local cB = item.colors[2] or Color3.fromRGB(30, 30, 35)
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 220, 255))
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
				local A = P + side * 6 - d * 2
				local f = G.flatDir(A, P)
				local C = P - f * 3.2
				local L = 3.5
				local body = S.part({ size = Vector3.new(4, 1.4, 5.6), color = cA, life = L })
				local dome = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cA, life = L })
				local lb = S.part({ size = Vector3.new(1.85, 0.4, 2.8), color = cA, life = L })
				local rb = S.part({ size = Vector3.new(1.85, 0.4, 2.8), color = cA, life = L })
				local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.1, 1.1), color = cB, life = L })
				local tail = {}
				for i = 1, NT do
					tail[i] = S.part({ size = Vector3.new(0.3, 0.3, 1.3), color = cB, life = L })
				end
				-- pos = centro; face = dove guarda; l/r = angolo dei tasti; spin = rotellina; wag = coda
				local st = { pos = A + UP * 12, face = f, l = 0, r = 0, spin = 0, wag = 1 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					st.spin = st.spin + dt * 6
					local base = CFrame.lookAt(st.pos, st.pos + st.face)
					body.CFrame = base * CFrame.new(0, 0.7, 0)
					dome.CFrame = base * CFrame.new(0, 0.2, 1.2)
					lb.CFrame = base * CFrame.new(-0.98, 1.6, -1.4) * CFrame.new(0, 0, 1.4) * CFrame.Angles(st.l, 0, 0) * CFrame.new(0, 0, -1.4)
					rb.CFrame = base * CFrame.new(0.98, 1.6, -1.4) * CFrame.new(0, 0, 1.4) * CFrame.Angles(st.r, 0, 0) * CFrame.new(0, 0, -1.4)
					wheel.CFrame = base * CFrame.new(0, 1.8, -1.6) * CFrame.Angles(st.spin, 0, 0)
					local prev = base * CFrame.new(0, 0.5, 3.1)
					for i = 1, NT do
						local cf = prev * CFrame.Angles(0, math.sin(t * 12 - i) * 0.5 * st.wag, 0) * CFrame.new(0, 0, 0.6)
						tail[i].CFrame = cf
						prev = cf * CFrame.new(0, 0, 0.6)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.pos = (A + UP * 12):Lerp(A, a * a)
				end, function()
					S.fx("thud", { pos = A, r = 3 })
					S.say(dome, "SQUIT! SQUIT!", cA, 0.8)
				end)
				S.seq({
					{ 0.75, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", A + UP * 5, { tx = "SCROLL!", c = c, size = 0.8 })
						S.warn(P, 3.6, 0.95, c)
						local s0 = st.spin
						S.anim(0.4, function(a)
							st.pos = A:Lerp(C, S.ease.inOut(a))
							st.spin = s0 + a * 25
						end)
					end },
					{ 1.2, function()
						S.anim(0.3, function(a)
							st.l = 0.6 * S.ease.back(a)
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.08, function(a)
							st.l = 0.6 * (1 - a)
						end)
						S.show("label", P + UP * 6, { tx = "CLIC!", c = cA, size = 1.1 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.6, 6 * k, { knock = 3, stun = 0.4, fx = item.fx, bag = rec })
						S.warn(P, 4, 0.65, c)
						S.anim(0.4, function(a)
							st.r = 0.7 * S.ease.back(a)
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.08, function(a)
							st.r = 0.7 * (1 - a)
						end)
						S.show("label", P + UP * 7, { tx = "CLIC DESTRO!", c = c, size = 1.3 })
						S.show("ring", P + UP, { c = c, r = 4 })
						S.hit(u, P, 4, 7 * k, { knock = 14, up = 22, fx = item.fx, bag = rec })
					end },
					{ 2.75, function()
						if not S.alive(rec) then
							return
						end
						S.say(dome, "SQUIIIT!", cA, 0.6)
						st.wag = 2
						st.face = f * -1
						local p1 = st.pos
						S.anim(0.5, function(a)
							st.pos = p1 - f * 10 * a
						end)
						for _, p in ipairs({ body, dome, lb, rb, wheel, tail[1], tail[2], tail[3], tail[4] }) do
							S.fade(p, 0.6)
						end
					end },
				})
			end, "mouse_computer")
		end,
	}
end
