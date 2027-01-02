-- OMBRELLONE (stella F, lancio): lanci l'ombrellone chiuso come un giavellotto e si pianta accanto al
-- nemico "STOC!". Si apre di colpo "FLOP!" e a terra si allarga la sua ombra (l'avviso). Poi arriva una
-- folata "FIUUU!": il telo si rovescia all'insu' come quelli veri in spiaggia, l'ombrellone si strappa
-- dalla sabbia e vola via girando come un aquilone, portandosi in aria chi c'era sotto: "VOLA VIA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLE = Color3.fromRGB(225, 200, 150)
	local N = 8
	local LEN = 4.2
	local H = 6

	local function launch(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(230, 40, 40)
		local c2 = item.colors[2] or Color3.fromRGB(250, 250, 250)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 220, 255))
		local e = G.nearestEnemy(u.team, S.aim(u, rec.ps.aim, 50), 18) or S.enemy(u, 50)
		local at = e and S.ground(G.pos(e)) or S.front(u, 16, rec.ps.aim)
		local d = G.flatDir(G.pos(u), at)
		local plant = S.ground(at - d * 1.5)
		local pole = S.part({ size = Vector3.new(0.3, H, 0.3), color = POLE, mat = "Wood", life = 4 })
		local panels = {}
		for i = 1, N do
			panels[i] = S.part({ size = Vector3.new(2.6, 0.12, LEN), color = (i % 2 == 0) and c1 or c2, mat = "Fabric", life = 4 })
		end
		local tilt = 80
		-- disegna l'ombrellone: base = CFrame della punta in basso (asse Y = palo)
		local function draw(base)
			if not pole.Parent then
				return
			end
			pole.CFrame = base * CFrame.new(0, H / 2, 0)
			local top = base * CFrame.new(0, H, 0)
			for i = 1, N do
				panels[i].CFrame = top * CFrame.Angles(0, i * math.pi * 2 / N, 0) * CFrame.Angles(math.rad(tilt), 0, 0) * CFrame.new(0, 0, LEN / 2)
			end
		end
		S.say(u.model, "TIENI!", c1, 0.6)
		S.warn(plant, 3.5, 0.8, c)
		local from = G.pos(u) + UP * 3
		local to = plant + UP * 0.2
		local stand = S.face(plant - UP * 0.6, d) * CFrame.Angles(math.rad(-12), 0, 0)
		S.anim(0.6, function(a)
			local p = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
			local vel = (to - from) + UP * (5 * 4 * (1 - 2 * a))
			draw(CFrame.lookAt(p, p + vel) * CFrame.Angles(math.pi / 2, 0, 0))
		end, function()
			draw(stand)
		end)
		S.seq({
			{ 0.8, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("label", plant + UP * 5, { tx = "STOC!", c = c1 })
				S.fx("thud", { pos = plant, r = 2 })
				S.hit(u, plant, 3.5, 6 * k, { knock = 8, fx = item.fx, bag = rec })
			end },
			-- si apre: l'ombra a terra e' l'avviso della folata
			{ 1, function()
				S.say(plant + UP * 7, "FLOP!", c2, 0.6)
				S.warn(plant, 6, 1, c)
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 12, 12), cf = CFrame.new(plant + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(20, 20, 30), transp = 0.55, life = 1.2 })
				S.anim(0.3, function(a)
					tilt = 80 - 62 * S.ease.back(a)
					draw(stand)
				end)
			end },
			{ 1.45, function()
				S.say(plant + UP * 8, "FIUUU!", c, 0.7)
				S.fx("vortex", { pos = plant, r = 6, c = c, time = 0.8 })
				S.anim(0.4, function(a)
					tilt = 18 - 63 * a
					draw(stand * CFrame.Angles(math.sin(a * 30) * 0.08, 0, 0))
				end)
			end },
			-- si strappa e vola via come un aquilone
			{ 2, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("label", plant + UP * 7, { tx = "VOLA VIA!", c = c })
				S.hit(u, plant, 6, 8 * k, { knock = 12, up = 50, fx = item.fx, bag = rec })
				local goal = plant + UP * 22 + d * 10
				S.anim(1.2, function(a)
					local p = plant:Lerp(goal, S.ease.out(a))
					draw(CFrame.new(p) * CFrame.Angles(0, a * 14, 0) * CFrame.Angles(0.5, 0, 0))
				end, function()
					S.fade(pole, 0.4)
					for i = 1, N do
						S.fade(panels[i], 0.4)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			S.seq({ { 0.2, function()
				launch(rec, dir)
			end } })
		end,
	}
end
