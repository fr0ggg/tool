-- MOSCA NELLA MINESTRA (stella N, throw): la zuppa lanciata in faccia resta. In piu' sul nemico piomba una
-- SCODELLA gigante ("SPLASH!", il cerchio e' l'avviso) e lui si ritrova a mollo nel brodo. Dentro una
-- mosca con la cuffietta nuota a dorso tutta felice: "CHE BEL BRODINO!". "CAMERIERE!!": din din, dal cielo
-- cala la CAMPANA d'argento dei ristoranti eleganti e si chiude sulla scodella, "CLONK!". Quando si rialza,
-- la mosca e' seduta sul pomello: "IL BRODO E' MIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHINA = Color3.fromRGB(245, 245, 240)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local FLY = Color3.fromRGB(35, 35, 40)
	local CAP = Color3.fromRGB(255, 120, 170)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cSoup = item.colors[1] or Color3.fromRGB(120, 190, 70)
			local c = G.fxColor(item.fx, cSoup)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.8
				local bowl = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 8, 8), color = CHINA, life = L })
				local soup = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7.2, 7.2), color = cSoup, life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 8.2, 8.2), color = CAP, life = L })
				local fly = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 1.1), color = FLY, life = L, transp = 1 })
				local cap = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.45, 0.7), color = CAP, life = L, transp = 1 })
				local wings = {
					S.part({ size = Vector3.new(0.9, 0.08, 0.5), color = Color3.fromRGB(220, 240, 255), transp = 1, life = L }),
					S.part({ size = Vector3.new(0.9, 0.08, 0.5), color = Color3.fromRGB(220, 240, 255), transp = 1, life = L }),
				}
				local dome = S.part({ shape = "Ball", size = Vector3.new(8.6, 6.4, 8.6), color = SILVER, mat = "Metal", life = L, transp = 1 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SILVER, mat = "Metal", life = L, transp = 1 })
				local st = { y = 16, dy = 30, swim = true, on = 0, ang = 0 }
				S.loop(function(dt, t)
					if not bowl.Parent then
						return false
					end
					local B = P + UP * (0.8 + st.y)
					bowl.CFrame = CFrame.new(B) * CFrame.Angles(0, 0, math.pi / 2)
					band.CFrame = CFrame.new(B + UP * 0.55) * CFrame.Angles(0, 0, math.pi / 2)
					soup.CFrame = CFrame.new(B + UP * 0.75) * CFrame.Angles(0, 0, math.pi / 2)
					local D = P + UP * (1.6 + st.dy)
					dome.CFrame = CFrame.new(D)
					knob.CFrame = CFrame.new(D + UP * 3.4)
					local fp
					if st.swim then
						st.ang = st.ang + dt * 2.2
						fp = B + UP * 1 + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 2.4
						local tang = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
						fly.CFrame = CFrame.lookAt(fp, fp + tang) * CFrame.Angles(0, 0, math.pi)
					else
						fp = D + UP * 4.2
						fly.CFrame = CFrame.new(fp) * CFrame.Angles(0, t * 2, 0)
					end
					cap.CFrame = fly.CFrame * CFrame.new(0, 0, -0.45)
					local flap = math.sin(t * 22) * 0.6
					wings[1].CFrame = fly.CFrame * CFrame.new(0.6, 0.3, 0) * CFrame.Angles(0, 0, flap)
					wings[2].CFrame = fly.CFrame * CFrame.new(-0.6, 0.3, 0) * CFrame.Angles(0, 0, -flap)
					return S.alive(rec)
				end, L)
				S.warn(P, 4, 0.7, c)
				S.anim(0.6, function(a)
					st.y = 16 * (1 - a * a)
				end)
				S.seq({
					{ 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLASH!", c = cSoup, size = 1.2 })
						S.fx("geyser", { c = cSoup, pos = P, r = 3 })
						S.hit(u, P, 4, 5 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = rec })
						for _, p in ipairs({ fly, cap, wings[1], wings[2] }) do
							p.Transparency = 0
						end
						S.say(fly, "CHE BEL BRODINO!", CAP, 1)
					end },
					{ 1.3, function()
						S.show("label", P + UP * 9, { tx = "CAMERIERE!!", c = Color3.new(1, 1, 1), size = 1.3 })
						S.say(P + UP * 13, "DIN DIN!", SILVER, 0.7)
						S.warn(P, 4.5, 0.8, c)
						dome.Transparency = 0
						knob.Transparency = 0
						S.anim(0.75, function(a)
							st.dy = 30 * (1 - a) * (1 - a) + 0.01
						end)
					end },
					{ 1.85, function()
						st.swim = false
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CLONK!", c = SILVER, size = 1.4 })
						S.shake(P, 1)
						S.hit(u, P, 4.5, 9 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						S.anim(0.4, function(a)
							st.dy = 5 * S.ease.out(a)
						end)
						S.say(fly, "IL BRODO E' MIO!", CAP, 0.9)
					end },
					{ 3.3, function()
						for _, p in ipairs({ bowl, soup, band, fly, cap, wings[1], wings[2], dome, knob }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "mosca nella minestra")
		end,
	}
end
