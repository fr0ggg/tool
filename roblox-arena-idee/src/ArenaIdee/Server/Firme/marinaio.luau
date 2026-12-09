-- MARINAIO (stella R, throw): l'ancora che trascina i nemici resta. In piu' attorno al nemico sbuca dal prato
-- una barchetta a remi di legno: e' a bordo! "FALLA A BORDO!": dai fianchi partono tre zampilli d'acqua e
-- dentro la barca l'acqua sale (il cerchio e' l'avviso). Il marinaio non si scompone: "TAPPI!", tre tappi
-- volano a chiudere i buchi, "TAP! TAP! TAP!"... ma l'acqua non sa piu' dove andare e schizza in alto tutta
-- insieme, "SPLAAASH!", sparando in aria il passeggero. La barca torna giu': "PORTO SICURO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local WATER = Color3.fromRGB(70, 160, 230)
	local CORK = Color3.fromRGB(205, 160, 110)
	local NAVY = Color3.fromRGB(30, 50, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cN = item.colors[2] or NAVY
				local c = G.fxColor(item.fx, WATER)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = G.pos(u)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local hull = {}
				local offs = {
					{ Vector3.new(7, 1.4, 0.4), CFrame.new(0, 0, 2.2) },
					{ Vector3.new(7, 1.4, 0.4), CFrame.new(0, 0, -2.2) },
					{ Vector3.new(0.4, 1.4, 4.4), CFrame.new(3.5, 0, 0) },
					{ Vector3.new(0.4, 1.4, 4.4), CFrame.new(-3.5, 0, 0) },
					{ Vector3.new(7, 0.3, 4.4), CFrame.new(0, -0.6, 0) },
					{ Vector3.new(0.5, 0.25, 4.4), CFrame.new(0, 0.4, 0) },
				}
				for i = 1, #offs do
					hull[i] = S.part({ size = offs[i][1], color = (i == 6) and cN or WOOD, mat = "Wood", life = L })
				end
				local water = S.part({ size = Vector3.new(6.4, 0.2, 3.8), color = WATER, transp = 0.3, life = L })
				local st = { y = -2, lvl = 0 }
				local F0 = CFrame.fromMatrix(P, d, UP)
				S.loop(function(dt, t)
					if not water.Parent then
						return false
					end
					local F = F0 * CFrame.new(0, st.y + 0.7, 0) * CFrame.Angles(math.sin(t * 3) * 0.04, 0, 0)
					for i = 1, #offs do
						hull[i].CFrame = F * offs[i][2]
					end
					water.CFrame = F * CFrame.new(0, -0.4 + st.lvl * 1.1, 0)
					return true
				end, L)
				S.anim(0.3, function(a)
					st.y = -2 + 2 * S.ease.back(a)
				end)
				S.say(P + UP * 6, "FALLA A BORDO!", WATER, 0.8)
				S.warn(P, 3.6, 1.6, c)
				local holes = { F0 * CFrame.new(-2, 0.6, 2.4), F0 * CFrame.new(1.5, 0.6, -2.4), F0 * CFrame.new(3.7, 0.6, 0) }
				local jets = {}
				for i = 1, 3 do
					G.after(0.25 + i * 0.12, function()
						local out = (holes[i].Position - P)
						out = Vector3.new(out.X, 0, out.Z).Unit
						local j = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WATER, transp = 0.2, life = 1.2 })
						jets[i] = j
						S.loop(function(dt, t)
							if not j.Parent then
								return false
							end
							local f = (t * 3) % 1
							j.CFrame = CFrame.new(holes[i].Position + out * (f * 2.5) + UP * (1.2 * f - 2.4 * f * f))
							return true
						end, 1.2)
					end, "marinaio zampillo")
				end
				S.anim(1.5, function(a)
					st.lvl = a
				end)
				S.seq({
					{ 0.75, function()
						if u.alive then
							S.say(u.model, "TAPPI!", cN, 0.6)
						end
					end },
					{ 0.85, function()
						for i = 1, 3 do
							G.after((i - 1) * 0.2, function()
								local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7), color = CORK, life = 2.2 })
								S.fly(cork, G.pos(u) + UP * 2, holes[i].Position, 0.35, 4, function()
									if jets[i] then
										S.remove(jets[i])
									end
									S.show("label", holes[i].Position + UP * 2, { tx = "TAP!", c = CORK, size = 0.8 })
								end)
							end, "marinaio tappo")
						end
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = WATER, size = 1.3 })
						S.fx("geyser", { c = WATER, pos = P, r = 3.5 })
						water.Transparency = 1
						S.hit(u, P, 3.6, 10 * k, { knock = 4, up = 26, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.say(P + UP * 4, "PORTO SICURO!", cN, 0.7)
						S.anim(0.5, function(a)
							st.y = -2.2 * a
						end, function()
							for i = 1, #hull do
								S.remove(hull[i])
							end
							S.remove(water)
						end)
					end },
				})
			end, "marinaio")
		end,
	}
end
