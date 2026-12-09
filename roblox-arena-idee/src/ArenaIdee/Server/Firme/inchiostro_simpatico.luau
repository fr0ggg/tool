-- INCHIOSTRO SIMPATICO (stella M, bomb): la boccetta scoppia e macchia tutto come sempre. In piu' per terra
-- compaiono una dopo l'altra delle IMPRONTE d'inchiostro che vanno verso il nemico... ma chi cammina non si
-- vede! Arrivato da lui, ecco che spunta: una macchiolina d'inchiostro con gli occhioni, "CIAO! SONO
-- SIMPATICO!", che gli salta addosso in un ABBRACCIO appiccicoso, "SPLOTCH!". Poi ridacchia "ORA
-- SPARISCO!", diventa trasparente... e "PUF!" scoppia in uno spruzzo nero che lo lascia al buio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(30, 40, 110)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local DARK = Color3.fromRGB(10, 10, 20)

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
			local cI = item.colors[1] or INK
			local c = G.fxColor(item.fx, Color3.fromRGB(80, 90, 220))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local all = {}
				local function keep(p)
					all[#all + 1] = p
					return p
				end
				-- impronte di qualcuno che non si vede
				local dist = (P - O).Magnitude
				for i = 1, 6 do
					G.after((i - 1) * 0.15, function()
						if not S.alive(rec) then
							return
						end
						local f = (i / 7) * math.max(dist - 2, 3)
						local s = (i % 2 == 0) and 0.6 or -0.6
						keep(S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1.5), color = cI, life = 3.4,
							cf = S.face(O + d * f + side * s + UP * 0.06, d) * CFrame.Angles(0, 0, math.pi / 2) }))
					end, "inchiostro impronta")
				end
				S.say(O + d * 4 + UP * 3, "?!", cI, 0.6)
				S.warn(P, 4, 1.0, c)
				-- la macchiolina simpatica
				local st = { pos = P - d * 2.5, sq = 1, tr = 1, sz = 1 }
				local body = keep(S.part({ shape = "Ball", size = Vector3.new(3, 2.6, 3), color = cI, transp = 1, life = 3.4 }))
				local eyes, pups = {}, {}
				for i = 1, 2 do
					eyes[i] = keep(S.part({ shape = "Ball", size = Vector3.new(0.8, 0.9, 0.8), color = WHITE, transp = 1, life = 3.4 }))
					pups[i] = keep(S.part({ shape = "Ball", size = Vector3.new(0.4, 0.45, 0.4), color = DARK, transp = 1, life = 3.4 }))
				end
				local smile = keep(S.part({ size = Vector3.new(1, 0.15, 0.2), color = WHITE, transp = 1, life = 3.4 }))
				S.loop(function(dt, t)
					if not (body.Parent and S.alive(rec)) then
						return false
					end
					local w = st.sz * (1 + (1 - st.sq) * 0.8)
					local h = st.sz * st.sq
					local cf = S.face(st.pos + UP * (1.3 * h), -d) * CFrame.new(0, math.abs(math.sin(t * 8)) * 0.3 * st.sq, 0)
					body.Size = Vector3.new(3 * w, 2.6 * h, 3 * w)
					body.CFrame = cf
					body.Transparency = st.tr
					for i = 1, 2 do
						local x = (i == 1) and -0.55 or 0.55
						eyes[i].CFrame = cf * CFrame.new(x * w, 0.4 * h, -1.3 * w)
						pups[i].CFrame = cf * CFrame.new(x * w, 0.4 * h, -1.6 * w)
						eyes[i].Transparency = st.tr
						pups[i].Transparency = st.tr
					end
					smile.CFrame = cf * CFrame.new(0, -0.3 * h, -1.45 * w)
					smile.Transparency = st.tr
					return true
				end, 3.4)
				S.seq({
					{ 0.75, function()
						S.anim(0.3, function(a)
							st.tr = 1 - a * 0.9
						end)
						S.say(body, "CIAO! SONO SIMPATICO!", cI, 0.9)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- ABBRACCIO: salta addosso e si spiaccica
						local from = st.pos
						S.anim(0.2, function(a)
							st.pos = from:Lerp(P, a) + UP * (3 * 4 * a * (1 - a))
						end, function()
							st.sq = 0.45
							S.show("label", P + UP * 5, { tx = "SPLOTCH!", c = cI, size = 1.2 })
							S.show("smoke", P + UP, { c = cI, n = 5 })
							local _, list = S.hit(u, P, 4, 7 * k, { knock = 4, fx = item.fx, bag = rec })
							for n = 1, #(list or {}) do
								S.status(list[n].u, "glue", 1.0, 1, u)
							end
						end)
					end },
					{ 1.6, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.3, function(a)
							st.sq = 0.45 + 0.55 * S.ease.back(a)
						end)
						S.say(body, "IH IH... ORA SPARISCO!", cI, 0.8)
						S.warn(P, 5, 0.7, c)
						S.anim(0.7, function(a)
							st.tr = 0.1 + 0.8 * a
							st.sz = 1 + 0.35 * a
						end)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PUF!", c = cI, size = 1.4 })
						S.show("props", P + UP * 2, { mode = "ball", c = cI, n = 10, size = 0.6 })
						S.show("flash", P, { c = DARK, r = 7 })
						S.fx("poof", { c = cI, pos = P + UP * 2, r = 4 })
						S.hit(u, P, 5, 6 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
						S.remove(body)
						for i = 1, 2 do
							S.remove(eyes[i])
							S.remove(pups[i])
						end
						S.remove(smile)
					end },
					{ 3.0, function()
						for i = 1, #all do
							if all[i].Parent then
								S.fade(all[i], 0.4)
							end
						end
					end },
				})
			end, "inchiostro simpatico")
		end,
	}
end
