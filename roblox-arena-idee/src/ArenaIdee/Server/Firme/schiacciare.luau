-- SCHIACCIARE (stella K, strike): l'incudine che spiaccica resta. In piu' attorno al nemico spuntano dal
-- terreno le doghe di legno di un TORCHIO da vendemmia (il cerchio e' l'avviso) e dall'alto scende la vite
-- con il piattone, la manovella che gira: "GIRA... GIRA...". Prima strizzata, "STRIZZ!", poi un nuovo
-- cerchio e "SPREMUTO!": il piattone pesta fino in fondo e il nemico esce piatto e piccino come una frittella.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local GRAPE = Color3.fromRGB(130, 50, 140)
	local NS = 8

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or Color3.fromRGB(110, 110, 120)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
			local R = 4.2 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local HS = 4
				local st = { rise = 0, y = 16, spin = 0, fall = 0 }
				local staves = {}
				for i = 1, NS do
					staves[i] = S.part({ size = Vector3.new(1.6, HS, 0.5), color = WOOD, mat = "Wood", life = 3.4 })
				end
				local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.9, R * 1.8, R * 1.8), color = WOOD, mat = "Wood", life = 3.4 })
				local screw = S.part({ shape = "Cylinder", size = Vector3.new(10, 0.9, 0.9), color = cI, mat = "Metal", life = 3.4 })
				local bar = S.part({ size = Vector3.new(6, 0.5, 0.5), color = cI, mat = "Metal", life = 3.4 })
				S.loop(function(dt, t)
					if not plate.Parent then
						return false
					end
					for i = 1, NS do
						local a = i * math.pi * 2 / NS
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						local b = P + o * R + UP * (-HS / 2 + HS * st.rise)
						staves[i].CFrame = CFrame.lookAt(b, b + o) * CFrame.new(0, -HS / 2, 0) * CFrame.Angles(-st.fall * 1.4, 0, 0) * CFrame.new(0, HS / 2, 0)
					end
					local py = st.y
					plate.CFrame = CFrame.new(P + UP * (py + 0.45)) * CFrame.Angles(0, st.spin, math.pi / 2)
					screw.CFrame = CFrame.new(P + UP * (py + 5.5)) * CFrame.Angles(0, st.spin, math.pi / 2)
					bar.CFrame = CFrame.new(P + UP * (py + 9.5)) * CFrame.Angles(0, st.spin, 0)
					return S.alive(rec)
				end, 3.4)
				S.warn(P, R, 1.15, c)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.show("label", P + UP * 10, { tx = "GIRA... GIRA...", c = WOOD, size = 1 })
				S.anim(0.9, function(a)
					st.y = 16 - 12.5 * a
					st.spin = a * 8
				end)
				S.seq({
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.y = 3.5 - 1.5 * a
						end)
						S.show("label", P + UP * 7, { tx = "STRIZZ!", c = GRAPE, size = 1.1 })
						S.hit(u, P, R, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 1.35, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, R, 0.75, c)
						S.say(bar, "ANCORA UN GIRO!", cI, 0.6)
						S.anim(0.5, function(a)
							st.y = 2 + 2.5 * a
							st.spin = 8 - a * 3
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.y = 4.5 - 4.4 * a
						end)
						S.show("label", P + UP * 8, { tx = "SPREMUTO!", c = GRAPE, size = 1.4 })
						S.show("props", P + UP, { c = GRAPE, n = 10, mode = "ball", dur = 0.7 })
						S.fx("thud", { pos = P, r = R })
						S.shake(P, 1.2)
						local _, list = S.hit(u, P, R, 9 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "shrink", 2.5, 1, u)
						end
					end },
					{ 2.5, function()
						S.anim(0.4, function(a)
							st.fall = S.ease.bounce(a)
							st.y = 0.1 + 12 * a * a
						end)
						S.say(P + UP * 4, "UNA FRITTELLA!", GRAPE, 0.7)
					end },
					{ 3.0, function()
						S.fade(plate, 0.3)
						S.fade(screw, 0.3)
						S.fade(bar, 0.3)
						for i = 1, NS do
							S.fade(staves[i], 0.3)
						end
					end },
				})
			end, "schiacciare")
		end,
	}
end
