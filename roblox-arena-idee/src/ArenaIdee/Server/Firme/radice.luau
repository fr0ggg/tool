-- RADICE (stella J, strike): le radici in fila che bloccano restano. In piu' accanto al nemico la terra
-- si apre e le radici si intrecciano in un enorme simbolo di RADICE QUADRATA, alto come un albero, con
-- la sbarra di legno proprio sopra la sua testa (il cerchio e' l'avviso). "RADICE QUADRATA!": la sbarra
-- cala di colpo e lo schiaccia. Poi il conto torna: "= 2!" e due radichette spuntano ai suoi lati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local DARK = Color3.fromRGB(80, 55, 30)

	-- un tronchetto di radice tra due punti
	local function seg(p, a, b, th)
		if not p.Parent then
			return
		end
		local len = math.max(0.1, (b - a).Magnitude)
		p.Size = Vector3.new(th, th, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local wood = item.colors[1] or WOOD
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 230, 90))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- i quattro punti del simbolo: piccolo tratto, punta in basso, cima, fine della sbarra
				local A = P - side * 7 + UP * 3
				local B = P - side * 5.2
				local C = P - side * 3.4 + UP * 8
				local D = P + side * 4.5 + UP * 8
				local parts = {}
				for i = 1, 3 do
					parts[i] = S.part({ size = Vector3.new(1, 1, 1), color = (i == 3) and DARK or wood, mat = "Wood", life = 3.4, cf = CFrame.new(B - UP * 3) })
				end
				local cap = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, mat = "Grass", life = 3.4, cf = CFrame.new(D) })
				S.fx("uproot", { pos = B, r = 3 })
				S.say(P + UP * 10, "UN PROBLEMA DI MATEMATICA...", c, 1)
				-- le radici crescono e disegnano il simbolo
				S.anim(0.6, function(a)
					local s = S.ease.out(a)
					seg(parts[1], B, B:Lerp(A, s), 0.9)
					seg(parts[2], B, B:Lerp(C, s), 1.1)
					local bs = math.max(0, (a - 0.5) * 2)
					seg(parts[3], C, C:Lerp(D, bs), 1.2)
					if cap.Parent then
						cap.CFrame = CFrame.new(C:Lerp(D, bs))
					end
				end)
				S.warn(P, 4, 1.1, c)
				S.show("label", D + UP * 2, { tx = "QUANTO FA?", c = c, size = 1.1 })
				S.seq({
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- la sbarra cala di colpo
						local C2, D2 = P - side * 3.4 + UP * 1.2, P + side * 4.5 + UP * 1.2
						S.anim(0.12, function(a)
							seg(parts[3], C:Lerp(C2, a), D:Lerp(D2, a), 1.2)
							seg(parts[2], B, C:Lerp(C2, a), 1.1)
							if cap.Parent then
								cap.CFrame = CFrame.new(D:Lerp(D2, a))
							end
						end)
						S.show("label", P + UP * 7, { tx = "RADICE QUADRATA!", c = c, size = 1.2 })
						S.fx("thud", { pos = P, r = 4 })
						S.shake(P, 1)
						S.hit(u, P, 4, 9 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
						-- avviso delle due radichette del risultato
						S.warn(P + side * 3.5, 2.2, 0.6, wood)
						S.warn(P - side * 3.5, 2.2, 0.6, wood)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "= 2!", c = wood, size = 1.4 })
						for i = 1, 2 do
							local q = P + side * ((i == 1) and 3.5 or -3.5)
							local sp = S.part({ shape = "Wedge", size = Vector3.new(1.2, 0.2, 1.2), color = wood, mat = "Wood", life = 1.2, cf = CFrame.new(q) })
							S.anim(0.15, function(a)
								if sp.Parent then
									sp.Size = Vector3.new(1.2, 0.2 + 4 * a, 1.2)
									sp.CFrame = CFrame.new(q + UP * (0.1 + 2 * a))
								end
							end, function()
								S.fade(sp, 0.8)
							end)
							S.hit(u, q, 2.2, 4 * k, { knock = 8, up = 12, fx = item.fx, bag = rec })
						end
						for i = 1, 3 do
							S.fade(parts[i], 1)
						end
						S.fade(cap, 1)
					end },
				})
			end, "radice")
		end,
	}
end
