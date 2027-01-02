-- IRIS (stella S, beam): il raggio iridescente che fa girare la testa resta. Al primo colpo e poi ogni
-- quattro, accanto a te spunta un iris gigante che gioca a NASCONDINO: si copre la faccia con i petali e
-- conta "UNO... DUE... TRE!". Poi i petali si aprono come palpebre e in mezzo c'e' un occhione simpatico
-- con le ciglia lunghe (l'iris si chiama proprio come l'iride dell'occhio!). Il suo sguardo spazza il prato
-- come un ventaglio di luce: quando trova il nemico, "TI VEDO!", si ferma e la corsia si accende; poi parte
-- un raggio arcobaleno. Per finire l'occhione fa l'occhiolino, "TANA!", e il nemico resta tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(120, 70, 200)
	local YELLOW = Color3.fromRGB(255, 210, 60)
	local STEM = Color3.fromRGB(90, 150, 90)
	local RAINBOW = { Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 200, 255) }

	local function peek(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local cV = item.colors[1] or VIOLET
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cV)
		local L = 3.6
		local O = S.ground(G.pos(u))
		local d0 = G.flatDir(O, G.pos(e))
		if d0.Magnitude < 0.1 then
			d0 = S.dir(u)
		end
		local side = Vector3.new(-d0.Z, 0, d0.X)
		local B = O + side * 3 + d0 * 1.5
		local E = B + UP * 4.2
		local st = { lid = 0, ang = -0.9, gaze = 0, on = true, wink = 0 }
		local stem = S.part({ size = Vector3.new(0.3, 3.4, 0.3), color = STEM, life = L, pos = B + UP * 1.7 })
		local eye = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = Color3.fromRGB(250, 250, 255), life = L })
		local iris = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.3, 1.3), color = cV, life = L })
		local pupil = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.6, 0.6), color = Color3.fromRGB(25, 20, 40), life = L })
		local lidU = S.part({ shape = "Ball", size = Vector3.new(2.8, 1.6, 2.8), color = cV, mat = "Fabric", life = L })
		local lidD = S.part({ shape = "Ball", size = Vector3.new(2.8, 1.6, 2.8), color = cV, mat = "Fabric", life = L })
		local crest = S.part({ shape = "Ball", size = Vector3.new(1, 2.4, 0.4), color = cY, life = L })
		local fan = S.part({ size = Vector3.new(6, 0.1, 1), color = cY, neon = true, transp = 1, life = L })
		local function gazeDir()
			return (d0 * math.cos(st.ang) + side * math.sin(st.ang)).Unit
		end
		S.loop(function(dt, t)
			if not (st.on and eye.Parent) then
				return false
			end
			local g = gazeDir()
			local F = CFrame.lookAt(E, E + g)
			eye.CFrame = F
			iris.CFrame = F * CFrame.new(0, 0, -1.02) * CFrame.Angles(0, math.pi / 2, 0)
			pupil.CFrame = F * CFrame.new(0, 0, -1.08) * CFrame.Angles(0, math.pi / 2, 0)
			local open = 1 - st.lid
			lidU.CFrame = F * CFrame.new(0, 0.25 + 1.1 * open - 0.9 * st.wink, -0.5 * st.lid)
			lidD.CFrame = F * CFrame.new(0, -0.25 - 1.1 * open, -0.5 * st.lid)
			crest.CFrame = F * CFrame.new(0, 2.1, 0.3) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.2)
			if st.gaze > 0 then
				local len = st.len or 20
				fan.Transparency = 0.6
				fan.Size = Vector3.new(0.6 + len * 0.35, 0.1, len)
				local G0 = S.ground(E) + UP * 0.15
				fan.CFrame = CFrame.lookAt(G0 + g * (len / 2), G0 + g * len)
			else
				fan.Transparency = 1
			end
			return true
		end, L)
		st.lid = 1
		S.say(E + UP * 2, "NASCONDINO!", cV, 0.6)
		local words = { "UNO...", "DUE...", "TRE!" }
		for i = 1, 3 do
			G.after(0.15 + i * 0.25, function()
				S.show("label", E + UP * 3, { tx = words[i], c = cY, size = 0.6 + i * 0.1 })
			end, "iris conta")
		end
		local found = false
		G.after(1.0, function()
			S.anim(0.15, function(a)
				st.lid = 1 - a
			end)
			st.gaze = 1
			st.len = math.min(40, (G.pos(e) - E).Magnitude + 4)
			S.loop(function(dt, t)
				if found or not (st.on and u.alive) then
					return false
				end
				st.ang = st.ang + dt * 1.8
				local g = gazeDir()
				local te = e.alive and G.flatDir(E, G.pos(e))
				if te and te.Magnitude > 0.1 and te:Dot(g) > 0.985 or st.ang >= 0.9 then
					found = true
					st.lock = S.ground(E + g * math.min(40, (G.pos(e) - E).Magnitude))
					st.len = math.min(40, (st.lock - S.ground(E)).Magnitude + 3)
					S.say(E + UP * 2.5, "TI VEDO!", cY, 0.7)
					S.warn(st.lock, 2.6, 0.6, c)
					G.after(0.6, function()
						st.gaze = 0
						if not (u.alive and w.item == item) then
							return
						end
						local A = E
						local Z = st.lock + UP * 1.5
						for j = 1, 3 do
							local off = side * (j - 2) * 0.45
							local bm = S.part({ shape = "Cylinder", size = Vector3.new((Z - A).Magnitude, 0.45, 0.45), color = RAINBOW[j], neon = true, life = 0.6, cf = CFrame.lookAt((A + Z) / 2 + off, Z + off) * CFrame.Angles(0, math.pi / 2, 0) })
							S.fade(bm, 0.5)
						end
						S.line(u, S.ground(A), st.lock, 2.2, 7 * k, { knock = 14, fx = item.fx, bag = w })
						S.show("rainbow", st.lock, { c = cV })
						G.after(0.3, function()
							local Q = S.ground((e.alive and G.pos(e)) or st.lock)
							st.tana = Q
							S.warn(Q, 3, 0.5, c)
							S.anim(0.2, function(a)
								st.wink = math.sin(a * math.pi)
							end)
						end, "iris occhiolino")
						G.after(0.8, function()
							if not (u.alive and w.item == item) then
								return
							end
							S.show("label", st.tana + UP * 6, { tx = "TANA!", c = cY, size = 1.2 })
							S.show("glyphs", st.tana + UP * 3, { tx = "?", c = cV, n = 6, mode = "orbit", r = 2 })
							local _, list = S.hit(u, st.tana, 3, 4 * k, { knock = 6, fx = item.fx, bag = w })
							for q = 1, #list do
								S.status(list[q].u, "confuse", 1.5, 1, u)
							end
						end, "iris tana")
					end, "iris raggio")
					return false
				end
				return true
			end, 1.4)
		end, "iris guarda")
		G.after(3.4, function()
			st.on = false
			S.fade(eye, 0.3)
			S.fade(iris, 0.3)
			S.fade(pupil, 0.3)
			S.fade(lidU, 0.3)
			S.fade(lidD, 0.3)
			S.fade(crest, 0.3)
			S.fade(stem, 0.3)
		end, "iris fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			peek(ps, item, w)
		end,
	}
end
