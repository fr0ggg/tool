-- COLATA DI FANGO (stella M, strike): "FRANA!": un'onda di fango marrone scivola da te fino al nemico (il
-- cerchio avvisa dove arriva) e lo inzacchera: "SPLOSH!", resta coi piedi incollati nella pozza. Dalla pozza
-- poi si tira su un PUPAZZO DI FANGO con due sassolini per occhi e due rametti per braccia, che apre le braccia
-- tutto contento: "UN ABBRACCIO?". E gli si butta addosso a peso morto: "SPLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 45)
	local DARK = Color3.fromRGB(70, 48, 30)
	local STICK = Color3.fromRGB(140, 100, 60)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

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
			local cM = item.colors[1] or MUD
			local cD = item.colors[2] or DARK
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				S.say(u.model, "FRANA!", cM, 0.8)
				S.warn(E, 5, 0.9, cD)
				local A = S.ground(G.pos(u) + d * 2)
				local wave = S.part({ size = Vector3.new(8, 2.5, 2.5), color = cM, mat = "Mud", life = 1.2 })
				S.anim(0.9, function(a)
					local p = A:Lerp(E, a)
					local h = 1.5 + 2 * math.sin(a * math.pi)
					wave.Size = Vector3.new(8, h, 2.5)
					wave.CFrame = S.face(p + UP * (h / 2), d) * CFrame.Angles(0.25 * math.sin(a * 20), 0, 0)
				end, function()
					S.fade(wave, 0.3)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", E + UP * 6, { tx = "SPLOSH!", c = cM, size = 1 })
					S.fx("poof", { c = cM, pos = E + UP, r = 5 })
					local n, list = S.hit(u, E, 5, 7 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.3)
					end
				end)
				-- la pozza e il pupazzo di fango
				local L = 3.4
				local pool
				local MM = S.ground(E + side * 3.5)
				local balls, eyes, arms = {}, {}, {}
				local st = { rise = 0, tilt = 0, arm = 0, m = -side }
				local R = { 1.5, 1.15, 0.85 }
				local Y = { 1.4, 3.6, 5.4 }
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 11, 11), color = cD, mat = "Mud", life = L, cf = CFrame.new(E + UP * 0.15) * VERT })
					for i = 1, 3 do
						balls[i] = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * R[i], color = cM, mat = "Mud", life = L - 0.3 })
					end
					for i = 1, 2 do
						eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(230, 230, 230), life = L - 0.3 })
						arms[i] = S.part({ size = Vector3.new(0.2, 0.2, 2.6), color = STICK, mat = "Wood", life = L - 0.3 })
					end
					S.loop(function(dt, t)
						if not balls[1].Parent then
							return false
						end
						local m = st.m
						local rt = Vector3.new(-m.Z, 0, m.X)
						local rot = CFrame.fromAxisAngle(rt, -st.tilt)
						local function at(off)
							return MM + rot:VectorToWorldSpace(off)
						end
						local sink = (1 - st.rise) * 6
						for i = 1, 3 do
							balls[i].CFrame = CFrame.new(at(UP * (Y[i] - sink) + rt * 0.1 * math.sin(t * 4 + i)))
						end
						local head = Y[3] - sink
						for i = 1, 2 do
							local sgn = (i == 1) and 1 or -1
							eyes[i].CFrame = CFrame.new(at(UP * (head + 0.2) + m * 0.75 + rt * 0.35 * sgn))
							local sh = at(UP * (Y[2] - sink + 0.4) + rt * 1.1 * sgn)
							local tip = at(UP * (Y[2] - sink + 0.4 + 2.2 * st.arm) + rt * (1.1 + 2 * (1 - st.arm)) * sgn + m * st.arm)
							arms[i].CFrame = CFrame.lookAt((sh + tip) / 2, tip)
						end
						return true
					end, L)
					S.anim(0.5, function(a)
						st.rise = S.ease.back(a)
					end)
					S.show("smoke", MM + UP, { c = cM, n = 6, r = 2 })
				end, "fango pupazzo")
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive and balls[1]) then
						return
					end
					local T = S.ground(e and e.alive and G.pos(e) or E)
					local m = G.flatDir(MM, T)
					if m.Magnitude > 0.1 then
						st.m = m
					end
					S.anim(0.3, function(a)
						st.arm = a
					end)
					S.say(balls[3], "UN ABBRACCIO?", cM, 0.9)
					S.warn(T, 4.5, 0.75, cD)
					G.after(0.45, function()
						S.anim(0.3, function(a)
							st.tilt = math.pi / 2 * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 6, { tx = "SPLOF!", c = cM, size = 1.2 })
							S.show("props", T + UP, { mode = "ball", c = cM, c2 = cD, n = 10, size = 0.6 })
							S.shake(T, 0.5)
							S.hit(u, T, 4.5, 9 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = rec })
							for i = 1, 3 do
								S.fade(balls[i], 0.3)
							end
							for i = 1, 2 do
								S.fade(eyes[i], 0.2)
								S.fade(arms[i], 0.3)
							end
						end)
					end, "fango abbraccio")
				end, "fango braccia")
				G.after(3.3, function()
					if pool then
						S.fade(pool, 0.4)
					end
				end, "fango via")
			end, "colata_di_fango")
		end,
	}
end
