-- SUPLEX (stella E, colpo): accanto a te salta fuori un lottatore che si scrocchia le braccia.
-- Sul nemico si accende un cerchio: il lottatore ci vola sopra con un balzo e lo afferra ("PRESO!"),
-- lo tira su e si inarca all'indietro facendo il ponte. Intanto a terra brillano le cinque punte di
-- una stella rossa (il secondo avviso): il nemico ricade a testa in giu', "SBAM!", e il terreno si
-- crepa davvero a stella. Il lottatore si rialza, alza le braccia e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local CRACK = Color3.fromRGB(45, 38, 35)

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
			local c = G.fxColor(item.fx, item.colors[2] or RED)
			dir = S.dir(u, rec.ps.aim)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local p0 = S.ground(G.pos(u) + side * 3)
			local man = S.model(item, { height = 4 * math.clamp(item.size or 1, 0.8, 1.4) })
			S.remove(man, 4)
			S.place(man, S.face(p0, dir))
			S.fx("poof", { pos = p0, r = 2, c = c })
			S.pose(man, "ArmL", CFrame.Angles(0, 0, math.rad(-150)), 0.2)
			S.pose(man, "ArmR", CFrame.Angles(0, 0, math.rad(150)), 0.2)
			S.say(man, "CRAC CRAC!", c, 0.6)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and man.Parent) then
					return
				end
				local e = S.enemy(u, 40)
				local at = e and S.ground(G.pos(e)) or S.front(u, 12)
				local fw = G.flatDir(p0, at)
				local land = at - fw * 1.6
				S.warn(at, 4, 0.7, c)
				S.pose(man, "ArmL", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
				S.pose(man, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
				S.fly(man, p0, land, 0.7, 7, function()
					if not (S.alive(rec) and u.alive and man.Parent) then
						return
					end
					S.place(man, S.face(land, fw))
					S.show("label", at + UP * 4, { tx = "PRESO!", c = c })
					local _, list = S.hit(u, at, 4, 2 * k, { knock = 0, stun = 1, up = 26, fx = item.fx, bag = rec })
					-- la stella rossa: le cinque crepe che stanno per aprirsi
					local cracks = {}
					for i = 1, 5 do
						cracks[i] = S.part({ size = Vector3.new(0.4, 0.12, 5.5), color = c, neon = true, transp = 0.35, life = 3,
							cf = CFrame.new(at + UP * 0.06) * CFrame.Angles(0, math.rad(i * 72), 0) * CFrame.new(0, 0, -2.75) })
					end
					S.warn(at, 5, 0.6, c)
					-- il ponte: il lottatore si inarca all'indietro
					S.anim(0.6, function(a)
						if man.Parent then
							S.place(man, S.face(land, fw) * CFrame.Angles(math.rad(150) * S.ease.inOut(a), 0, 0))
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, #list do
							G.knock(list[i].u, UP * -60)
						end
						S.hit(u, at, 5, 11 * k, { knock = 14, stun = 0.8, fx = item.fx, bag = rec })
						S.show("label", at + UP * 4.5, { tx = "SBAM!", c = c, size = 1.4 })
						S.fx("quake", { pos = at, r = 7 })
						S.fx("crater", { pos = at, r = 3 })
						S.show("props", at + UP, { c = CRACK, n = 10, mode = "cube" })
						S.shake(at, 1.2)
						for i = 1, #cracks do
							if cracks[i].Parent then
								cracks[i].Material = Enum.Material.Slate
								cracks[i].Color = CRACK
								cracks[i].Transparency = 0
								S.fade(cracks[i], 1.8)
							end
						end
						-- si rialza e saluta
						G.after(0.4, function()
							if not man.Parent then
								return
							end
							S.anim(0.4, function(a)
								if man.Parent then
									S.place(man, S.face(land, fw) * CFrame.Angles(math.rad(150) * (1 - a), 0, 0))
								end
							end, function()
								if man.Parent then
									S.pose(man, "ArmL", CFrame.Angles(0, 0, math.rad(-160)), 0.2)
									S.pose(man, "ArmR", CFrame.Angles(0, 0, math.rad(160)), 0.2)
									S.say(man, "CAMPIONE!", c, 0.8)
									S.fade(man, 0.9)
								end
							end)
						end, "suplex rialza")
					end)
				end)
			end, "suplex")
		end,
	}
end
