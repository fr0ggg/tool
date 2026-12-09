-- LAMPIONCINO SOLARE (stella N, build): la lucina che brucia i nemici resta piantata come sempre. In piu'
-- accanto al nemico si pianta un lampioncino col pannellino pieno di sole, che sbadiglia: "BUONANOTTE!".
-- Attorno si fa buio, la lucina si accende "CLIC!" e da tutto il giardino arrivano le FALENE, che girano
-- attorno alla luce (e al nemico). Ma il lampioncino ha preso troppo sole: "TROPPO SOLE IN PANCIA!",
-- si gonfia e "FLASH!" sputa tutta la luce in un colpo (cerchio d'avviso). Falene in fuga, lui: "...SCARICO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local NIGHT = Color3.fromRGB(20, 25, 60)
	local LIGHT = Color3.fromRGB(255, 240, 160)
	local MOTH = Color3.fromRGB(215, 195, 160)
	local NM = 5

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
			local cB = item.colors[1] or BLACK
			local c = G.fxColor(item.fx, item.colors[2] or LIGHT)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local A = P - d * 2
				local L = 3.4
				local pole = S.part({ size = Vector3.new(0.3, 3, 0.3), color = cB, mat = "Metal", life = L })
				local bulb = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = Color3.fromRGB(120, 120, 110), mat = "Glass", life = L })
				local panel = S.part({ size = Vector3.new(1.3, 0.15, 1.3), color = Color3.fromRGB(40, 60, 140), mat = "Glass", life = L })
				local night = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = NIGHT, transp = 0.45, life = L, cf = CFrame.new(A + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				local moths = {}
				for i = 1, NM do
					moths[i] = S.part({ size = Vector3.new(0.9, 0.08, 0.5), color = MOTH, mat = "Fabric", life = L, transp = 1 })
				end
				-- y = discesa dal cielo, puff = quanto si gonfia la lucina, pull = falene verso la luce (0..1)
				local st = { y = 25, puff = 1, pull = 0, flee = 0 }
				S.loop(function(dt, t)
					if not pole.Parent then
						return false
					end
					local base = A + UP * st.y
					pole.CFrame = CFrame.new(base + UP * 1.5)
					local bp = base + UP * 3.4
					local s = 1.1 * st.puff
					bulb.Size = Vector3.new(s, s, s)
					bulb.CFrame = CFrame.new(bp)
					panel.CFrame = CFrame.new(bp + UP * (0.3 + s * 0.5)) * CFrame.Angles(0.3, 0, 0)
					for i = 1, NM do
						local a = t * 4 + i * (math.pi * 2 / NM)
						local r = 9 - 6.5 * st.pull + 12 * st.flee
						local p = bp + Vector3.new(math.cos(a) * r, math.sin(t * 7 + i) * 0.8 - 1 + st.flee * 6, math.sin(a) * r)
						moths[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(0, 0, math.sin(t * 40 + i) * 0.6)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.25, function(a)
					st.y = 25 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = A, r = 2 })
				end)
				S.say(A + UP * 6, "BUONANOTTE!", c, 0.7)
				S.seq({
					{ 0.3, function()
						S.anim(0.3, function(a)
							if night.Parent then
								night.Size = Vector3.new(0.1, 1 + 15 * a, 1 + 15 * a)
							end
						end)
						S.show("flash", A, { c = NIGHT, r = 14 })
					end },
					{ 0.5, function()
						bulb.Material = Enum.Material.Neon
						bulb.Color = c
						S.show("label", A + UP * 6, { tx = "CLIC!", c = c, size = 0.8 })
						for i = 1, NM do
							moths[i].Transparency = 0
						end
						S.say(A + UP * 8, "FRRR FRRR", MOTH, 0.6)
						S.anim(0.8, function(a)
							st.pull = S.ease.out(a)
						end)
						S.warn(P, 6, 1, c)
						S.show("meter", A + UP * 7, { tx = "SOLE", c = c, dur = 0.8 })
					end },
					{ 1.0, function()
						S.say(bulb, "TROPPO SOLE IN PANCIA!", c, 0.6)
						S.anim(0.5, function(a)
							st.puff = 1 + 1.4 * a + math.sin(a * 40) * 0.1
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.puff = 1
						S.show("label", P + UP * 7, { tx = "FLASH!", c = c, size = 1.5 })
						S.flash(A + UP * 3, c, 10)
						S.show("spot", A, { c = c, r = 4 })
						S.fx("nova", { c = c, pos = A + UP * 2, r = 7 })
						S.hit(u, P, 6, 10 * k, { knock = 26, up = 8, stun = 0.6, fx = item.fx, bag = rec })
						S.anim(0.6, function(a)
							st.flee = a
						end)
						bulb.Material = Enum.Material.Glass
						bulb.Color = Color3.fromRGB(120, 120, 110)
						if night.Parent then
							S.fade(night, 0.4)
						end
					end },
					{ 2.2, function()
						S.say(bulb, "...SCARICO.", Color3.fromRGB(200, 200, 200), 0.8)
						for i = 1, NM do
							moths[i].Transparency = 1
						end
					end },
					{ 2.9, function()
						for _, p in ipairs({ pole, bulb, panel }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "lampioncino solare")
		end,
	}
end
