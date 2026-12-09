-- PALCO (stella J, forza): sotto i piedi del nemico spunta un palchetto di legno con il sipario viola e il
-- riflettore puntato addosso: "E ORA... UN BELL'APPLAUSO!". Ma dal pubblico invisibile arriva solo "BUUU!":
-- tre pomodori volano sul palco (un cerchio rosso per ognuno) e lo impiastricciano. Per finire, dalle quinte
-- sbuca il lungo bastone a uncino del vecchio teatro, lo aggancia e lo trascina via di forza: "FUORI SCENA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local CURTAIN = Color3.fromRGB(120, 40, 170)
	local TOMATO = Color3.fromRGB(220, 40, 30)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local wood = item.colors[3] or WOOD
			local curtainC = item.colors[2] or CURTAIN
			local c = G.fxColor(item.fx, curtainC)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local W = 10 * sz
				local L = 3.4
				local floor = S.part({ size = Vector3.new(W, 0.8, W * 0.8), color = wood, mat = "WoodPlanks", life = L })
				local back = S.part({ size = Vector3.new(W, 7 * sz, 0.4), color = curtainC, mat = "Fabric", life = L })
				local postL = S.part({ size = Vector3.new(0.6, 8 * sz, 0.6), color = Color3.fromRGB(40, 35, 40), life = L })
				local postR = S.part({ size = Vector3.new(0.6, 8 * sz, 0.6), color = Color3.fromRGB(40, 35, 40), life = L })
				local truss = S.part({ size = Vector3.new(W + 0.6, 0.6, 0.6), color = Color3.fromRGB(40, 35, 40), life = L })
				local base = S.face(P, -d)
				S.anim(0.4, function(a)
					local y = -8 * (1 - S.ease.back(a))
					local cf = base * CFrame.new(0, y, 0)
					floor.CFrame = cf * CFrame.new(0, 0.2, 0)
					back.CFrame = cf * CFrame.new(0, 3.5 * sz, W * 0.42)
					postL.CFrame = cf * CFrame.new(-W / 2, 4 * sz, W * 0.42)
					postR.CFrame = cf * CFrame.new(W / 2, 4 * sz, W * 0.42)
					truss.CFrame = cf * CFrame.new(0, 8 * sz, W * 0.42)
				end)
				S.show("spot", P, { c = Color3.fromRGB(255, 250, 210), dur = 2.8, r = 3 })
				S.say(P + UP * 9 * sz, "E ORA... UN BELL'APPLAUSO!", c, 0.9)
				-- dal pubblico: BUUU! e pomodori
				G.after(0.75, function()
					if S.alive(rec) and u.alive then
						S.show("label", G.pos(u) + UP * 6, { tx = "BUUU!", c = TOMATO, size = 1.2 })
					end
				end, "palco buuu")
				for i = 1, 3 do
					G.after(0.8 + (i - 1) * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local t = S.enemy(u, 30)
						local T = S.ground(t and G.pos(t) or P)
						if (T - P).Magnitude > W * 0.6 then
							T = P
						end
						S.warn(T, 2.6, 0.6, TOMATO)
						local from = G.pos(u) - d * 2 + side * (i - 2) * 3 + UP * 2
						local tom = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = TOMATO, life = 1 })
						S.fly(tom, from, T + UP * 1.5, 0.6, 6, function()
							S.remove(tom)
							S.show("label", T + UP * 4, { tx = "SPLAT!", c = TOMATO, size = 0.8 })
							S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.4, 2.4), color = TOMATO, life = 2,
								cf = CFrame.new(T + UP * 0.65) * CFrame.Angles(0, 0, math.pi / 2) })
							if u.alive then
								S.hit(u, T, 2.6, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
							end
						end, 2)
					end, "palco pomodoro")
				end
				-- il bastone a uncino dalle quinte
				local Wg = P + side * (W / 2 + 7)
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local pole = S.part({ shape = "Cylinder", size = Vector3.new(12, 0.5, 0.5), color = wood, mat = "Wood", life = 1.8 })
					local crook = S.part({ size = Vector3.new(0.5, 2.6, 0.5), color = wood, mat = "Wood", life = 1.8 })
					local tip = S.part({ size = Vector3.new(1.6, 0.5, 0.5), color = wood, mat = "Wood", life = 1.8 })
					local hookAt = 0
					local function put()
						local endp = Wg:Lerp(P - side * 2.2, hookAt) + UP * 3.4
						local cf = CFrame.lookAt(endp, endp + side)
						if pole.Parent then
							pole.CFrame = cf * CFrame.new(0, 0, -6) * CFrame.Angles(0, math.pi / 2, 0)
							crook.CFrame = CFrame.new(endp - UP * 1.2)
							tip.CFrame = CFrame.lookAt(endp - UP * 2.4 + side * 0.7, endp - UP * 2.4 + side * 2)
								* CFrame.Angles(0, math.pi / 2, 0)
						end
					end
					put()
					S.warn(P, 3.6 * sz, 0.75, c)
					S.say(Wg + UP * 6, "TEMPO SCADUTO!", c, 0.8)
					S.anim(0.6, function(a)
						hookAt = S.ease.out(a)
						put()
					end)
					G.after(0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "FUORI SCENA!", c = c, size = 1.3 })
						S.sweep(u, P - side * 25, P + side * 1, 3.6 * sz, 8 * k, { knock = 70, up = 8, fx = item.fx, bag = rec })
						S.anim(0.35, function(a)
							hookAt = 1 - a
							put()
						end, function()
							S.fade(pole, 0.3)
							S.fade(crook, 0.3)
							S.fade(tip, 0.3)
						end)
					end, "palco uncino")
				end, "palco quinte")
				G.after(3.0, function()
					local list = { floor, back, postL, postR, truss }
					for j = 1, #list do
						S.fade(list[j], 0.35)
					end
				end, "palco via")
			end, "palco")
		end,
	}
end
