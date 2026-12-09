-- CARBONE (stella J, trap): i carboni ardenti normali restano a terra. In piu' tre carboncini con gli
-- occhietti accesi saltano attorno al nemico e si collegano con righe di brace (il triangolo e' l'avviso):
-- "SCOTTA!", fiammata. Poi stringono il triangolo e lo strizzano in mezzo, "STRIZZ!"... e dove si sono
-- schiacciati spunta un diamante che brilla: "CARBONE... DIAMANTE!", e vola da te come premio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COAL = Color3.fromRGB(32, 30, 32)
	local EMBER = Color3.fromRGB(255, 110, 30)
	local GEM = Color3.fromRGB(200, 240, 255)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or EMBER)
			local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = G.pos(u)
				local P = S.ground(e and G.pos(e) or (O + dir * 15))
				local st = { r = R, fly = 0, hop = 0, spin = 0, lines = false }
				local lumps, lines = {}, {}
				for i = 1, 3 do
					lumps[i] = {
						b = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.5, 1.8), color = item.colors[1] or COAL, mat = "Slate", life = 3.2 }),
						e1 = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = c, neon = true, life = 3.2 }),
						e2 = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = c, neon = true, life = 3.2 }),
					}
					lines[i] = S.part({ size = Vector3.new(0.3, 0.1, 1), color = c, neon = true, transp = 1, life = 2.2 })
				end
				local function spotOf(i, t)
					local a = st.spin + i * math.pi * 2 / 3
					local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
					local hop = math.abs(math.sin(t * 9 + i * 2)) * st.hop
					return O:Lerp(q, st.fly) + UP * (0.8 + hop + math.sin(math.pi * st.fly) * 6)
				end
				S.loop(function(dt, t)
					if not lumps[1].b.Parent then
						return false
					end
					local pts = {}
					for i = 1, 3 do
						local L = lumps[i]
						pts[i] = spotOf(i, t)
						local cf = CFrame.lookAt(pts[i], Vector3.new(P.X, pts[i].Y, P.Z) + Vector3.new(0.01, 0, 0))
						L.b.CFrame = cf
						L.e1.CFrame = cf * CFrame.new(-0.35, 0.2, -0.75)
						L.e2.CFrame = cf * CFrame.new(0.35, 0.2, -0.75)
					end
					for i = 1, 3 do
						local a, b = pts[i], pts[i % 3 + 1]
						a = Vector3.new(a.X, P.Y + 0.1, a.Z)
						b = Vector3.new(b.X, P.Y + 0.1, b.Z)
						if lines[i].Parent then
							lines[i].Transparency = st.lines and 0.3 or 1
							lines[i].Size = Vector3.new(0.3, 0.1, math.max(0.2, (b - a).Magnitude))
							lines[i].CFrame = CFrame.lookAt((a + b) / 2, b)
						end
					end
					return S.alive(rec)
				end, 3.2)
				S.say(u.model, "VIA, CARBONCINI!", c, 0.7)
				S.anim(0.45, function(a)
					st.fly = a
				end)
				S.seq({
					{ 0.45, function()
						st.lines = true
						st.hop = 0.6
						S.show("label", P + UP * 4, { tx = "TOC TOC TOC!", c = c, size = 0.8 })
						S.warn(P, R, 0.9, c)
					end },
					-- fiammata nel triangolo
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 3 do
							lumps[i].b.Color = c
							lumps[i].b.Material = Enum.Material.Neon
						end
						S.say(P + UP * 4, "SCOTTA!", c, 0.6)
						S.show("ring", P + UP * 0.3, { c = c, r = R, dur = 0.4 })
						S.fx("blast", { c = c, pos = P, r = R })
						S.hit(u, P, R, 4 * k, { knock = 8, burn = 1.5, fx = item.fx, bag = rec })
					end },
					-- il triangolo si stringe
					{ 1.15, function()
						if not S.alive(rec) then
							return
						end
						st.lines = false
						S.warn(P, 2.8, 0.7, c)
						S.anim(0.65, function(a)
							st.r = R + (1.1 - R) * a * a
							st.spin = a * 1.5
						end)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "STRIZZ!", c = c, size = 1.3 })
						S.shake(P, 1)
						S.hit(u, P, 2.8, 9 * k, { knock = 25, up = 14, stun = 0.5, fx = item.fx, bag = rec })
						for i = 1, 3 do
							S.remove(lumps[i].b)
							S.remove(lumps[i].e1)
							S.remove(lumps[i].e2)
						end
						S.show("smoke", P + UP, { c = COAL, r = 2 })
						-- il diamante
						local gem = S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = GEM, mat = "Glass", transp = 0.1, life = 2,
							cf = CFrame.new(P + UP) })
						S.say(P + UP * 6, "CARBONE... DIAMANTE!", GEM, 1)
						S.show("sparkle", P + UP * 2, { c = GEM, n = 12 })
						S.anim(0.9, function(a)
							if gem.Parent then
								gem.CFrame = CFrame.new(P + UP * (1 + 3 * S.ease.out(a))) * CFrame.Angles(math.pi / 4, a * 12, math.pi / 4)
							end
						end, function()
							if not gem.Parent then
								return
							end
							S.fly(gem, gem.Position, G.pos(u) + UP * 2, 0.45, 3, function()
								S.remove(gem)
								if u.alive then
									S.show("label", G.pos(u) + UP * 5, { tx = "BLING!", c = GEM, size = 0.8 })
									G.heal(u, 4, u)
								end
							end, 2)
						end)
					end },
				})
			end, "carbone")
		end,
	}
end
