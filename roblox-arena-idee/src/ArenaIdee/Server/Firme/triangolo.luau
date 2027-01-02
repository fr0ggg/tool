-- TRIANGOLO (stella L, strike): il suonatore di triangolo aspetta da tutto il concerto il suo momento!
-- Un triangolo d'argento gigante cade disteso attorno al nemico, "CLING", e il battente conta le pause:
-- "PAUSA... PAUSA...". Poi tocca i tre lati uno per uno, "tin" "tin" "tin", e ogni lato che suona pizzica chi
-- c'e' dentro. Finalmente il triangolo si drizza in piedi: "DIIIIING!", e l'onda acuta stordisce tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local SPARK = Color3.fromRGB(170, 230, 255)
	local SIDE = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local cS = item.colors[1] or SILVER
			local c = G.fxColor(item.fx, SPARK)
			local L = 3.2
			local bars = {}
			for i = 1, 3 do
				bars[i] = S.part({ shape = "Cylinder", size = Vector3.new(SIDE * z - (i == 3 and 1.2 or 0.3), 0.5, 0.5), color = cS, mat = "Metal", life = L })
			end
			local beater = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.3, 0.3), color = Color3.fromRGB(120, 120, 130), mat = "Metal", life = L })
			local P = S.ground(spot)
			local st = { y = 18, up = 0, spin = 0, lit = 0, bx = nil }
			local rIn = SIDE * z / math.sqrt(3)
			local function vert(i)
				local a = st.spin + (i - 1) * math.pi * 2 / 3
				local flat = Vector3.new(math.cos(a), 0, math.sin(a)) * rIn
				-- st.up: da disteso (0) a in piedi (1), ruotando sul lato in basso
				return P + UP * st.y + Vector3.new(flat.X, flat.Z * st.up + 0.3, flat.Z * (1 - st.up))
			end
			S.loop(function(dt, t)
				if not bars[1].Parent then
					return false
				end
				for i = 1, 3 do
					local a, b = vert(i), vert(i % 3 + 1)
					bars[i].CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
					bars[i].Material = (st.lit == i) and Enum.Material.Neon or Enum.Material.Metal
				end
				local tip = st.bx or (P + UP * (st.y + 6))
				beater.CFrame = CFrame.lookAt(tip + UP * 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
				return t < L
			end, L)
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or spot)
					S.warn(P, rIn + 1.5, 1.0, c)
					S.anim(0.35, function(a)
						st.y = 18 * (1 - a * a)
					end, function()
						S.show("label", P + UP * 5, { tx = "CLING", c = cS, size = 0.9 })
						S.fx("thud", { pos = P, r = 3 })
					end)
				end },
				{ 0.6, function()
					S.say(P + UP * 7, "PAUSA... PAUSA...", cS, 0.6)
				end },
				{ 1.2, function()
					S.warn(P, rIn + 1.5, 1.05, c)
				end },
			})
			for i = 1, 3 do
				G.after(0.95 + i * 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local a, b = vert(i), vert(i % 3 + 1)
					st.bx = (a + b) / 2
					st.lit = i
					S.show("label", st.bx + UP * 3, { tx = "tin", c = c, size = 0.8 })
					S.show("ring", st.bx, { c = c, r = 2 })
					S.hit(u, P, rIn + 1.5, 2 * k, { knock = 0, slow = 0.5, fx = item.fx, bag = rec })
				end, "triangolo")
			end
			S.seq({
				{ 2.0, function()
					st.lit = 0
					st.bx = nil
					S.say(u.model, "IL MIO MOMENTO!", cS, 0.5)
					S.warn(P, 6.5 * z, 0.6, c)
					S.anim(0.5, function(a)
						st.up = S.ease.out(a)
						st.y = rIn * 0.9 * a
					end)
				end },
				{ 2.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.lit = 1
					S.anim(0.5, function(a)
						st.spin = a * 1.5
					end)
					S.show("label", P + UP * 10, { tx = "DIIIIING!", c = c, size = 1.6 })
					S.show("ring", P + UP * 3, { c = c, r = 7 * z, n = 3 })
					S.show("sparkle", P + UP * 4, { c = c, n = 12 })
					S.hit(u, P, 6.5 * z, 10 * k, { knock = 16, up = 8, stun = 1.3, fx = item.fx, bag = rec })
				end },
				{ 2.9, function()
					for i = 1, 3 do
						S.fade(bars[i], 0.3)
					end
					S.fade(beater, 0.3)
				end },
			})
		end,
	}
end
