-- SOFFIONE DELLA DOCCIA (stella N, strike): la pioggia che non smette sopra i nemici resta. In piu' sopra il
-- nemico si apre un soffione gigante e accanto a lui si gira una CLESSIDRA: "DOCCIA ECOLOGICA: 3 SECONDI!".
-- Mentre la sabbia scende il getto si fa sempre piu' grosso ("SPLISH!", "SPLASH!"). Quando la sabbia
-- finisce, "TEMPO SCADUTO!": il soffione trema e scarica in un colpo tutto lo scaldabagno, "SPLAAASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local WATER = Color3.fromRGB(90, 175, 245)
	local SAND = Color3.fromRGB(235, 200, 120)
	local GLASS = Color3.fromRGB(220, 240, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local e0 = S.enemy(u, 60)
			S.base(u, item, { pos = e0 and G.pos(e0) or spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SILVER
			local cW = item.colors[2] or WATER
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 15))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local H = P + UP * 10
				local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4, 4), color = cS, mat = "Metal", life = L })
				local pipe = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.5, 0.5), color = cS, mat = "Metal", life = L })
				local jet = S.part({ shape = "Cylinder", size = Vector3.new(10, 1, 1), color = cW, transp = 0.55, life = L })
				-- la clessidra: due bulbi di vetro, la sabbia dentro, la cornice
				local O = S.ground(P - side * 4.5) + UP * 2.2
				local bulbs, sand = {}, {}
				for i = 1, 2 do
					bulbs[i] = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = GLASS, transp = 0.6, life = L })
					sand[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = SAND, life = L })
				end
				local frame = S.part({ size = Vector3.new(2.4, 0.3, 2.4), color = Color3.fromRGB(130, 90, 55), mat = "Wood", life = L })
				local st = { w = 0, sand = 0, flip = math.pi, shake = 0 }
				S.loop(function(dt, t)
					if not plate.Parent then
						return false
					end
					local j = Vector3.new(math.sin(t * 50), 0, math.cos(t * 41)) * st.shake
					plate.CFrame = CFrame.new(H + j) * CFrame.Angles(0, 0, math.pi / 2)
					pipe.CFrame = CFrame.new(H + j + UP * 2.6) * CFrame.Angles(0, 0, math.pi / 2)
					jet.Size = Vector3.new(9.6, 0.2 + st.w, 0.2 + st.w)
					jet.CFrame = CFrame.new(P + UP * 5) * CFrame.Angles(0, 0, math.pi / 2)
					local cf = CFrame.new(O) * CFrame.Angles(st.flip, 0, 0)
					bulbs[1].CFrame = cf * CFrame.new(0, 1, 0)
					bulbs[2].CFrame = cf * CFrame.new(0, -1, 0)
					local s1, s2 = 1.6 * (1 - st.sand) + 0.05, 1.6 * st.sand + 0.05
					sand[1].Size = Vector3.new(s1, s1, s1)
					sand[2].Size = Vector3.new(s2, s2, s2)
					sand[1].CFrame = cf * CFrame.new(0, 1, 0)
					sand[2].CFrame = cf * CFrame.new(0, -1, 0)
					frame.CFrame = cf * CFrame.new(0, 2.1, 0)
					return S.alive(rec)
				end, L)
				S.say(plate, "DOCCIA ECOLOGICA: 3 SECONDI!", cW, 0.9)
				S.anim(0.3, function(a)
					st.flip = math.pi * (1 - S.ease.back(a))
				end)
				S.anim(1.6, function(a)
					st.sand = a
					st.w = 1.2 + 2.6 * a
				end)
				S.warn(P, 3.5, 1.3, c)
				local function drip(tx, dmg)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = tx, c = cW, size = 0.9 })
					S.show("props", P + UP * 2, { c = cW, n = 6, mode = "ball" })
					S.hit(u, P, 3.5, dmg * k, { knock = 2, slow = 1.5, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.6, function()
						drip("SPLISH!", 3)
					end },
					{ 1.2, function()
						drip("SPLASH!", 4)
					end },
					{ 1.6, function()
						S.say(sand[2], "TEMPO SCADUTO!", SAND, 0.8)
						S.warn(P, 6, 0.7, c)
						st.w = 0.3
						S.anim(0.7, function(a)
							st.shake = 0.4 * a
						end)
					end },
					{ 2.3, function()
						st.shake = 0
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLAAASH!", c = cW, size = 1.4 })
						S.fx("geyser", { c = cW, pos = P, r = 5 })
						S.fx("pulse", { c = cW, pos = P, r = 6 })
						S.shake(P, 0.5)
						S.hit(u, P, 6, 9 * k, { knock = 18, up = 8, slow = 2, fx = item.fx, bag = rec })
						S.fade(jet, 0.3)
					end },
					{ 2.7, function()
						S.fade(plate, 0.4)
						S.fade(pipe, 0.4)
						for i = 1, 2 do
							S.fade(bulbs[i], 0.4)
							S.fade(sand[i], 0.4)
						end
						S.fade(frame, 0.4)
					end },
				})
			end, "soffione")
		end,
	}
end
