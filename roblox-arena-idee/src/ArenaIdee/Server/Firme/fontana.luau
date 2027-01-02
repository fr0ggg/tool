-- FONTANA (stella F, colpo): una fontana di pietra sale dal terreno davanti a te e comincia lo
-- SPETTACOLO D'ACQUA: a terra si accende una fila di cerchietti verso il nemico e i getti zampillano
-- uno dopo l'altro, sempre piu' vicini a lui, come in una danza ("FIUU!"). Il gran finale e' un geyser
-- enorme proprio sotto i suoi piedi che lo spara in aria ("SPLASH!"), con l'arcobaleno sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 190, 255)
	local N = 3

	-- una colonna d'acqua che sale e poi ricade
	local function jet(pos, h, w, c, time)
		local col = S.part({ shape = "Cylinder", size = Vector3.new(0.2, w, w), cf = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.35, life = time + 0.3 })
		S.anim(time, function(a)
			if col.Parent then
				local hh = h * math.sin(math.pi * math.min(1, a * 1.3))
				hh = math.max(0.2, hh)
				col.Size = Vector3.new(hh, w, w)
				col.CFrame = CFrame.new(pos + UP * hh / 2) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end, function()
			S.remove(col)
		end)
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
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local c = G.fxColor(item.fx, item.colors[2] or WATER)
			local R = math.max(6, (item.x and item.x.radius or 8) * 0.8) * sz
			dir = dir or S.dir(u)
			local F = S.ground(G.pos(u) + dir * 4)
			local fount = S.model(item, { height = 4 * sz })
			S.remove(fount, 4)
			-- sale dal terreno
			S.anim(0.4, function(a)
				if fount.Parent then
					S.place(fount, S.face(F - UP * (4 * sz) * (1 - S.ease.out(a)), dir))
				end
			end)
			S.shake(F, 0.6)
			S.say(F + UP * 6, "SI APRE LO SPETTACOLO!", c, 0.9)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				-- bersaglio bloccato: il nemico vicino o un punto davanti
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or (F + dir * 16))
				local d = G.flatDir(F, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = (Vector3.new(P.X, 0, P.Z) - Vector3.new(F.X, 0, F.Z)).Magnitude
				-- l'avviso del gran finale resta acceso fino al geyser
				S.warn(P, R, 1.55, c)
				-- la danza: getti in fila verso il nemico
				for i = 1, N do
					local J = S.ground(F + d * (L * i / (N + 1)))
					local side = Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and 1.2 or -1.2)
					J = S.ground(J + side)
					G.after(0.25 * (i - 1), function()
						if not S.alive(rec) then
							return
						end
						S.warn(J, 2.5, 0.55, c)
						G.after(0.55, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							jet(J, 6 + i * 2, 1.6, c, 0.7)
							S.show("label", J + UP * (7 + i * 2), { tx = "FIUU!", c = c, size = 0.6 })
							S.hit(u, J, 2.5, 3 * k, { knock = 10, up = 25, fx = item.fx, bag = rec })
						end, "fontana")
					end, "fontana")
				end
				-- il gran finale
				G.after(1.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					jet(P, 16 * sz, R * 0.9, c, 1.1)
					for j = 1, 4 do
						local a = j * math.pi / 2
						jet(P + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 0.6, 8 * sz, 1.2, c, 0.9)
					end
					S.fx("geyser", { c = c, pos = P, r = R })
					S.show("label", P + UP * 10, { tx = "SPLASH!", c = c, size = 1.4 })
					S.show("rainbow", P + UP * 2, { r = R })
					S.shake(P, 1.2)
					S.hit(u, P, R, 10 * k, { knock = 20, up = 60, fx = item.fx, bag = rec })
				end, "fontana")
			end, "fontana")
			G.after(3.4, function()
				if fount.Parent then
					S.anim(0.5, function(a)
						if fount.Parent then
							S.place(fount, S.face(F - UP * (4 * sz) * a, dir))
						end
					end)
				end
			end, "fontana")
		end,
	}
end
