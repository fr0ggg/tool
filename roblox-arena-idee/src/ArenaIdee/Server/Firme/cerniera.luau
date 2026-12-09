-- CERNIERA (stella L, strike): la cerniera che si chiude per terra resta. In piu' accanto al nemico
-- compare una cerniera lampo DRITTA NELL'ARIA: il cursore scende, "ZIIIP!", e l'aria si apre come una
-- TASCA con la fodera a pois. Prima il cerchio, poi "SLURP!": la tasca lo risucchia verso di se' e si
-- richiude di scatto, "ZIP!", pizzicandolo. Poi si scuote e sputa fuori i pelucchi: "PELUCCHI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(200, 200, 210)
	local LINING = Color3.fromRGB(120, 60, 150)
	local LINT = Color3.fromRGB(190, 190, 200)
	local H = 7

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[2] or Color3.fromRGB(110, 110, 120)
			local cM = item.colors[1] or METAL
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Z = P + side * 3.6
				local FZ = CFrame.lookAt(Z + UP * (H / 2 + 0.3), Z + UP * (H / 2 + 0.3) - d)
				local T = 3.2
				local lining = S.part({ size = Vector3.new(3.6, H, 0.2), color = LINING, mat = "Fabric", life = T })
				local dots = {}
				for i = 1, 4 do
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(250, 220, 120), life = T })
				end
				local flaps, teeth = {}, {}
				for i = 1, 2 do
					flaps[i] = S.part({ size = Vector3.new(2, H, 0.3), color = cF, mat = "Fabric", life = T })
					teeth[i] = S.part({ size = Vector3.new(0.3, H, 0.4), color = cM, mat = "Metal", life = T })
				end
				local slider = S.part({ size = Vector3.new(0.8, 1, 0.6), color = cM, mat = "Metal", life = T })
				local tab = S.part({ size = Vector3.new(0.5, 1.2, 0.15), color = cM, mat = "Metal", life = T })
				local st = { s = 0, open = 0, sy = H / 2, jig = 0 }
				S.loop(function(dt, t)
					if not (lining.Parent and S.alive(rec)) then
						return false
					end
					local base = FZ * CFrame.new(math.sin(t * 35) * 0.15 * st.jig, 0, 0)
					local sc = st.s
					lining.Size = Vector3.new(3.6, H * sc + 0.05, 0.2)
					lining.CFrame = base * CFrame.new(0, 0, 0.3)
					for i = 1, 4 do
						dots[i].CFrame = base * CFrame.new((i % 2 == 0) and 0.8 or -0.8, (i - 2.5) * 1.5 * sc, 0.15)
					end
					for i = 1, 2 do
						local sx = (i == 1) and -1 or 1
						local hinge = base * CFrame.new(sx * 2, 0, 0) * CFrame.Angles(0, -sx * math.rad(100) * st.open, 0)
						flaps[i].Size = Vector3.new(2, H * sc + 0.05, 0.3)
						flaps[i].CFrame = hinge * CFrame.new(-sx * 1, 0, 0)
						teeth[i].Size = Vector3.new(0.3, H * sc + 0.05, 0.4)
						teeth[i].CFrame = hinge * CFrame.new(-sx * 1.9, 0, -0.05)
					end
					slider.CFrame = base * CFrame.new(0, st.sy * sc, -0.4)
					tab.CFrame = base * CFrame.new(0, st.sy * sc - 0.9, -0.55)
					return true
				end, T)
				S.anim(0.3, function(a)
					st.s = S.ease.back(a)
				end)
				S.say(Z + UP * (H + 1.5), "ZIIIP!", cM, 0.7)
				S.anim(0.5, function(a)
					st.sy = H / 2 - H * a
					st.open = a
				end)
				S.warn(P, 4.5, 0.9, c)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Z + UP * 5, { tx = "SLURP!", c = LINING, size = 1.1 })
						S.show("smoke", P + UP * 2, { c = LINT, n = 4 })
						S.hit(u, P - side * 1.5, 5, 4 * k, { knock = 26, fx = item.fx, bag = rec })
						S.warn(Z - side * 1, 4.5, 0.6, c)
					end },
					{ 1.25, function()
						S.anim(0.25, function(a)
							st.sy = -H / 2 + H * a
							st.open = 1 - a
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Z + UP * (H + 1), { tx = "ZIP!", c = cM, size = 1.3 })
						S.shake(Z, 0.7)
						S.hit(u, Z - side * 1, 4.5, 9 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
						st.jig = 1
					end },
					{ 2.1, function()
						st.jig = 0
						st.open = 0.3
						S.say(Z + UP * (H + 1), "PELUCCHI!", LINT, 0.8)
						S.show("props", Z + UP * 3, { c = LINT, n = 10, mode = "ball" })
						S.show("smoke", Z + UP * 3, { c = LINT, n = 5 })
					end },
					{ 2.6, function()
						S.anim(0.4, function(a)
							st.s = 1 - a
						end)
					end },
				})
			end, "cerniera")
		end,
	}
end
