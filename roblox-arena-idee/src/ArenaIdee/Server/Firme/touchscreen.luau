-- TOUCHSCREEN (stella L, strike): il colpo istantaneo dove tocchi resta. In piu' sotto il nemico il
-- pavimento diventa uno SCHERMO di vetro azzurro e dall'alto scende un DITO gigante. "TAP!": tocca lo
-- schermo proprio su di lui (il cerchio avvisa prima) e lo stordisce un attimo. Poi si rialza: "DOPPIO
-- TAP..." e il cerchio si allarga. Al secondo tocco lo schermo fa "ZOOM!": si ingrandisce di colpo e
-- sbalza via tutti quelli sopra. Il dito saluta con uno "SWIPE!" di lato e se ne va.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(80, 200, 255)
	local SKIN = Color3.fromRGB(255, 205, 160)
	local NAIL = Color3.fromRGB(255, 235, 230)
	local DOWN = CFrame.Angles(0, 0, math.pi / 2)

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
			local cS = item.colors[2] or SKY
			local c = G.fxColor(item.fx, cS)
			G.after(0.2, function()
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
				local L = 3
				local pane = S.part({ size = Vector3.new(8, 0.12, 8), color = c, neon = true, transp = 0.55, life = L, cf = S.face(P + UP * 0.08, d) })
				local frame = S.part({ size = Vector3.new(9, 0.08, 9), color = item.colors[1] or Color3.fromRGB(25, 25, 30), life = L, cf = S.face(P + UP * 0.03, d) })
				local finger = S.part({ shape = "Cylinder", size = Vector3.new(7, 2.4, 2.4), color = SKIN, life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = SKIN, life = L })
				local nail = S.part({ size = Vector3.new(1.6, 0.25, 1.8), color = NAIL, life = L })
				local st = { pos = P + UP * 14, lean = 0.25 }
				S.loop(function()
					if not finger.Parent then
						return false
					end
					local cf = S.face(st.pos, d) * CFrame.Angles(st.lean, 0, 0)
					tip.CFrame = cf * CFrame.new(0, 1.2, 0)
					finger.CFrame = cf * CFrame.new(0, 4.7, 0) * DOWN
					nail.CFrame = cf * CFrame.new(0, 1.6, 1.05) * CFrame.Angles(-0.3, 0, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.pos = P + UP * (14 - 9 * S.ease.out(a))
				end)
				S.warn(P, 3, 0.7, c)
				local function tap(t0, big)
					S.seq({
						{ t0, function()
							S.anim(0.1, function(a)
								st.pos = P + UP * (5 - 4.4 * a)
							end)
						end },
						{ t0 + 0.1, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("ring", P, { c = c, c2 = Color3.new(1, 1, 1), r = big and 7 or 3.5, n = big and 3 or 1 })
							if big then
								S.show("label", P + UP * 7, { tx = "ZOOM!", c = c, size = 1.4 })
								S.anim(0.25, function(a)
									local s = 8 + 6 * S.ease.back(a)
									pane.Size = Vector3.new(s, 0.12, s)
									frame.Size = Vector3.new(s + 1, 0.08, s + 1)
								end)
								S.hit(u, P, 6, 8 * k, { knock = 42, up = 14, fx = item.fx, bag = rec })
							else
								S.show("label", P + UP * 6, { tx = "TAP!", c = SKIN, size = 1 })
								S.hit(u, P, 3, 5 * k, { knock = 2, stun = 0.4, fx = item.fx, bag = rec })
							end
						end },
						{ t0 + 0.2, function()
							S.anim(0.2, function(a)
								st.pos = P + UP * (0.6 + 4.4 * a)
							end)
						end },
					})
				end
				tap(0.6, false)
				S.seq({
					{ 0.95, function()
						S.say(P + UP * 9, "DOPPIO TAP...", c, 0.7)
						S.warn(P, 6, 0.65, c)
					end },
				})
				tap(1.5, true)
				S.seq({
					{ 2.1, function()
						S.show("label", P + UP * 6 + side * 3, { tx = "SWIPE!", c = SKIN, size = 0.9 })
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from + side * 14 * a * a + UP * 3 * a
							st.lean = 0.25 + a
						end)
						S.fade(finger, 0.5)
						S.fade(tip, 0.5)
						S.fade(nail, 0.5)
						S.fade(pane, 0.6)
						S.fade(frame, 0.6)
					end },
				})
			end, "touchscreen")
		end,
	}
end
