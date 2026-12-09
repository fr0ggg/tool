-- SCENDIBAGNO (stella S, trap): il tappetino a molla che fa volare fino al soffitto resta. In piu' un tappetino
-- azzurro scivola sotto i piedi del nemico, "SCIUUU!", e si scopre che e' un TAPPETINO-MARE: la stoffa fa le
-- onde e la BALENA disegnata sopra si mette a nuotargli attorno, sempre piu' vicina, "SPLISH SPLASH..." (il
-- cerchio avvisa). Poi sparisce sotto di lui... e "FFFSSSH!": lo spruzzo della balena lo spara in alto. Mentre
-- ricade, la balena salta fuori dal tappeto con un tuffo a pancia in giu', "SPLASH!", e poi torna disegnata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MAT = Color3.fromRGB(110, 190, 240)
	local WHALE = Color3.fromRGB(40, 90, 170)
	local FOAM = Color3.fromRGB(235, 248, 255)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cM = item.colors[1] or MAT
				local cW = item.colors[2] or FOAM
				local c = G.fxColor(item.fx, cM)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local mat = S.part({ size = Vector3.new(7, 0.2, 5), color = cM, mat = "Fabric", life = L })
				local waves = {}
				for i = 1, 2 do
					waves[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.05, 1, 1), color = cW, transp = 0.5, life = L })
				end
				local whale = S.part({ size = Vector3.new(1.4, 0.12, 2.6), color = WHALE, life = L })
				local tail = S.part({ shape = "Wedge", size = Vector3.new(1.6, 0.12, 0.8), color = WHALE, life = L })
				local eye = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.15, 0.3), color = cW, life = L })
				-- mpos = dove sta il tappeto, r/ang = giro della balena, y = salto, dive = sotto il tappeto
				local st = { mpos = O + d * 2, r = 2.6, ang = 0, y = 0, dive = false, spin = 0 }
				S.loop(function(dt, t)
					if not mat.Parent then
						return false
					end
					mat.CFrame = S.face(st.mpos + UP * 0.12, d) * CFrame.Angles(math.sin(t * 6) * 0.03, 0, math.cos(t * 5) * 0.03)
					for i = 1, 2 do
						local s = ((t * 0.9 + i * 0.5) % 1)
						waves[i].Size = Vector3.new(0.05, 1 + s * 4, 1 + s * 4)
						waves[i].Transparency = 0.4 + s * 0.6
						waves[i].CFrame = CFrame.new(st.mpos + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
					end
					st.ang = st.ang + dt * 4
					local wp = st.mpos + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.r
					local fwd = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
					local cf = S.face(wp + UP * (0.26 + st.y), fwd) * CFrame.Angles(st.spin, 0, 0)
					local tr = st.dive and 1 or 0
					whale.Transparency = tr
					tail.Transparency = tr
					eye.Transparency = tr
					whale.CFrame = cf
					tail.CFrame = cf * CFrame.new(0, 0, 1.6) * CFrame.Angles(math.pi / 2, 0, 0)
					eye.CFrame = cf * CFrame.new(0.4, 0.08, -0.8)
					return S.alive(rec)
				end, L)
				S.show("label", O + UP * 4, { tx = "SCIUUU!", c = cM, size = 0.8 })
				local m0 = st.mpos
				S.anim(0.35, function(a)
					st.mpos = m0:Lerp(P, S.ease.out(a))
				end)
				S.warn(P, 3.5, 1.05, c)
				S.seq({
					{ 0.35, function()
						S.show("bubble", P + UP * 5, { tx = "IL TAPPETINO E' UN MARE!", c = cW })
						S.anim(0.95, function(a)
							st.r = 2.6 * (1 - a) + 0.2
						end)
					end },
					{ 0.75, function()
						S.show("label", P + UP * 5, { tx = "SPLISH SPLASH...", c = cW, size = 0.7 })
					end },
					{ 1.3, function()
						st.dive = true
						S.show("props", P + UP * 0.5, { c = cW, n = 5, mode = "ball" })
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "FFFSSSH!", c = cW, size = 1.3 })
						S.fx("geyser", { c = cW, pos = P, r = 3 })
						S.hit(u, P, 3.5, 8 * k, { knock = 2, up = 30, fx = item.fx, bag = rec })
					end },
					{ 1.8, function()
						S.warn(P, 4.5, 0.65, c)
						st.dive = false
						st.r = 0
						S.anim(0.6, function(a)
							st.y = 8 * math.sin(a * math.pi)
							st.spin = -a * math.pi
						end)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.y = 0
						st.spin = 0
						st.r = 1.5
						S.show("label", P + UP * 6, { tx = "SPLASH!", c = cM, size = 1.2 })
						S.show("ring", P + UP, { c = cW, r = 5 })
						S.hit(u, P, 4.5, 5 * k, { knock = 32, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						S.fade(mat, 0.4)
						S.fade(whale, 0.4)
						S.fade(tail, 0.4)
						S.fade(eye, 0.4)
						for i = 1, 2 do
							S.fade(waves[i], 0.4)
						end
					end },
				})
			end, "scendibagno")
		end,
	}
end
