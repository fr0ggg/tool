-- LEVIGATRICE (stella I, trappola): le chiazze lucide che fanno scivolare restano. In piu' sopra il
-- nemico cala una levigatrice gigante con la carta vetrata sotto (cerchio d'avviso): "VRRRR!" si
-- appoggia e vibra a piccoli cerchi, tre passate che grattano e sollevano nuvole di segatura. Poi si
-- alza e sotto resta un pavimento lucido a specchio: il nemico ci scivola sopra e parte via, "LUCIDATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(205, 170, 110)
	local DUST = Color3.fromRGB(235, 215, 170)
	local SHINE = Color3.fromRGB(200, 235, 255)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(60, 160, 80)
			local cD = item.colors[2] or Color3.fromRGB(35, 35, 40)
			local fxc = G.fxColor(item.fx, SHINE)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local R = 4 * sz
				local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 2, R * 2), color = cD, life = 3.4 })
				local paper = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2 - 0.3, R * 2 - 0.3), color = SAND, mat = "Sand", life = 3.4 })
				local body = S.part({ size = Vector3.new(R * 1.1, R * 0.8, R * 1.1), color = cB, life = 3.4 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8) * sz, color = cD, life = 3.4 })
				local led = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(255, 80, 60), neon = true, life = 3.4 })
				local mirror = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2.3, R * 2.3), color = fxc, mat = "Glass", transp = 1, life = 3.4, cf = CFrame.new(P + UP * 0.08) * FLAT })
				mirror.Reflectance = 0.7
				local st = { y = 20, wob = 0 }
				S.loop(function(dt, t)
					if not pad.Parent then
						return false
					end
					local c = P + UP * (st.y + 0.5) + Vector3.new(math.cos(t * 35), 0, math.sin(t * 35)) * st.wob
					pad.CFrame = CFrame.new(c) * FLAT
					paper.CFrame = CFrame.new(c - UP * 0.4) * FLAT
					body.CFrame = CFrame.new(c + UP * (0.3 + R * 0.4))
					knob.CFrame = CFrame.new(c + UP * (0.5 + R * 0.8 + 0.8 * sz))
					led.CFrame = CFrame.new(c + UP * (0.3 + R * 0.5) + Vector3.new(R * 0.56, 0, 0))
					return S.alive(rec)
				end, 3.4)
				S.warn(P, R, 1.05, fxc)
				S.show("bubble", P + UP * 9, { tx = "FERMO LI', TI DO UNA LISCIATA!", c = cB })
				S.anim(0.9, function(a)
					st.y = 20 * (1 - a * a)
				end)
				local function grind(i)
					G.after(1 + (i - 1) * 0.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0.5
						S.show("props", P + UP * 0.6, { mode = "cube", c = DUST, c2 = SAND, n = 8, size = 0.25 })
						S.show("smoke", P + UP * 0.5, { c = DUST, n = 4 })
						if i == 1 then
							S.show("label", P + UP * 7, { tx = "VRRRR!", c = cB, size = 1.2 })
							S.fx("thud", { pos = P, r = R })
						end
						S.hit(u, P, R, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					end, "levigatrice gratta")
				end
				for i = 1, 3 do
					grind(i)
				end
				G.after(2.1, function()
					st.wob = 0
					S.anim(0.5, function(a)
						st.y = 14 * a * a
					end)
					mirror.Transparency = 0.25
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("sparkle", P + UP * 1, { c = fxc, n = 12 })
					S.show("label", P + UP * 6, { tx = "LUCIDATO!", c = fxc, size = 1.3 })
					local _, list = S.hit(u, P, R + 1, 6 * k, { knock = 42, up = 6, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.2, 1, u)
					end
				end, "levigatrice specchio")
				G.after(2.7, function()
					for _, p in ipairs({ pad, paper, body, knob, led, mirror }) do
						if p.Parent then
							S.fade(p, 0.5)
						end
					end
				end, "levigatrice fine")
			end, "levigatrice")
		end,
	}
end
