-- RAGGIO DI LUCE (stella T, strike): la linea di luce che squarcia il terreno resta. In piu' davanti a te
-- spunta una finestra di legno con le persiane chiuse e dietro un sole che sbadiglia: "DORMIGLIONE...".
-- Le persiane si socchiudono e dalle fessure passano tre strisce di sole che si stendono per terra fino al
-- nemico (l'avviso), col pulviscolo dorato che balla. Poi "BUONGIORNO!": le ante si spalancano e un fascio
-- di sole caldo corre lungo il prato e travolge chi c'e', che resta li' intontito. "CLAC!", si richiudono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 170, 110)
	local FRAME = Color3.fromRGB(245, 240, 225)
	local SUNC = Color3.fromRGB(255, 225, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[2] or WOOD
				local c = G.fxColor(item.fx, SUNC)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local W = S.ground(G.pos(u) + d * 4)
				local E = P + d * 8
				local len = (E - W).Magnitude
				local L = 3.1
				local bars = {}
				local spec = { { 0, 6.2, 5, 0.5 }, { 0, 1.8, 5, 0.5 }, { -2.5, 4, 0.5, 4.9 }, { 2.5, 4, 0.5, 4.9 } }
				for i = 1, 4 do
					local s = spec[i]
					bars[i] = S.part({ size = Vector3.new(s[3], s[4], 0.5), color = FRAME, life = L })
				end
				local panels = {}
				for i = 1, 2 do
					panels[i] = S.part({ size = Vector3.new(2.3, 4.2, 0.25), color = cW, mat = "Wood", life = L })
				end
				local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SUNC, neon = true, life = L })
				local rays = {}
				for i = 1, 3 do
					rays[i] = S.part({ size = Vector3.new(0.5, 0.08, 1), color = c, neon = true, transp = 1, life = L })
				end
				local beam = S.part({ size = Vector3.new(4, 3, 1), color = c, neon = true, transp = 1, life = L })
				-- rise: finestra che sale da terra; open: apertura delle ante (0 chiuse, 1 spalancate); ray: lunghezza delle strisce
				local st = { rise = 0, open = 0, ray = 0, beam = 0 }
				S.loop(function(dt, t)
					if not sun.Parent then
						return false
					end
					local F = S.face(W + UP * (-7 + 7 * st.rise), d)
					for i = 1, 4 do
						local s = spec[i]
						bars[i].CFrame = F * CFrame.new(s[1], s[2], 0)
					end
					for i = 1, 2 do
						local sx = (i == 1) and 1 or -1
						local hinge = F * CFrame.new(2.4 * sx, 4, 0) * CFrame.Angles(0, sx * st.open * 1.9, 0)
						panels[i].CFrame = hinge * CFrame.new(-1.15 * sx, 0, 0)
					end
					sun.CFrame = F * CFrame.new(math.sin(t * 2) * 0.3, 5 + st.rise * 0.5, 3.5)
					local rl = math.max(0.1, len * st.ray)
					for i = 1, 3 do
						local p = W + side * ((i - 2) * 1.3) + d * (rl / 2) + UP * 0.1
						rays[i].Size = Vector3.new(0.5, 0.08, rl)
						rays[i].CFrame = CFrame.lookAt(p, p + d)
					end
					local bl = math.max(0.1, len * st.beam)
					local bp = W + d * (bl / 2) + UP * 1.6
					beam.Size = Vector3.new(4, 3, bl)
					beam.CFrame = CFrame.lookAt(bp, bp + d)
					return true
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(sun, "DORMIGLIONE...", SUNC, 0.6)
				S.seq({
					{ 0.4, function()
						S.anim(0.25, function(a)
							st.open = 0.2 * a
						end)
						for i = 1, 3 do
							rays[i].Transparency = 0.5
						end
						S.anim(0.3, function(a)
							st.ray = a
						end)
						S.warn(P, 4, 0.9, c)
						S.show("sparkle", P + UP * 2, { c = c, n = 10, r = 3 })
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", W + UP * 9, { tx = "BUONGIORNO!", c = c, size = 1.3 })
						S.anim(0.15, function(a)
							st.open = 0.2 + 0.8 * S.ease.out(a)
						end)
						for i = 1, 3 do
							rays[i].Transparency = 1
						end
						beam.Transparency = 0.35
						S.anim(0.2, function(a)
							st.beam = a
						end)
						S.line(u, W + UP, E + UP, 4, 9 * k, { knock = 12, stun = 0.7, fx = item.fx, bag = rec })
						S.fade(beam, 0.7)
					end },
					{ 2.2, function()
						S.anim(0.15, function(a)
							st.open = 1 - a
						end)
						S.say(W + UP * 8, "CLAC!", cW, 0.5)
					end },
					{ 2.5, function()
						S.anim(0.35, function(a)
							st.rise = 1 - a
						end)
						S.fade(sun, 0.35)
					end },
				})
			end, "raggio_di_luce")
		end,
	}
end
