-- PIETRA FILOSOFALE (stella H, strike): il rubino ti gira sopra la testa e vola sul nemico. Sotto di lui
-- si disegna un cerchio alchemico con tre simboli che si accendono uno alla volta (l'avviso), poi
-- "TRASMUTAZIONE!": un lampo rosso e il nemico resta chiuso in una statua d'oro lucido, immobile.
-- Dopo un attimo la doratura si crepa e scoppia in una fontana di monete che rimbalzano: "DLIN DLIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local DARK = Color3.fromRGB(90, 20, 20)
	local RUBY = Color3.fromRGB(230, 30, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RUBY)
			local gold = item.colors[2] or GOLD
			local R = math.clamp(4.5 * (item.size or 1), 4, 7)
			local gem = S.model(item, { height = 1.6 })
			S.remove(gem, 3.8)
			local st = { follow = true, spin = 0 }
			S.loop(function(dt)
				if not (S.alive(rec) and gem.Parent and u.alive) then
					return false
				end
				st.spin = st.spin + dt * 5
				if st.follow then
					S.place(gem, CFrame.new(G.pos(u) + UP * 4.5) * CFrame.Angles(0, st.spin, 0))
				end
				return st.follow
			end, 1)
			S.say(gem, "ORO... ORO...", gold, 0.7)
			local P, E
			local glyphs = {}
			S.seq({
				-- il cerchio alchemico sotto il nemico
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					E = S.enemy(u, 55)
					P = S.ground(E and G.pos(E) or (G.pos(u) + dir * 16))
					st.follow = false
					S.fly(gem, S.cf(gem).Position, P + UP * 7, 0.5, 4)
					S.warn(P, R, 1.0, c)
					S.show("glyphs", P + UP * 0.5, { tx = "△▽○", mode = "orbit", r = R, n = 6, c = gold, dur = 1 })
					for i = 1, 3 do
						local a = i * math.pi * 2 / 3
						local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R - 0.6) + UP * 0.1
						glyphs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.6, 1.6), cf = CFrame.new(q) * CFrame.Angles(0, 0, math.pi / 2), color = DARK, life = 1.6 })
					end
				end },
				{ 0.5, function() if glyphs[1] then glyphs[1].Color = c; glyphs[1].Material = Enum.Material.Neon end end },
				{ 0.8, function() if glyphs[2] then glyphs[2].Color = c; glyphs[2].Material = Enum.Material.Neon end end },
				{ 1.05, function() if glyphs[3] then glyphs[3].Color = c; glyphs[3].Material = Enum.Material.Neon end end },
				-- TRASMUTAZIONE: statua d'oro
				{ 1.25, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 7, { tx = "TRASMUTAZIONE!", c = gold, size = 1.2 })
					S.flash(P + UP * 2, c, R + 4)
					S.fx("bolt", { c = c, from = P + UP * 7, to = P })
					local n, list = S.hit(u, P, R, 9 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
					local at = P
					if list and list[1] then
						at = S.ground(G.pos(list[1].u))
					end
					st.at = at
					local shell = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.6, 3.6), color = gold, mat = "Foil", transp = 0.1, life = 1.6 })
					st.shell = shell
					S.anim(0.3, function(a)
						if shell.Parent then
							local h = 6.5 * S.ease.back(a)
							shell.Size = Vector3.new(math.max(0.1, h), 3.6, 3.6)
							shell.CFrame = CFrame.new(at + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end)
					S.show("sparkle", at + UP * 3, { c = gold, n = 14 })
				end },
				-- la doratura si crepa
				{ 1.9, function()
					if not (S.alive(rec) and st.shell and st.shell.Parent) then
						return
					end
					S.say(st.shell, "CRIC... CRAC...", Color3.fromRGB(255, 240, 200), 0.6)
					S.warn(st.at, R + 1, 0.6, gold)
					S.anim(0.6, function(a)
						if st.shell.Parent then
							st.shell.CFrame = CFrame.new(st.at + UP * 3.25) * CFrame.Angles(math.sin(a * 50) * 0.05, 0, math.pi / 2)
						end
					end)
				end },
				{ 2.5, function()
					if st.shell then
						S.remove(st.shell)
					end
					if not (S.alive(rec) and u.alive and st.at) then
						return
					end
					S.show("label", st.at + UP * 6, { tx = "DLIN DLIN!", c = gold, size = 1 })
					S.show("props", st.at + UP * 3, { mode = "cyl", c = gold, n = 16, size = 0.5 })
					S.show("glyphs", st.at + UP * 2, { tx = "$", mode = "burst", n = 8, c = gold })
					S.hit(u, st.at, R + 1, 5 * k, { knock = 25, up = 14, fx = item.fx, bag = rec })
					if gem.Parent then
						S.fly(gem, S.cf(gem).Position, G.pos(u) + UP * 3, 0.5, 4)
						S.fade(gem, 0.6)
					end
				end },
			})
		end,
	}
end
