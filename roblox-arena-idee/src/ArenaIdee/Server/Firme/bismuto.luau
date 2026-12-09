-- BISMUTO (stella O, throw): il cristallo arcobaleno che rimbalza resta. In piu' davanti a te cresce una
-- SCALINATA DI BISMUTO, un gradino iridescente dopo l'altro ("TIC TIC TIC!"), che scende fino al nemico.
-- In cima compare un cubone di bismuto che si butta giu' per le scale a capriole, "TOC! TOC! TOC!", sempre
-- piu' veloce, e con l'ultimo salto gli atterra in testa (il cerchio e' l'avviso): "BONK!", e lui vede
-- arcobaleni che girano. Poi la scala si sbriciola in tanti cubetti colorati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRIS = {
		Color3.fromRGB(150, 80, 220), Color3.fromRGB(240, 190, 60), Color3.fromRGB(60, 210, 200),
		Color3.fromRGB(230, 90, 170), Color3.fromRGB(90, 140, 255),
	}
	local N = 6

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or IRIS[1], item.colors[2] or IRIS[2], item.colors[3] or IRIS[3], IRIS[4], IRIS[5] }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local D = math.max(8, (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude)
				local gap = (D - 4) / N
				local L = 3.8
				local steps, tops = {}, {}
				for i = 1, N do
					local h = (N + 1 - i) * 1.1
					local q = O + d * (2 + gap * (i - 0.5))
					tops[i] = q + UP * h
					steps[i] = S.part({ size = Vector3.new(2.6, h, math.max(1.4, gap)), color = cols[1 + (i - 1) % 5], mat = "Foil", life = L, cf = S.face(q + UP * (h / 2 - h), d) })
				end
				local cube = S.part({ size = Vector3.new(2, 2, 2), color = cols[2], mat = "Foil", transp = 1, life = L })
				-- grow[i] = gradino che spunta (0..1), cp = dove sta il cubo, spin = capriola, fall = gradini che cadono
				local st = { grow = {}, cp = tops[1] + UP * 1, spin = 0, fall = 0, show = false }
				for i = 1, N do
					st.grow[i] = 0
				end
				S.loop(function(dt, t)
					if not steps[1].Parent then
						return false
					end
					for i = 1, N do
						local s = steps[i]
						if s.Parent then
							local h = s.Size.Y
							local q = O + d * (2 + gap * (i - 0.5))
							local y = h / 2 - h * (1 - st.grow[i]) - st.fall * (i * 0.6)
							s.CFrame = S.face(q + UP * y, d)
							s.Color = cols[1 + math.floor(t * 3 + i) % 5]
						end
					end
					if st.show and cube.Parent then
						cube.Transparency = 0
						cube.CFrame = S.face(st.cp, d) * CFrame.Angles(-st.spin * math.pi / 2, 0, 0)
						cube.Color = cols[1 + math.floor(t * 5) % 5]
					end
					return S.alive(rec)
				end, L)
				for i = 1, N do
					G.after(0.07 * i, function()
						S.anim(0.2, function(a)
							st.grow[i] = S.ease.back(a)
						end)
					end, "bismuto gradino")
				end
				S.show("label", tops[1] + UP * 3, { tx = "TIC TIC TIC!", c = cols[3], size = 0.9 })
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.show = true
						S.fx("spawn", { c = cols[1], pos = st.cp, r = 2 })
						S.say(st.cp, "GIU' PER LE SCALE!", cols[2], 0.7)
						S.warn(P, 4, 1.45, c)
					end },
					{ 0.85, function()
						local t0 = 0
						for i = 2, N + 1 do
							local dur = 0.24 - i * 0.015
							local a0 = (i == 2) and st.cp or (tops[i - 1] + UP * 1)
							local b0 = (i <= N) and (tops[i] + UP * 1) or (P + UP * 1.2)
							local first = (i == 2)
							G.after(t0, function()
								if not S.alive(rec) then
									return
								end
								local from = first and st.cp or a0
								S.anim(dur, function(a)
									st.cp = from:Lerp(b0, a) + UP * math.sin(a * math.pi) * (i <= N and 1.2 or 3)
									st.spin = (i - 2) + a
								end)
								if i <= N and i % 2 == 0 then
									S.show("label", b0 + UP * 2, { tx = "TOC!", c = cols[1 + i % 5], size = 0.7 })
								end
							end, "bismuto salto")
							t0 = t0 + dur
						end
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BONK!", c = cols[4], size = 1.4 })
						S.show("rainbow", P, { c = cols[1], r = 4 })
						S.fx("thud", { pos = P, r = 3 })
						local n, list = S.hit(u, P, 4, 10 * k, { knock = 12, up = 6, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.6)
						end
					end },
					{ 2.25, function()
						S.show("props", P + UP * 2, { c = cols[3], n = 10, mode = "cube" })
						S.anim(0.6, function(a)
							st.fall = a * 4
						end)
						S.fade(cube, 0.4)
					end },
				})
			end, "bismuto")
		end,
	}
end
