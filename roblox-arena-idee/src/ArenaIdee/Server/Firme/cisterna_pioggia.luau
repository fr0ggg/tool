-- CISTERNA PER LA PIOGGIA (stella N, strike): accanto al nemico cade una cisterna verde con sopra una
-- nuvoletta che ci piove dentro: "PLIC PLIC...". L'acqua sale, sale, TROPPA: la cisterna si gonfia come un
-- pallone e i cerchi di ferro scricchiolano, "CRIC... CRAC!", e il primo schizza via in faccia al nemico.
-- Poi "STRAPIENA!": le doghe si aprono come i petali di un fiore e l'onda d'acqua piovana travolge tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 120, 70)
	local IRON = Color3.fromRGB(60, 60, 65)
	local WATER = Color3.fromRGB(90, 170, 255)
	local CLOUD = Color3.fromRGB(235, 240, 250)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cI = item.colors[2] or IRON
			local c = G.fxColor(item.fx, WATER)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local B = P - d * 3.5
				local L = 3.6
				local body = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 3.6, 3.6) * s, color = cG, mat = "Wood", life = L })
				local hoopA = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.9, 3.9) * s, color = cI, mat = "Metal", life = L })
				local hoopB = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.9, 3.9) * s, color = cI, mat = "Metal", life = L })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.3, 3.3) * s, color = c, mat = "Glass", transp = 0.2, life = L })
				local cloud = {}
				for i = 1, 3 do
					cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6) * (i == 2 and 1.3 or 1), color = CLOUD, life = 1.6 })
				end
				-- bulge = quanto si gonfia, lvl = livello dell'acqua, fly = il cerchio di sopra che vola via
				local st = { y = 30, bulge = 0, lvl = 0, popA = false }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local w = 1 + st.bulge * (1 + math.sin(t * 30) * 0.15)
					local base = B + UP * st.y
					body.Size = Vector3.new(4.5, 3.6 * w, 3.6 * w) * s
					body.CFrame = CFrame.new(base + UP * 2.25 * s) * VERT
					if not st.popA then
						hoopA.CFrame = CFrame.new(base + UP * 3.6 * s) * VERT
						hoopA.Size = Vector3.new(0.35, 3.9 * (1 + st.bulge * 0.7), 3.9 * (1 + st.bulge * 0.7)) * s
					end
					hoopB.CFrame = CFrame.new(base + UP * 1 * s) * VERT
					hoopB.Size = Vector3.new(0.35, 3.9 * (1 + st.bulge * 0.7), 3.9 * (1 + st.bulge * 0.7)) * s
					water.CFrame = CFrame.new(base + UP * (0.4 + 4.15 * st.lvl) * s) * VERT
					for i = 1, 3 do
						if cloud[i].Parent then
							cloud[i].CFrame = CFrame.new(B + UP * 9 + Vector3.new((i - 2) * 1.8, math.sin(t * 4 + i) * 0.3, 0))
						end
					end
					return S.alive(rec)
				end, L)
				-- la cisterna cade dal cielo accanto al nemico
				S.anim(0.25, function(a)
					st.y = 30 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = B, r = 3 })
				end)
				S.say(B + UP * 11, "PLIC PLIC...", c, 0.7)
				S.show("glyphs", B + UP * 8, { tx = "'", c = c, n = 14, r = 1.5, mode = "rain", dur = 1.2 })
				S.show("meter", B + UP * 6, { tx = "PIOGGIA", c = c, dur = 1 })
				S.anim(1.2, function(a)
					st.lvl = a
					st.bulge = math.max(0, a - 0.4) * 0.5
				end)
				S.seq({
					{ 0.6, function()
						S.warn(P, 3, 0.75, c)
						S.say(body, "CRIC...", cI, 0.5)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 3 do
							S.fade(cloud[i], 0.3)
						end
						st.popA = true
						S.say(body, "CRAC!", cI, 0.5)
						S.fly(hoopA, hoopA.Position, P + UP * 3, 0.2, 1, function()
							S.fly(hoopA, P + UP * 3, P + d * 8 + UP * 6, 0.5, 4, nil, 3)
						end)
						G.after(0.2, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 5, { tx = "DOING!", c = cI })
								S.hit(u, P, 3, 4 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
							end
						end, "cisterna cerchio")
						S.warn(B, 9, 0.9, c)
						S.say(B + UP * 7, "STRAPIENA!", c, 0.8)
						S.anim(0.85, function(a)
							st.bulge = 0.35 + a * 0.35
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.remove(body)
						S.remove(water)
						S.fly(hoopB, hoopB.Position, B + UP * 9, 0.6, 2, nil, 2)
						-- le doghe si aprono come petali
						for i = 1, 8 do
							local a = i / 8 * math.pi * 2
							local out = Vector3.new(math.cos(a), 0, math.sin(a))
							local st2 = S.part({ size = Vector3.new(0.3, 4.5 * s, 1.3 * s), color = cG, mat = "Wood", life = 1.4 })
							S.anim(0.35, function(b)
								if st2.Parent then
									st2.CFrame = CFrame.lookAt(B + out * 1.8 * s, B + out * 4) * CFrame.Angles(-b * 1.45, 0, 0) * CFrame.new(0, 2.25 * s, 0)
								end
							end)
							S.fade(st2, 1.3)
						end
						S.show("label", B + UP * 7, { tx = "SPLOOSH!", c = c, size = 1.4 })
						S.fx("geyser", { c = c, pos = B, r = 5 })
						S.show("ring", B + UP, { c = c, n = 3, r = 9 })
						S.show("props", B + UP * 2, { mode = "ball", c = c, c2 = CLOUD, n = 14, size = 0.4 })
						S.hit(u, B, 9, 9 * k, { knock = 45, up = 10, slow = 1.5, fx = item.fx, bag = rec })
						S.fade(hoopB, 0.8)
					end },
				})
			end, "cisterna pioggia")
		end,
	}
end
