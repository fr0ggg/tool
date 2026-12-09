-- AFFRESCO (stella K, strike): il pezzo di soffitto dipinto cade dal cielo come sempre. In piu' dal
-- dipinto si staccano due ARALDI di corte dipinti, col cappello piumato e le lunghe trombe d'oro con lo
-- stendardo, che scendono fluttuando ai lati del nemico: "LA-LAAA!".
-- Alzano le trombe e suonano, "TU-TUUU!" (il cerchio e' l'avviso): la prima nota lo fa sobbalzare, poi
-- prendono fiato tutti e due e la "FANFARA!" finale lo spazza via in una pioggia d'oro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(255, 215, 190)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local TUNIC = Color3.fromRGB(200, 40, 50)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local SKY = Color3.fromRGB(130, 190, 250)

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
			local cG = item.colors[2] or GOLD
			local cS = item.colors[1] or SKY
			local c = G.fxColor(item.fx, cG)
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
				local L = 3.1
				local heralds = {}
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					heralds[i] = {
						s = s,
						body = S.part({ size = Vector3.new(1.6, 2, 1), color = TUNIC, life = L }),
						head = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = SKIN, life = L }),
						hat = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.7, 1.7), color = TUNIC, life = L }),
						plume = S.part({ size = Vector3.new(0.25, 1.2, 0.5), color = WHITE, life = L }),
						flag = S.part({ size = Vector3.new(0.1, 0.9, 1.2), color = cS, life = L }),
						horn = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.3, 0.3), color = cG, mat = "Metal", life = L }),
						bell = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cG, mat = "Metal", life = L }),
						cloth = S.part({ size = Vector3.new(1.7, 0.4, 1.1), color = cG, life = L }),
					}
				end
				local st = { k = 0, lift = 0, back = 0 }
				S.loop(function(dt, t)
					if not heralds[1].body.Parent then
						return false
					end
					for i = 1, 2 do
						local ch = heralds[i]
						local home = P + side * (5 * ch.s) + UP * (4 + math.sin(t * 4 + i) * 0.4)
						local p = (P + side * (8 * ch.s) + UP * 16):Lerp(home, st.k) + UP * st.back * 14
						local look = Vector3.new(P.X, p.Y, P.Z)
						local cf = CFrame.lookAt(p, look)
						local sway = math.sin(t * 5 + i) * 0.15
						ch.body.CFrame = cf
						ch.cloth.CFrame = cf * CFrame.new(0, -0.2, 0)
						ch.head.CFrame = cf * CFrame.new(0, 1.7, 0)
						ch.hat.CFrame = cf * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, 0, math.pi / 2 + sway)
						ch.plume.CFrame = cf * CFrame.new(0.5, 3, 0.2) * CFrame.Angles(0, 0, -0.4 + sway)
						-- la tromba si alza verso il nemico
						local hcf = cf * CFrame.new(0, 1.2, -0.8) * CFrame.Angles(-0.9 + st.lift * 0.9, 0, 0) * CFrame.new(0, 0, -1)
						ch.horn.CFrame = hcf * CFrame.Angles(0, math.pi / 2, 0)
						ch.bell.CFrame = hcf * CFrame.new(0, 0, -1.1) * CFrame.Angles(0, math.pi / 2, 0)
						ch.flag.CFrame = hcf * CFrame.new(0, -0.5, -0.3) * CFrame.Angles(0, 0, sway)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.k = S.ease.out(a)
				end)
				S.show("bubble", P + UP * 9, { tx = "LA-LAAA!", c = cG })
				S.warn(P, 4, 0.9, c)
				local function toot(r, big)
					for i = 1, 2 do
						local ch = heralds[i]
						if ch.bell.Parent then
							S.fx("line", { c = cG, from = ch.bell.Position, to = P + UP * 2, w = big and 0.8 or 0.4 })
						end
					end
					S.show("ring", P + UP, { c = cG, r = r, n = big and 3 or 1 })
					S.show("glyphs", P + UP * 3, { tx = "♪♫", c = cG, n = big and 10 or 5 })
				end
				S.seq({
					{ 0.5, function()
						S.anim(0.3, function(a)
							st.lift = a
						end)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TU-TUUU!", c = cG, size = 1 })
						toot(4, false)
						S.hit(u, P, 4, 4 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
					end },
					{ 1.2, function()
						S.say(heralds[1].head, "FIUUU...", cS, 0.6)
						S.warn(P, 5, 0.8, c)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "FANFARA!", c = cG, size = 1.4 })
						S.show("confetti", P + UP * 5, { c = cG, c2 = WHITE, n = 14 })
						toot(6, true)
						S.shake(P, 0.5)
						S.hit(u, P, 5, 9 * k, { knock = 35, up = 10, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						S.anim(0.5, function(a)
							st.back = a * a
						end)
					end },
					{ 2.7, function()
						for i = 1, 2 do
							for _, p in pairs(heralds[i]) do
								if typeof(p) == "Instance" then
									S.fade(p, 0.3)
								end
							end
						end
					end },
				})
			end, "affresco")
		end,
	}
end
