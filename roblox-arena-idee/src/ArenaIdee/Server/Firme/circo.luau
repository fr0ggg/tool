-- CIRCO (stella F, evocazione): i tre pagliacci escono come sempre. In piu' sopra il nemico cala dal
-- cielo un tendone a strisce in miniatura (il cerchio a terra e' l'avviso) che lo chiude dentro come una
-- gabbia: lui rallenta, parte il rullo di tamburi "TRRRRR..." con il riflettore puntato e il tendone
-- trema tutto. Poi "TA-DAAA!": il tendone scoppia in coriandoli, i teli volano via e chi c'era dentro
-- viene lanciato in aria, tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local c2 = item.colors[2] or Color3.fromRGB(250, 250, 250)
			local c3 = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(255, 220, 60))
			local R, H = 5, 7
			local center
			local panels, base = {}, {}
			local drop, shakeAmt = 22, 0
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = G.nearestEnemy(u.team, rec.pos or G.pos(u), 60)
					center = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
					S.warn(center, R, 0.8, c1)
					S.say(center + UP * (H + drop), "SIGNORE E SIGNORI!", c3, 1)
					local top = center + UP * H
					for i = 1, N do
						local a = (i - 0.5) / N * math.pi * 2
						local foot = center + Vector3.new(math.cos(a), 0, math.sin(a)) * R
						local mid = (foot + top) / 2
						base[i] = CFrame.lookAt(mid, top)
						panels[i] = S.part({ size = Vector3.new(2 * R * math.tan(math.pi / N) + 0.3, 0.25, (top - foot).Magnitude), cf = base[i] + UP * drop, color = i % 2 == 0 and c2 or c1, mat = "Fabric", life = 3.6 })
					end
					base[N + 1] = CFrame.new(top + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2)
					panels[N + 1] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.3, 0.3), cf = base[N + 1] + UP * drop, color = c3, mat = "Metal", life = 3.6 })
					base[N + 2] = CFrame.new(top + UP * 1.4 + Vector3.new(0.6, 0, 0))
					panels[N + 2] = S.part({ size = Vector3.new(1.2, 0.7, 0.1), cf = base[N + 2] + UP * drop, color = c3, neon = true, life = 3.6 })
					S.anim(0.8, function(a)
						drop = 22 * (1 - S.ease.bounce(a))
					end)
					S.loop(function(dt, t)
						if not panels[1].Parent then
							return false
						end
						for i = 1, #panels do
							local wig = shakeAmt * math.sin(t * 40 + i)
							panels[i].CFrame = base[i] + UP * drop + Vector3.new(wig * 0.15, 0, wig * 0.1)
						end
						return S.alive(rec) and t < 2.05
					end, 2.2)
				end },
				{ 1.1, function()
					if not (center and S.alive(rec) and u.alive) then
						return
					end
					S.fx("thud", { pos = center, r = R })
					S.hit(u, center, R, 3 * k, { knock = 0, slow = 1.3, fx = item.fx, bag = rec })
					S.show("spot", center, { c = c3, dur = 1.3 })
					S.say(center + UP * (H + 3), "TRRRRR...", c3, 1.2)
					shakeAmt = 1
				end },
				{ 1.8, function()
					if center then
						S.warn(center, R + 1, 0.6, c3)
						shakeAmt = 2.5
					end
				end },
				{ 2.4, function()
					if not center then
						return
					end
					shakeAmt = 0
					for i = 1, #panels do
						local p = panels[i]
						if p.Parent then
							local out = p.Position - center
							out = Vector3.new(out.X, 0, out.Z)
							out = out.Magnitude > 0.1 and out.Unit or UP
							S.fly(p, p.Position, p.Position + out * 9 + UP * 4, 0.7, 4, function() S.fade(p, 0.4) end, 1)
						end
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", center + UP * (H + 2), { tx = "TA-DAAA!", c = c3, size = 1.3 })
					S.show("confetti", center + UP * 3, { c = c1, c2 = c2, n = 30 })
					S.fx("pop", { c = c3, pos = center + UP * 3, r = R + 1 })
					local _, list = S.hit(u, center, R + 1, 9 * k, { knock = 20, up = 55, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
				end },
			})
		end,
	}
end
