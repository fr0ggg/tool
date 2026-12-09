-- TAVOLO DA PICNIC (stella J, build): il tavolo che fa recuperare vita resta. In piu' accanto al nemico
-- cade un secondo tavolo da picnic col PIATTO GIREVOLE in mezzo, carico di piatti. "CHI VUOLE?": il
-- piatto comincia a girare, "GIRA... GIRA...", sempre piu' veloce, e lancia i piatti uno dopo l'altro sul
-- nemico (ognuno col suo cerchio): "SERVITO!". Alla fine si stacca anche il piatto girevole e gli vola
-- addosso come un frisbee: "E PER DOLCE...!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local FOODS = { Color3.fromRGB(230, 60, 50), Color3.fromRGB(250, 200, 80), Color3.fromRGB(120, 190, 80) }
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local c = G.fxColor(item.fx, Color3.fromRGB(220, 50, 50))
			local L = 3.7
			local top = S.part({ size = Vector3.new(4, 0.4, 7), color = cW, mat = "Wood", life = L })
			local legA = S.part({ size = Vector3.new(3.4, 2.6, 0.4), color = cW, mat = "Wood", life = L })
			local legB = S.part({ size = Vector3.new(3.4, 2.6, 0.4), color = cW, mat = "Wood", life = L })
			local tray = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.6, 3.6), color = item.colors[2] or Color3.fromRGB(200, 160, 110), mat = "Wood", life = L })
			local dishes = {}
			for i = 1, 3 do
				dishes[i] = {
					plate = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.3, 1.3), color = WHITE, life = L }),
					food = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.5, 0.8), color = FOODS[i], life = L }),
					gone = false,
				}
			end
			-- M: centro del tavolo (nil finche' non sa dov'e' il nemico); y: caduta; ang/spd: rotazione del vassoio
			local st = { M = nil, d = dir, y = 10, ang = 0, spd = 0, trayGone = false }
			S.loop(function(dt)
				if not top.Parent then
					return false
				end
				if not st.M then
					return true
				end
				st.ang = st.ang + st.spd * dt
				local tcf = S.face(st.M + UP * (2.8 + st.y), st.d)
				top.CFrame = tcf
				legA.CFrame = tcf * CFrame.new(0, -1.5, -2.6)
				legB.CFrame = tcf * CFrame.new(0, -1.5, 2.6)
				local rc = tcf * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, st.ang, 0)
				if not st.trayGone then
					tray.CFrame = rc * FLAT
				end
				for i = 1, 3 do
					local dd = dishes[i]
					if not dd.gone then
						local a = i / 3 * math.pi * 2
						local pc = rc * CFrame.new(math.cos(a) * 1.2, 0.25, math.sin(a) * 1.2)
						dd.plate.CFrame = pc * FLAT
						dd.food.CFrame = pc * CFrame.new(0, 0.3, 0)
					end
				end
				return true
			end, L)
			local P
			-- un piatto vola dal vassoio al nemico (cerchio prima)
			local function serve(i, t0)
				S.seq({
					{ t0, function()
						if not (P and S.alive(rec)) then
							return
						end
						S.warn(P, 3, 0.6, c)
					end },
					{ t0 + 0.25, function()
						local dd = dishes[i]
						if not (P and S.alive(rec)) then
							return
						end
						dd.gone = true
						S.fly(dd.plate, dd.plate.Position, P + UP * 1.5, 0.35, 2, function()
							S.fade(dd.plate, 0.3)
						end)
						S.fly(dd.food, dd.food.Position, P + UP * 1.8, 0.35, 2.5, function()
							S.fade(dd.food, 0.3)
						end)
					end },
					{ t0 + 0.6, function()
						if not (P and S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 5, "SERVITO!", FOODS[i], 0.4)
						S.show("props", P + UP * 1.5, { mode = "ball", c = FOODS[i], c2 = WHITE, n = 6, size = 0.4 })
						S.hit(u, P, 3, 3 * k, { knock = 10, fx = item.fx, bag = rec })
					end },
				})
			end
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.d = d
					st.M = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 5)
					S.anim(0.35, function(a)
						st.y = 10 * (1 - S.ease.bounce(a))
					end, function()
						S.fx("thud", { pos = st.M, r = 3 })
						S.say(st.M + UP * 5, "CHI VUOLE?", c, 0.6)
					end)
				end },
				{ 0.6, function()
					S.say(st.M and (st.M + UP * 6) or spot, "GIRA... GIRA...", cW, 0.8)
					S.anim(1.6, function(a)
						st.spd = 2 + 16 * a
					end)
				end },
			})
			serve(1, 0.9)
			serve(2, 1.35)
			serve(3, 1.8)
			S.seq({
				{ 2.35, function()
					if not (P and S.alive(rec)) then
						return
					end
					S.warn(P, 3.5, 0.65, c)
					S.say(st.M + UP * 5, "E PER DOLCE...!", c, 0.6)
				end },
				{ 2.6, function()
					if not (P and S.alive(rec)) then
						return
					end
					st.trayGone = true
					local from = tray.Position
					local spin = st.ang
					S.anim(0.4, function(a)
						spin = spin + 0.5
						local p = from:Lerp(P + UP * 1.5, a) + UP * (2 * math.sin(a * math.pi))
						if tray.Parent then
							tray.CFrame = CFrame.new(p) * CFrame.Angles(0, spin, 0) * FLAT
						end
					end)
				end },
				{ 3.0, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "FRISBEE!", c = c, size = 1.2 })
					S.hit(u, P, 3.5, 6 * k, { knock = 18, stun = 0.6, fx = item.fx, bag = rec })
					S.fade(tray, 0.3)
				end },
				{ 3.2, function()
					S.anim(0.4, function(a)
						st.y = -5 * a * a
					end)
				end },
			})
		end,
	}
end
