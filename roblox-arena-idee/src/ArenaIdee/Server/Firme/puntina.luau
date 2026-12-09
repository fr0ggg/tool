-- PUNTINA (stella J, trap): le puntine sparse a terra restano. In piu' dietro al nemico spunta una
-- bacheca di sughero e davanti a lui cala un foglio bianco "AVVISO" (il cerchio e' l'avviso). Quattro
-- puntine saltano su da terra e lo appendono ai quattro angoli, "TIC! TIC! TIC! TIC!": "AFFISSO!", resta
-- inchiodato alla bacheca. Poi qualcuno strappa l'avviso: "STRAAAP!", il foglio si spacca in due, le
-- puntine schizzano via e lui vola lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORK = Color3.fromRGB(190, 140, 90)
	local FRAME = Color3.fromRGB(120, 80, 50)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local SILVER = Color3.fromRGB(200, 200, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.3
				local bcf = S.face(P + d * 2.2, d)
				local board = S.part({ size = Vector3.new(8, 7, 0.6), cf = bcf * CFrame.new(0, -4, 0), color = CORK, mat = "Sand", life = L })
				local frame = S.part({ size = Vector3.new(8.8, 7.8, 0.4), cf = bcf * CFrame.new(0, -4, 0.3), color = FRAME, mat = "Wood", life = L })
				S.anim(0.35, function(a)
					local y = -4 + 7.5 * S.ease.back(a)
					board.CFrame = bcf * CFrame.new(0, y, 0)
					frame.CFrame = bcf * CFrame.new(0, y, 0.3)
				end)
				-- il foglio: due meta' che poi si strappano
				local pcf = S.face(P - d * 0.9, d)
				local halfL = S.part({ size = Vector3.new(2.4, 5.5, 0.08), cf = pcf * CFrame.new(-1.2, 12, 0), color = PAPER, life = L })
				local halfR = S.part({ size = Vector3.new(2.4, 5.5, 0.08), cf = pcf * CFrame.new(1.2, 12, 0), color = PAPER, life = L })
				S.anim(0.45, function(a)
					local y = 12 - 8.8 * S.ease.out(a)
					halfL.CFrame = pcf * CFrame.new(-1.2, y, 0) * CFrame.Angles(0, 0, math.sin(a * 9) * 0.1 * (1 - a))
					halfR.CFrame = pcf * CFrame.new(1.2, y, 0) * CFrame.Angles(0, 0, math.sin(a * 9) * 0.1 * (1 - a))
				end)
				S.warn(P, 3.2, 1.2, c)
				S.say(halfL, "AVVISO", c, 1.2)
				-- le quattro puntine
				local corners = { Vector3.new(-2.1, 5.6, 0), Vector3.new(2.1, 5.6, 0), Vector3.new(-2.1, 1, 0), Vector3.new(2.1, 1, 0) }
				local pins = {}
				for i = 1, 4 do
					G.after(0.55 + (i - 1) * 0.16, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local goal = pcf * CFrame.new(corners[i]) * CFrame.new(0, 0, 0.2)
						local from = S.ground(P + Vector3.new(math.cos(i * 1.7), 0, math.sin(i * 1.7)) * 5) + UP * 0.3
						local head = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.9, 0.9), color = cR, life = L })
						local needle = S.part({ size = Vector3.new(0.12, 0.12, 0.7), color = SILVER, mat = "Metal", life = L })
						pins[i] = { head, needle }
						S.anim(0.18, function(a)
							local p = from:Lerp(goal.Position, a) + UP * math.sin(a * math.pi) * 2
							local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
							head.CFrame = cf
							needle.CFrame = CFrame.lookAt(p + d * 0.4, p + d)
						end)
						S.show("label", goal.Position + UP * 1.2, { tx = "TIC!", c = cR, size = 0.6 })
						S.hit(u, P, 3.2, 1.5 * k, { knock = 0, fx = item.fx, bag = rec })
						if i == 4 then
							S.show("label", P + UP * 8, { tx = "AFFISSO!", c = c, size = 1.2 })
							local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								S.status(list[j].u, "glue", 1.3, 1, u)
							end
						end
					end, "puntina tic")
				end
				G.after(1.75, function()
					if S.alive(rec) and u.alive then
						S.warn(P, 4, 0.55, Color3.fromRGB(255, 230, 90))
						S.say(P + UP * 7, "...CHI LO STACCA?", PAPER, 0.6)
					end
				end, "puntina avviso")
				G.after(2.3, function()
					local l0, r0 = halfL.Position, halfR.Position
					local sd = Vector3.new(-d.Z, 0, d.X)
					S.fly(halfL, l0, l0 - sd * 6 - d * 3, 0.5, 3, function()
						S.fade(halfL, 0.3)
					end, 2)
					S.fly(halfR, r0, r0 + sd * 6 - d * 3, 0.5, 3, function()
						S.fade(halfR, 0.3)
					end, 2)
					for i = 1, #pins do
						for j = 1, 2 do
							local p = pins[i][j]
							if p and p.Parent then
								S.fly(p, p.Position, S.ground(p.Position - d * 5 + sd * (i - 2.5) * 2) + UP * 0.3, 0.45, 3)
							end
						end
					end
					S.fade(board, 0.6)
					S.fade(frame, 0.6)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "STRAAAP!", c = c, size = 1.3 })
					S.show("props", P + UP * 3, { c = PAPER, n = 8, mode = "wedge" })
					S.hit(u, P, 4, 7 * k, { knock = 34, up = 14, fx = item.fx, bag = rec })
				end, "puntina strappo")
			end, "puntina")
		end,
	}
end
