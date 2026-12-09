-- IRRIGATORE A SCOMPARSA (stella N, strike): il getto che spunta da sotto i piedi resta. In piu' una
-- TESTINA CURIOSA fa capolino dal prato come un periscopio: gira l'ugello di qua e di la' ("DOVE SEI?"),
-- ti trova e spara uno spruzzo di traverso lungo la riga accesa, poi si rintana con un "TOC!". Riprova da
-- un'altra buca... e la terza volta sbuca proprio sotto il nemico, allunga il collo e lo solleva: "SU-SU-SU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 195, 255)
	local CAP = Color3.fromRGB(45, 45, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[2] or Color3.fromRGB(70, 170, 70)
			local c = G.fxColor(item.fx, item.colors[1] or WATER)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local function target()
					return S.ground(e and e.alive and G.pos(e) or (G.pos(u) + dir * 14))
				end
				local st = { pos = target(), h = -2, yaw = 0 }
				local stem = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.9, 0.9), color = cG, life = 3.6 })
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = CAP, life = 3.6 })
				local nozzle = S.part({ size = Vector3.new(0.35, 0.35, 0.9), color = c, neon = true, life = 3.6 })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = Color3.fromRGB(90, 65, 40), mat = "Ground", life = 3.6 })
				S.loop(function()
					if not stem.Parent then
						return false
					end
					local g = st.pos
					local len = math.max(0.2, st.h + 2)
					stem.Size = Vector3.new(len, 0.9, 0.9)
					stem.CFrame = CFrame.new(g + UP * (st.h - len / 2 + 0.2)) * CFrame.Angles(0, 0, math.pi / 2)
					local top = CFrame.new(g + UP * (st.h + 0.4)) * CFrame.Angles(0, st.yaw, 0)
					head.CFrame = top * CFrame.Angles(0, 0, math.pi / 2)
					nozzle.CFrame = top * CFrame.new(0, 0.1, -0.7)
					hole.CFrame = CFrame.new(g + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, 3.6)
				local function pop(h, t)
					S.anim(t or 0.2, function(a)
						st.h = -2 + (h + 2) * S.ease.back(a)
					end)
				end
				local function duck()
					S.anim(0.15, function(a)
						st.h = st.h - (st.h + 2) * a
					end)
				end
				-- spruzzo di traverso da una buca accanto al nemico
				local function peek(t0, sgn, n)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local P = target()
						local d = G.flatDir(G.pos(u), P)
						if d.Magnitude < 0.1 then
							d = dir
						end
						local side = Vector3.new(-d.Z, 0, d.X) * sgn
						local A = P - side * 6
						local B = P + side * 6
						st.pos = A
						pop(1.2)
						S.anim(0.4, function(a)
							st.yaw = math.sin(a * math.pi * 3) * 1.2
						end, function()
							st.yaw = math.atan2(-side.X, -side.Z)
						end)
						S.say(A + UP * 3, (n == 1) and "DOVE SEI?" or "E ADESSO?", cG, 0.6)
						for i = 1, 3 do
							S.warn(A:Lerp(B, i / 4), 1.6, 0.6, c)
						end
						G.after(0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("line", { c = c, from = A + UP * 1.6, to = B + UP * 1.2, w = 0.8 })
							S.show("label", P + UP * 5, { tx = "PSSST!", c = c })
							S.line(u, A + UP, B + UP, 2, 4 * k, { knock = 22, slow = 0.8, fx = item.fx, bag = rec })
							G.after(0.25, function()
								duck()
								S.show("label", A + UP * 2, { tx = "TOC!", c = CAP, size = 0.8 })
							end, "testina giu'")
						end, "testina spruzzo")
					end, "testina su")
				end
				peek(0, 1, 1)
				peek(1.0, -1, 2)
				-- la terza volta: sotto i piedi, collo lunghissimo
				G.after(2.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local P = target()
					st.pos = P
					st.h = -2
					S.warn(P, 3, 0.6, c)
					S.say(P + UP * 3, "TROVATO!", cG, 0.6)
					S.show("glyphs", P + UP, { tx = "!", c = c, mode = "rise", n = 4 })
					G.after(0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						pop(7, 0.3)
						S.anim(0.8, function(a)
							st.yaw = a * 14
						end)
						S.fx("geyser", { c = c, pos = P, r = 2.5 })
						S.show("label", P + UP * 9, { tx = "SU-SU-SU!", c = c, size = 1.3 })
						S.hit(u, P, 3, 7 * k, { knock = 10, up = 38, fx = item.fx, bag = rec })
					end, "testina collo")
					G.after(1.5, function()
						duck()
						S.fade(hole, 0.4)
					end, "testina via")
				end, "testina terza")
			end, "irrigatore scomparsa")
		end,
	}
end
