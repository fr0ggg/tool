-- COMPENSATO (stella S, throw): il pannello che vola come un frisbee e curva resta. In piu' sotto i piedi del
-- nemico si stende un grande foglio di compensato a strati: "PRIMA SCELTA!". Arriva una nuvoletta, "PLIC
-- PLOC", il legno si bagna e SI IMBARCA: i bordi si alzano a U e il nemico resta impantanato nella conca,
-- "SCRIIIC!". Poi esce il sole (il cerchio avvisa), il compensato si asciuga e torna piatto di scatto,
-- anzi si inarca dall'altra parte: "SBENG!", e lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(225, 190, 140)
	local DARK = Color3.fromRGB(180, 135, 85)
	local CLOUD = Color3.fromRGB(150, 160, 175)
	local SUN = Color3.fromRGB(255, 215, 70)
	local W = 2.2
	local LEN = 10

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
			local k = S.mul(item)
			local cL = item.colors[1] or LIGHT
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, cD)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local R = CFrame.lookAt(P, P + d).RightVector
				local L = 3.4
				-- cinque strisce: 1 centrale, 2-3 a destra, 4-5 a sinistra (colori alternati come gli strati)
				local strips = {}
				for i = 1, 5 do
					strips[i] = S.part({ size = Vector3.new(W, 0.4, LEN), color = (i % 2 == 0) and cD or cL, mat = "Wood", life = L })
				end
				local cloud = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = CLOUD, transp = 1, life = L })
				local cloud2 = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = CLOUD, transp = 1, life = L })
				local drops = {}
				for i = 1, 5 do
					drops[i] = S.part({ size = Vector3.new(0.2, 0.7, 0.2), color = Color3.fromRGB(110, 170, 255), neon = true, transp = 1, life = L })
				end
				local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SUN, neon = true, transp = 1, life = L })
				-- curl: 0 piatto, 1 a U, negativo inarcato; drop = arrivo dall'alto; rain = pioggia accesa
				local st = { curl = 0, drop = 8, rain = false }
				local CEN = P + UP * 9
				S.loop(function(dt, t)
					if not strips[1].Parent then
						return false
					end
					local step = st.curl * 0.7
					local c0 = P + UP * (0.25 + st.drop)
					strips[1].CFrame = CFrame.lookAt(c0, c0 + d)
					for sgn = -1, 1, 2 do
						local prev = c0
						local prevA = 0
						for j = 1, 2 do
							local a = j * step
							local function dirOf(ang)
								return R * (sgn * math.cos(ang)) + UP * math.sin(ang)
							end
							local cj = prev + dirOf(prevA) * (W / 2) + dirOf(a) * (W / 2)
							local idx = (sgn > 0) and (1 + j) or (3 + j)
							strips[idx].CFrame = CFrame.lookAt(cj, cj + d) * CFrame.Angles(0, 0, sgn * a)
							prev = cj
							prevA = a
						end
					end
					cloud.CFrame = CFrame.new(CEN)
					cloud2.CFrame = CFrame.new(CEN + R * 2.2 - UP * 0.6)
					for i = 1, 5 do
						local f = (t * 1.6 + i / 5) % 1
						drops[i].CFrame = CFrame.new(CEN + R * ((i - 3) * 1.1) - UP * (1.5 + f * 6))
						drops[i].Transparency = st.rain and 0.2 or 1
					end
					sun.CFrame = CFrame.new(CEN + UP * 1.5)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.drop = 8 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 5 })
					S.say(P + UP * 5, "PRIMA SCELTA!", cL, 0.7)
				end)
				S.warn(P, 4, 1.1, c)
				S.seq({
					{ 0.3, function()
						cloud.Transparency = 0.15
						cloud2.Transparency = 0.15
						st.rain = true
						S.show("label", CEN + UP * 3, { tx = "PLIC PLOC", c = Color3.fromRGB(110, 170, 255), size = 0.8 })
					end },
					{ 0.5, function()
						S.say(P + UP * 6, "SI STA IMBARCANDO!", cD, 0.8)
						S.anim(0.6, function(a)
							st.curl = S.ease.out(a)
						end)
					end },
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "SCRIIIC!", c = cD, size = 0.9 })
						S.hit(u, P, 4, 4 * k, { knock = 2, slow = 1.2, fx = item.fx, bag = rec })
					end },
					{ 1.35, function()
						st.rain = false
						S.fade(cloud, 0.3)
						S.fade(cloud2, 0.3)
						sun.Transparency = 0
						S.show("sparkle", CEN, { c = SUN, n = 10, r = 3 })
						S.say(CEN + UP * 3, "C'E' IL SOLE!", SUN, 0.7)
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.curl = 1 - 1.35 * a
						end, function()
							S.anim(0.4, function(a)
								st.curl = -0.35 * (1 - S.ease.out(a))
							end)
						end)
						S.show("label", P + UP * 5, { tx = "SBENG!", c = cL, size = 1.4 })
						S.shake(P, 0.35)
						S.hit(u, P, 4.5, 11 * k, { knock = 10, up = 26, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, 5 do
							S.fade(strips[i], 0.4)
						end
						S.fade(sun, 0.4)
					end },
				})
			end, "compensato")
		end,
	}
end
