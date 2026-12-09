-- KAKIGORI (stella S, trap): la montagnola di ghiaccio tritato che congela chi la tocca resta. In piu' sopra
-- il nemico compare un BLOCCO DI GHIACCIO con la manovella che gira da solo: "GRATTA GRATTA!", e gli nevica
-- addosso finche' attorno a lui cresce una montagnola di neve (il cerchio e' l'avviso). Tre bottigliette
-- la colorano a turno, "FRAGOLA! MELONE! LIMONE!", e poi arriva il CUCCHIAINO gigante: "CUCCHIAIATA!",
-- scava sotto di lui e lo lancia in aria con mezza montagnola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(200, 235, 255)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local SYRUP = { Color3.fromRGB(240, 70, 100), Color3.fromRGB(120, 220, 110), Color3.fromRGB(250, 225, 70) }
	local NAMES = { "FRAGOLA!", "MELONE!", "LIMONE!" }
	local STEEL = Color3.fromRGB(210, 215, 225)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local syr = { item.colors[2] or SYRUP[1], SYRUP[2], SYRUP[3] }
				local c = G.fxColor(item.fx, item.colors[1] or ICE)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local block = S.part({ size = Vector3.new(3.4, 2.4, 3.4), color = c, mat = "Glass", transp = 0.3, life = L })
				local crank = S.part({ size = Vector3.new(0.4, 0.4, 2.6), color = STEEL, mat = "Metal", life = L })
				local mound = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SNOW, mat = "Snow", life = L, cf = CFrame.new(P) })
				local bottle = S.part({ shape = "Cylinder", size = Vector3.new(2, 1, 1), color = syr[1], life = L, transp = 1 })
				local handle = S.part({ size = Vector3.new(0.5, 0.3, 7), color = STEEL, mat = "Metal", life = L, transp = 1 })
				local scoop = S.part({ shape = "Ball", size = Vector3.new(3.2, 1.2, 3.2), color = STEEL, mat = "Metal", life = L, transp = 1 })
				local st = { spin = 0, turn = 8 }
				local top = P + UP * 10
				S.loop(function(dt, t)
					if not block.Parent then
						return false
					end
					st.spin = st.spin + dt * st.turn
					local cf = CFrame.new(top) * CFrame.Angles(0, st.spin, 0)
					block.CFrame = cf
					crank.CFrame = cf * CFrame.new(0, 1.5, 0) * CFrame.Angles(st.spin, 0, 0) * CFrame.new(0, 0, 1)
					return S.alive(rec)
				end, L)
				S.say(top + UP * 3, "GRATTA GRATTA!", c, 0.8)
				S.warn(P, 4, 1.25, c)
				S.anim(1.2, function(a)
					local r = 0.5 + 8 * a
					mound.Size = Vector3.new(r, r * 0.65, r)
					mound.CFrame = CFrame.new(P + UP * r * 0.1)
					block.Size = Vector3.new(3.4, 2.4 * (1 - a * 0.6), 3.4)
				end)
				S.show("glyphs", top, { tx = "*", c = SNOW, mode = "rain", n = 14, dur = 1.2 })
				S.seq({
					{ 0.9, function()
						if u.alive then
							S.hit(u, P, 4, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						end
						S.show("label", P + UP * 5, { tx = "BRRR!", c = c, size = 0.8 })
					end },
					{ 1.25, function()
						st.turn = 0
						S.fade(block, 0.3)
						S.fade(crank, 0.3)
					end },
				})
				for i = 1, 3 do
					S.seq({
						{ 1.1 + (i - 1) * 0.25, function()
							bottle.Transparency = 0
							bottle.Color = syr[i]
							local bp = P + UP * 6 + side * ((i - 2) * 2)
							bottle.CFrame = CFrame.new(bp) * CFrame.Angles(0, 0, -0.6)
							S.say(bp + UP * 2, NAMES[i], syr[i], 0.4)
							mound.Color = SNOW:Lerp(syr[i], 0.6)
						end },
					})
				end
				S.seq({
					{ 1.7, function()
						bottle.Transparency = 1
						S.warn(P, 4, 0.65, syr[1])
						handle.Transparency = 0
						scoop.Transparency = 0
						S.say(P + UP * 6, "CUCCHIAIATA!", STEEL, 0.7)
						local A0 = P - side * 8 + UP * 1
						S.anim(0.6, function(a)
							local p = A0:Lerp(P + UP * 0.5, S.ease.out(a))
							scoop.CFrame = CFrame.lookAt(p, p + side)
							handle.CFrame = CFrame.lookAt(p, p + side) * CFrame.new(0, 0.8, 4) * CFrame.Angles(0.3, 0, 0)
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", P + UP * 2, { mode = "ball", c = mound.Color, n = 10, size = 0.6 })
						S.hit(u, P, 4, 9 * k, { knock = 8, up = 28, fx = item.fx, bag = rec })
						local p0 = scoop.Position
						S.anim(0.4, function(a)
							local p = p0 + UP * 7 * math.sin(a * math.pi * 0.5) + side * 3 * a
							local cf = CFrame.lookAt(p, p + side) * CFrame.Angles(a * 1.2, 0, 0)
							scoop.CFrame = cf
							handle.CFrame = cf * CFrame.new(0, 0.8, 4) * CFrame.Angles(0.3, 0, 0)
							local r = 8.5 * (1 - a * 0.5)
							mound.Size = Vector3.new(r, r * 0.65 * (1 - a * 0.5), r)
						end)
					end },
					{ 3.0, function()
						for _, p in ipairs({ mound, handle, scoop, bottle }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "kakigori")
		end,
	}
end
