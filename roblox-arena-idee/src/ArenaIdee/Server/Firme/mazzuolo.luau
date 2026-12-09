-- MAZZUOLO (stella I, melee): i colpi gommosi che fanno rimbalzare restano. Al primo colpo e poi ogni quarto
-- per terra si posa una fila di piastrelle storte fino al nemico, e un mazzuolo di gomma gigante le mette in
-- bolla una per una: "TOC! TOC! TOC!", ogni piastrella si accende prima di essere battuta. L'ultima e' sotto
-- al nemico ed e' di gomma anche lei: il colpo la fa scattare come un trampolino, "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TILE = Color3.fromRGB(235, 225, 210)
	local GROUT = Color3.fromRGB(150, 145, 140)

	local function tiles(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		local k = S.mul(item)
		local rubber = item.colors[1] or Color3.fromRGB(35, 35, 40)
		local wood = item.colors[2] or Color3.fromRGB(210, 180, 130)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 230, 255))
		local from = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 20))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local N = 4
		local A = from + d * 3
		local step = (P - A) / (N - 1)
		local row = {}
		for i = 1, N do
			local q = A + step * (i - 1)
			local tilt = (i % 2 == 0) and 0.18 or -0.15
			local p = S.part({ size = Vector3.new(3.4, 0.4, 3.4), cf = S.face(q + UP * 0.35, d) * CFrame.Angles(tilt, 0, -tilt), color = (i == N) and c or TILE, mat = "Marble", life = 2.6 })
			S.part({ size = Vector3.new(3.8, 0.1, 3.8), cf = S.face(q + UP * 0.05, d), color = GROUT, life = 2.6 })
			row[i] = { p = p, q = q, at = 0.6 + (i - 1) * 0.4 }
			S.warn(q, (i == N) and 4 or 2.6, row[i].at, (i == N) and c or wood)
		end
		-- il mazzuolo: testa di gomma e manico
		local head = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.2, 2.2), color = rubber, life = 2.6 })
		local stick = S.part({ size = Vector3.new(0.5, 0.5, 4.5), color = wood, mat = "Wood", life = 2.6 })
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { pos = A + UP * 6, squash = 1 }
		S.loop(function()
			if not head.Parent then
				return false
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(0, math.pi / 2, 0)
			head.Size = Vector3.new(3.2 * st.squash, 2.2 / math.sqrt(st.squash), 2.2 / math.sqrt(st.squash))
			head.CFrame = cf
			stick.CFrame = CFrame.lookAt(st.pos - d * 2.4 + UP * 0.6, st.pos - d * 4 + UP * 1.6)
			return true
		end, 2.6)
		S.say(u.model, "IN BOLLA!", wood, 0.7)
		for i = 1, N do
			local r = row[i]
			G.after(r.at - 0.2, function()
				if not head.Parent then
					return
				end
				local p0 = st.pos
				S.anim(0.2, function(a)
					st.pos = p0:Lerp(r.q + UP * 1.6 + side * 0.01, a * a)
				end, function()
					if not (u.alive and r.p.Parent) then
						return
					end
					r.p.CFrame = S.face(r.q + UP * 0.25, d)
					local last = i == N
					S.anim(last and 0.5 or 0.15, function(a)
						st.squash = last and (1 + 0.6 * math.sin(a * math.pi * 3) * (1 - a)) or (1 + 0.3 * (1 - a))
						st.pos = r.q + UP * (1.6 + 4 * math.sin(a * math.pi))
					end)
					if last then
						S.show("label", r.q + UP * 6, { tx = "BOING!", c = c, size = 1.5 })
						S.fx("jump", { c = c, pos = r.q })
						S.hit(u, r.q, 4, 7 * k, { knock = 10, up = 24, fx = item.fx, bag = w })
						S.fade(head, 0.6)
						S.fade(stick, 0.6)
					else
						S.show("label", r.q + UP * 4, { tx = "TOC!", c = wood, size = 0.8 })
						S.fx("thud", { pos = r.q, r = 2 })
						S.hit(u, r.q, 2.6, 2 * k, { knock = 4, fx = item.fx, bag = w })
					end
				end)
			end, "mazzuolo toc")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tileBusy or 0) then
				return
			end
			w.tileBusy = G.now() + 2.6
			tiles(ps, item, w)
		end,
	}
end
