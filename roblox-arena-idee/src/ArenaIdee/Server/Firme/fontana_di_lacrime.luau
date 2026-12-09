-- FONTANA DI LACRIME (stella O, strike): scoppi a piangere, "BUAAAH!", e sopra il nemico vola un
-- FAZZOLETTONE a quadretti: "ASCIUGO IO!". Le tue lacrime ci volano dentro una dopo l'altra, il fazzoletto
-- si inzuppa, diventa blu e pesante e gocciola "PLIC... PLOC!" sul nemico. Poi si arrotola come una corda
-- e si STRIZZA da solo (il cerchio grande e' l'avviso): "STRIZZ!", e giu' una cascata che si allarga in
-- un'onda e travolge tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(245, 245, 250)
	local CHECK = Color3.fromRGB(90, 160, 240)
	local WATER = Color3.fromRGB(80, 170, 255)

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
			local cC = item.colors[1] or CLOTH
			local cB = item.colors[2] or CHECK
			local c = G.fxColor(item.fx, WATER)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			S.say(u.model, "BUAAAH!", c, 0.7)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.8
				local cloth = S.part({ size = Vector3.new(6, 0.2, 6) * s, color = cC, mat = "Fabric", life = L })
				local hem = S.part({ size = Vector3.new(6.6, 0.15, 6.6) * s, color = cB, mat = "Fabric", life = L })
				local st = { pos = G.pos(u) + UP * 5, wet = 0, sag = 0, twist = 0, roll = 0 }
				S.loop(function(dt, t)
					if not cloth.Parent then
						return false
					end
					local r = st.roll
					local cf = CFrame.new(st.pos) * CFrame.Angles(st.twist, 0, math.sin(t * 3) * 0.08 * (1 - r))
					cloth.Size = Vector3.new(6 + 3 * r, 0.2 + 1.2 * r, 6 - 4.8 * r) * s
					cloth.CFrame = cf * CFrame.new(0, -st.sag, 0)
					cloth.Color = cC:Lerp(c, st.wet)
					hem.Size = Vector3.new(6.6 + 2.6 * r, 0.15 + 1 * r, 6.6 - 5.2 * r) * s
					hem.CFrame = cf * CFrame.new(0, -st.sag - 0.1, 0)
					hem.Transparency = r
					return S.alive(rec)
				end, L)
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(P + UP * 10, S.ease.out(a)) + UP * (3 * 4 * a * (1 - a))
				end)
				S.say(P + UP * 13, "ASCIUGO IO!", cB, 0.6)
				-- le lacrime volano nel fazzoletto
				for i = 1, 5 do
					G.after(0.3 + i * 0.1, function()
						if not (u.alive and cloth.Parent) then
							return
						end
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), color = c, mat = "Glass", transp = 0.15, life = 0.6 })
						S.fly(drop, G.pos(u) + UP * 2, P + UP * 10, 0.45, 5)
						st.wet = math.min(1, st.wet + 0.2)
						st.sag = st.sag + 0.15
					end, "lacrime goccia")
				end
				local splash = S.ground(P)
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						splash = S.ground(e and e.alive and G.pos(e) or P)
						S.warn(splash, 3, 0.6, c)
						S.say(cloth, "PLIC...", c, 0.4)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 2, 1.6), color = c, mat = "Glass", transp = 0.1, life = 0.4 })
						S.fly(blob, P + UP * 9, splash + UP, 0.15, 0)
						S.show("label", splash + UP * 5, { tx = "PLOC!", c = c, size = 1 })
						S.hit(u, splash, 3, 4 * k, { knock = 4, slow = 1.2, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						P = S.ground(e and e.alive and G.pos(e) or P)
						local p0 = st.pos
						S.warn(P, 8, 1.0, c)
						S.say(P + UP * 13, "STRIZZ... STRIZZ...", cB, 0.9)
						S.anim(0.95, function(a)
							st.pos = p0:Lerp(P + UP * 10, math.min(1, a * 4))
							st.roll = math.min(1, a * 2)
							st.sag = 0
							st.twist = a * a * 14
						end)
						S.show("glyphs", P + UP * 9, { tx = "'", c = c, n = 10, r = 2, mode = "rain", dur = 0.9 })
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "STRIZZ!", c = cB, size = 1.4 })
						local col = S.part({ shape = "Cylinder", size = Vector3.new(9, 3.2, 3.2), color = c, mat = "Glass", transp = 0.25, life = 0.8, cf = CFrame.new(P + UP * 5) * CFrame.Angles(0, 0, math.pi / 2) })
						S.fade(col, 0.7)
						local wave = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2, 2), color = c, mat = "Glass", transp = 0.3, life = 1 })
						S.anim(0.6, function(a)
							if wave.Parent then
								local r = 2 + 14 * a
								wave.Size = Vector3.new(1.4 * (1 - a) + 0.2, r, r)
								wave.CFrame = CFrame.new(P + UP * 0.7) * CFrame.Angles(0, 0, math.pi / 2)
								wave.Transparency = 0.3 + 0.7 * a
							end
						end)
						S.fx("geyser", { c = c, pos = P, r = 5 })
						S.show("ring", P + UP, { c = c, n = 3, r = 8 })
						S.shake(P, 0.5)
						S.hit(u, P, 8, 11 * k, { knock = 42, up = 8, fx = item.fx, bag = rec })
						S.fade(cloth, 0.5)
						S.fade(hem, 0.5)
					end },
				})
			end, "fontana di lacrime")
		end,
	}
end
