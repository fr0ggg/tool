-- TRASCINA E RILASCIA (stella O, uproot): prendi la finestra enorme e la molli sui nemici come sempre. In piu'
-- sotto il nemico si accende una ZONA DI RILASCIO: un quadrato tratteggiato azzurro con un grosso "+" verde
-- che pulsa sopra, "RILASCIA QUI" (e' l'avviso). Da te partono in fila tre icone di file (una cartella gialla,
-- un foglio bianco, una foto azzurra) che ondeggiano per aria, ognuna seguita dalla sua copia trasparente
-- come un fantasmino. Sopra la zona si mollano una dopo l'altra: "PLOF! PLOF! PLOOOF!": "3 ELEMENTI SPOSTATI".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(90, 180, 255)
	local GREEN = Color3.fromRGB(60, 200, 90)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local FILES = {
		{ Color3.fromRGB(250, 200, 60), Vector3.new(3, 2.2, 0.5) },
		{ Color3.fromRGB(250, 250, 250), Vector3.new(2.2, 3, 0.4) },
		{ Color3.fromRGB(110, 190, 255), Vector3.new(3, 2.4, 0.4) },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or SKY)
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
				local L = 3.4
				local zone = S.face(P, d)
				-- bordo tratteggiato: due trattini per lato
				local dash = {}
				for side = 0, 3 do
					for j = -1, 1, 2 do
						local cf = zone * CFrame.Angles(0, side * math.pi / 2, 0) * CFrame.new(j * 2, 0.15, -4.5)
						dash[#dash + 1] = S.part({ size = Vector3.new(2.6, 0.2, 0.35), color = c, neon = true, transp = 0.2, cf = cf, life = L })
					end
				end
				local badge = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = GREEN, neon = true, life = L })
				local plusA = S.part({ size = Vector3.new(0.5, 2, 0.5), color = WHITE, life = L })
				local plusB = S.part({ size = Vector3.new(1.9, 0.5, 0.5), color = WHITE, life = L })
				local icons, ghosts, st = {}, {}, {}
				local start = G.pos(u) + UP * 5
				for i = 1, 3 do
					icons[i] = S.part({ size = FILES[i][2], color = (i == 1) and (item.colors[2] or FILES[i][1]) or FILES[i][1], life = L })
					ghosts[i] = S.part({ size = FILES[i][2], color = FILES[i][1], transp = 0.7, life = L })
					st[i] = { pos = start, ghost = start, spin = 0 }
				end
				S.loop(function(dt, t)
					if not badge.Parent then
						return false
					end
					local bcf = S.face(P + UP * 11, -d) * CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
					local pulse = 1 + 0.12 * math.sin(t * 9)
					badge.Size = Vector3.new(0.4, 3.2 * pulse, 3.2 * pulse)
					badge.CFrame = bcf
					plusA.CFrame = S.face(P + UP * 11, -d) * CFrame.new(0, 0, -0.3)
					plusB.CFrame = plusA.CFrame
					for i = 1, 3 do
						local s = st[i]
						s.ghost = s.ghost:Lerp(s.pos, math.min(1, dt * 7))
						local cf = S.face(s.pos, -d) * CFrame.Angles(0, 0, math.sin(t * 6 + i) * 0.25 + s.spin)
						icons[i].CFrame = cf
						ghosts[i].CFrame = S.face(s.ghost, -d)
					end
					return S.alive(rec)
				end, L)
				S.say(u.model, "TRASCINA...", c, 0.8)
				S.show("label", P + UP * 14, { tx = "RILASCIA QUI", c = c, size = 1 })
				S.warn(P, 4.3, 2.0, c)
				-- le icone volano in fila ondeggiando fino a sopra la zona
				for i = 1, 3 do
					local hover = P + UP * (7 + i * 0.4) + d:Cross(UP) * ((i - 2) * 1.6)
					G.after(i * 0.2, function()
						local from = st[i].pos
						S.anim(0.75, function(a)
							local side = d:Cross(UP) * math.sin(a * math.pi * 2) * 2
							st[i].pos = from:Lerp(hover, S.ease.inOut(a)) + side * (1 - a) + UP * math.sin(a * math.pi) * 3
						end)
					end, "trascina volo")
				end
				local function drop(i)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local from = st[i].pos
					local last = (i == 3)
					S.anim(0.16, function(a)
						st[i].pos = from:Lerp(P + UP * 1.2, a * a)
						st[i].spin = a * 0.6
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (6 + i), { tx = last and "PLOOOF!" or "PLOF!", c = FILES[i][1], size = last and 1.3 or 0.9 })
						S.fx("thud", { pos = P, r = last and 4.5 or 3 })
						if last then
							S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 10, stun = 0.6, fx = item.fx, bag = rec })
							S.shake(P, 0.5)
						else
							S.hit(u, P, 4, 4 * k, { knock = 5, fx = item.fx, bag = rec })
						end
						S.fade(icons[i], 0.5)
						S.fade(ghosts[i], 0.3)
					end)
				end
				S.seq({
					{ 1.45, function() drop(1) end },
					{ 1.8, function() drop(2) end },
					{ 2.15, function()
						S.warn(P, 4.5, 0.55, GREEN)
					end },
					{ 2.6, function() drop(3) end },
					{ 3.0, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 9, { tx = "3 ELEMENTI SPOSTATI", c = GREEN, size = 1 })
						for i = 1, #dash do
							S.fade(dash[i], 0.3)
						end
						S.fade(badge, 0.3)
						S.fade(plusA, 0.3)
						S.fade(plusB, 0.3)
					end },
				})
			end, "trascina_rilascia")
		end,
	}
end
