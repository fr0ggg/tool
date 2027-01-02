-- BOMBA ALLA CREMA (stella P, bomb): il dolce fritto che schizza crema ovunque resta. In piu' una bomba alla
-- crema GIGANTE rotola accanto al nemico e dall'alto scende la pinza del pasticcere: "QUESTA E' MIA!". La
-- pinza la stringe, "STRIZZ...", la bomba si schiaccia e dal buco parte un getto di crema gialla lungo la
-- striscia accesa, dritto sul nemico: "SPRUZZ!". Per finire un setaccio sopra il nemico scuote giu' una nuvola di
-- zucchero a velo (il cerchio bianco avvisa): "ZUCCHERO A VELO!", e chi c'e' sotto si muove al rallentatore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(215, 150, 75)
	local CREAM = Color3.fromRGB(255, 225, 110)
	local SUGAR = Color3.fromRGB(250, 250, 250)
	local STEEL = Color3.fromRGB(190, 195, 205)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cD = item.colors[1] or DOUGH
			local cC = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, cC)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- la bomba si ferma poco prima del nemico: i getti escono di lato, lungo d, e lo passano
				local B = P - d * 6
				local L = 4
				local bomb = S.part({ shape = "Ball", size = Vector3.new(4, 3.4, 4), color = cD, mat = "Sand", life = L })
				local jawA = S.part({ size = Vector3.new(0.6, 4.5, 3), color = STEEL, mat = "Metal", life = L })
				local jawB = S.part({ size = Vector3.new(0.6, 4.5, 3), color = STEEL, mat = "Metal", life = L })
				local jetA = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = cC, transp = 1, life = L })
				local sieve = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6, 6), color = STEEL, mat = "DiamondPlate", transp = 1, life = L })
				local st = { roll = 0, jaw = 12, squash = 0, jet = 0, sieve = 0, shakeS = 0, on = true }
				S.loop(function(dt, t)
					if not (st.on and bomb.Parent) then
						return false
					end
					local from = B - d * 10
					local pos = from:Lerp(B, st.roll) + UP * (1.7 - st.squash * 0.6)
					local sq = 1 + st.squash * 0.5
					bomb.Size = Vector3.new(4 / sq, 3.4 * sq * 0.8 + 0.6, 4 / sq)
					bomb.CFrame = CFrame.lookAt(pos, pos + d) * CFrame.Angles(-st.roll * 8, 0, 0)
					local open = st.jaw + 2.2 / sq
					jawA.CFrame = CFrame.lookAt(B + side * open + UP * 2.5, B + side * open + UP * 2.5 + d)
					jawB.CFrame = CFrame.lookAt(B - side * open + UP * 2.5, B - side * open + UP * 2.5 + d)
					if st.jet > 0 then
						local len = 13 * st.jet
						jetA.Transparency = 0.1
						jetA.Size = Vector3.new(len, 1.4, 1.4)
						jetA.CFrame = CFrame.lookAt(B + UP * 1.5 + d * (len / 2), B + UP * 1.5 + d * len) * CFrame.Angles(0, math.pi / 2, 0)
					end
					if st.sieve > 0 then
						sieve.Transparency = 1 - st.sieve
						local j = math.sin(t * 40) * 0.5 * st.shakeS
						sieve.CFrame = CFrame.new(P + UP * 9 + side * j) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.roll = S.ease.out(a)
				end)
				S.anim(0.5, function(a)
					st.jaw = 12 * (1 - S.ease.out(a))
				end)
				S.say(B + UP * 7, "QUESTA E' MIA!", STEEL, 0.7)
				-- la striscia d'avviso del getto
				local lane = S.part({ size = Vector3.new(1.6, 0.15, 13), color = c, neon = true, transp = 0.4, life = 1.3 })
				lane.CFrame = CFrame.lookAt(B + d * 6.5 + UP * 0.1, B + d * 7.5 + UP * 0.1)
				S.seq({
					{ 0.55, function()
						S.say(B + UP * 6, "STRIZZ...", cC, 0.6)
						S.anim(0.5, function(a)
							st.squash = a
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.jet = a
						end)
						S.show("label", P + UP * 6, { tx = "SPRUZZ!", c = cC, size = 1.3 })
						S.show("props", P + UP * 2, { mode = "ball", c = cC, n = 8, size = 0.6 })
						S.line(u, B, B + d * 13, 2, 7 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.sieve = a
						end)
					end },
					{ 1.6, function()
						S.fade(jetA, 0.3)
						st.shakeS = 1
						S.warn(P, 4.5, 0.85, SUGAR)
						S.say(P + UP * 11, "ZUCCHERO A VELO!", SUGAR, 0.9)
						S.show("smoke", P + UP * 7, { c = SUGAR, n = 6, r = 2.5 })
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("smoke", P + UP * 2, { c = SUGAR, n = 12, r = 4 })
						S.show("sparkle", P + UP * 3, { c = SUGAR, n = 10 })
						S.hit(u, P, 4.5, 5 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						st.shakeS = 0
						S.fade(sieve, 0.4)
						S.fade(bomb, 0.4)
						S.fade(jawA, 0.4)
						S.fade(jawB, 0.4)
					end },
					{ 3.5, function()
						st.on = false
					end },
				})
			end, "bomba_alla_crema")
		end,
	}
end
