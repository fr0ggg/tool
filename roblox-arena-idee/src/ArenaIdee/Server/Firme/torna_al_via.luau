-- TORNA AL VIA (stella O, trap): le due caselle trappola che rispediscono lontano restano come sempre. In
-- piu' sotto il nemico si accende una casella ROSSA, "TORNA AL VIA!", e dietro di lui si srotola la pista
-- del tabellone: quattro caselle numerate fino alla casella VIA, con l'arco di partenza e la bandierina.
-- La casella rossa (il cerchio avvisa) scatta su come una catapulta, "BOING!", e lo spara all'indietro
-- mentre le caselle si accendono una dopo l'altra, "-1, -2, -3, -4"... e al VIA: "SI RIPARTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(240, 50, 50)
	local GREEN = Color3.fromRGB(80, 210, 110)
	local COLS = { Color3.fromRGB(255, 220, 80), Color3.fromRGB(120, 190, 255), Color3.fromRGB(255, 150, 200), Color3.fromRGB(255, 170, 80) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or Color3.fromRGB(250, 250, 250)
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
				local L = 3
				local Q = 2.8
				local red = S.part({ size = Vector3.new(Q, 0.3, Q), cf = S.face(P + UP * 0.15, d), color = cR, neon = true, life = L })
				local sq = {}
				for i = 1, 4 do
					local p = S.ground(P + d * (i * Q))
					sq[i] = { p = S.part({ size = Vector3.new(Q - 0.2, 0.2, Q - 0.2), cf = S.face(p + UP * 0.1, d), color = COLS[i], transp = 1, life = L }), pos = p }
					G.after(i * 0.06, function()
						if sq[i].p.Parent then
							sq[i].p.Transparency = 0
						end
					end, "via casella")
				end
				-- la casella VIA con l'arco di partenza
				local V = S.ground(P + d * (5.4 * Q))
				local start = S.part({ size = Vector3.new(Q * 1.8, 0.3, Q * 1.8), cf = S.face(V + UP * 0.15, d), color = GREEN, life = L })
				local posts = {}
				for s = -1, 1, 2 do
					posts[#posts + 1] = S.part({ size = Vector3.new(0.4, 5, 0.4), cf = S.face(V + side * (s * Q * 0.9) + UP * 2.5, d), color = cW, life = L })
				end
				local bar = S.part({ size = Vector3.new(Q * 1.8 + 0.4, 0.9, 0.3), cf = S.face(V + UP * 5.2, d), color = GREEN, neon = true, life = L })
				S.show("label", V + UP * 6.5, { tx = "VIA", c = GREEN, size = 0.9 })
				S.say(P + UP * 4, "TORNA AL VIA!", cR, 0.8)
				S.warn(P, 3, 0.75, c)
				G.after(0.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- la casella scatta su come una catapulta (cardine sul bordo davanti)
					local hinge = P - d * (Q * 0.5)
					S.anim(0.15, function(a)
						if red.Parent then
							red.CFrame = CFrame.new(hinge) * CFrame.fromAxisAngle(side, 0.9 * a) * CFrame.new(d * (Q * 0.5) + UP * 0.15) * CFrame.lookAt(Vector3.new(), d)
						end
					end)
					S.show("label", P + UP * 5, { tx = "BOING!", c = cR, size = 1.1 })
					S.hit(u, P - d * 1.2, 3.2, 8 * k, { knock = 70, up = 25, fx = item.fx, bag = rec })
					S.warn(V, Q, 0.7, GREEN)
					for i = 1, 4 do
						G.after(i * 0.13, function()
							if sq[i].p.Parent then
								sq[i].p.Material = Enum.Material.Neon
								S.show("label", sq[i].pos + UP * 2.5, { tx = "-" .. i, c = COLS[i], size = 0.6 })
							end
						end, "via conta")
					end
				end, "via catapulta")
				G.after(1.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", V + UP * 4, { tx = "SI RIPARTE!", c = GREEN, size = 1.1 })
					S.show("confetti", V + UP * 3, { c = GREEN, c2 = cW, n = 16 })
					S.hit(u, V, Q, 5 * k, { knock = 20, up = 12, stun = 0.5, fx = item.fx, bag = rec })
				end, "via arrivo")
				G.after(2.4, function()
					S.fade(red, 0.4)
					S.fade(start, 0.4)
					S.fade(bar, 0.4)
					for i = 1, #posts do
						S.fade(posts[i], 0.4)
					end
					for i = 1, 4 do
						S.fade(sq[i].p, 0.4)
					end
				end, "via fine")
			end, "torna_al_via")
		end,
	}
end
