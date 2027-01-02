-- FRISBEE (stella D, lancio): lanci il disco che parte curvando e, arrivato sul nemico, gli gira
-- intorno due volte come un satellite (un anello a terra segna il giro: chi ci sta dentro si prende
-- un colpo di taglio a ogni giro, "ZING!"). Poi il disco sale in alto e resta li' a ruotare...
-- e da dietro di te sbuca un cane che corre, salta altissimo ("WOOF!") e lo acchiappa al volo,
-- ricadendo proprio sul nemico (cerchio d'avviso). Il cane sparisce scodinzolando col disco in bocca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local DOG = Color3.fromRGB(200, 150, 90)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RED)
			local D = 2.4 * math.clamp(item.size or 1, 0.8, 1.6)
			dir = dir or S.dir(u)
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, D, D), color = c, life = 6.5 })
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.35, D * 0.6, D * 0.6), color = item.colors[2] or Color3.new(1, 1, 1), life = 6.5 })
			local function put(p, spin)
				disc.CFrame = CFrame.new(p) * CFrame.Angles(0, spin, 0) * FLAT
				rim.CFrame = disc.CFrame
			end
			S.seq({ { 0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local center = e and S.ground(G.pos(e)) or S.front(u, 14)
				local from = G.pos(u) + UP * 1.5
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local R = 5
				S.warn(center, R + 1, 2.3, c)
				S.say(u.model, "VAI DISCO!", c, 0.7)
				local seen = {}
				local last = from
				-- andata curva (0.7 s) e due giri intorno al nemico (1.6 s)
				S.anim(2.3, function(a)
					if not (disc.Parent and u.alive) then
						return
					end
					local p
					if a < 0.3 then
						local b = a / 0.3
						local goal = center + UP * 2 + side * R
						p = from:Lerp(goal, b) + side * math.sin(b * math.pi) * 5
					else
						local b = (a - 0.3) / 0.7
						local ang = b * math.pi * 4
						p = center + UP * 2 + (side * math.cos(ang) + dir * math.sin(ang)) * R
						local lap = (b < 0.5) and 1 or 2
						seen[lap] = seen[lap] or {}
						local hits = S.sweep(u, last, p, 1.6, 6 * k, { knock = 18, fx = item.fx, bag = rec }, seen[lap])
						if #hits > 0 then
							S.show("label", p + UP * 2, { tx = "ZING!", c = c })
						end
					end
					put(p, a * 40)
					last = p
				end, function()
					if not (S.alive(rec) and disc.Parent) then
						return
					end
					-- il disco sale e aspetta; il cane arriva da dietro
					local top = center + UP * 9
					S.fly(disc, disc.Position, top, 0.5, 0)
					S.warn(center, 4, 1.4, DOG)
					local dog = S.prop("quad", "dog", { DOG, Color3.fromRGB(250, 240, 220) }, 3)
					S.remove(dog, 3)
					local start = S.ground(G.pos(u) - dir * 4)
					S.place(dog, S.face(start, dir))
					S.say(dog, "WOOF!", DOG, 1)
					S.anim(0.6, function(a)
						if dog.Parent then
							S.place(dog, S.face(start:Lerp(center - dir * 6, a) + UP * math.abs(math.sin(a * 12)) * 0.6, dir))
						end
						if rim.Parent then
							put(disc.Position, a * 30)
						end
					end, function()
						if not dog.Parent then
							return
						end
						S.fly(dog, S.cf(dog).Position, center, 0.8, 11, function()
							S.remove(disc)
							S.remove(rim)
							if not (u.alive and S.alive(rec)) then
								return
							end
							S.show("label", center + UP * 4, { tx = "PRESO!", c = DOG, size = 1.2 })
							S.fx("thud", { pos = center, r = 4 })
							S.hit(u, center, 4, 7 * k, { knock = 40, up = 20, fx = item.fx, bag = rec })
							S.show("confetti", center + UP * 2, { c = c, c2 = DOG, n = 12 })
							S.fade(dog, 0.8)
						end)
						-- a meta' salto prende il disco in bocca
						S.seq({ { 0.4, function()
							if disc.Parent and dog.Parent then
								S.anim(0.4, function()
									if disc.Parent and dog.Parent then
										put(S.cf(dog).Position + dir * 1.6 + UP * 2, 0)
									end
								end)
							end
						end } })
					end)
				end)
			end } })
		end,
	}
end
