-- CESTISTA (stella R, strike): la schiacciata dall'alto resta. In piu' un secondo pallone parte in PALLEGGIO
-- A ZIG-ZAG verso il nemico: ogni rimbalzo cade su un cerchio acceso (l'avviso), "TUM! TUM! TUM!". Arrivato
-- da lui il pallone gli gira attorno alla vita tre volte, velocissimo, "FINTA... FINTA...", finche' il
-- nemico si confonde e si ritrova a gambe all'aria: "CHE FINTA!". Poi il pallone ti torna in mano: "PASSAGGIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or Color3.fromRGB(240, 130, 30)
				local c = G.fxColor(item.fx, cB)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = { A + d * 2, A:Lerp(P, 0.36) + side * 3.5, A:Lerp(P, 0.68) - side * 3.5, P }
				local L = 3.2
				local ball = S.model(item, { height = 1.6 })
				S.remove(ball, L)
				S.place(ball, CFrame.new(Q[1] + UP * 3))
				local dmg = { 3, 3, 4 }
				for i = 1, 3 do
					G.after(0.4 * (i - 1), function()
						S.warn(Q[i + 1], 2.8, 0.6, c)
					end, "cestista avviso")
					G.after(0.2 + 0.4 * (i - 1), function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fly(ball, Q[i] + UP * 0.8, Q[i + 1] + UP * 0.8, 0.4, 4, function()
							S.show("label", Q[i + 1] + UP * 4, { tx = "TUM!", c = cB, size = 0.7 + i * 0.15 })
							S.hit(u, Q[i + 1], 2.8, dmg[i] * k, { knock = 4, fx = item.fx, bag = rec })
						end, 1)
					end, "cestista palleggio")
				end
				S.seq({
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 3.4, 0.9, c)
						S.say(P + UP * 6, "FINTA... FINTA...", cB, 0.8)
						local C = P + UP * 2.2
						S.anim(0.9, function(a)
							if ball.Parent then
								local ang = a * math.pi * 6
								S.place(ball, CFrame.new(C + side * math.cos(ang) * 2.4 + d * math.sin(ang) * 2.4))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "CHE FINTA!", c = cB, size = 1.2 })
							local _, list = S.hit(u, P, 3.4, 7 * k, { knock = 6, up = 14, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								S.status(list[j].u, "confuse", 1.2, 1, u)
								S.show("glyphs", list[j].u, { tx = "?", c = cB, n = 4, mode = "orbit" })
							end
						end)
					end },
					{ 2.45, function()
						if not (ball.Parent and u.alive) then
							return
						end
						S.fly(ball, P + UP * 2, G.pos(u) + UP * 2, 0.45, 3, function()
							S.say(u.model, "PASSAGGIO!", cB, 0.6)
							S.fade(ball, 0.3)
						end, 1)
					end },
				})
			end, "cestista")
		end,
	}
end
