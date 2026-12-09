-- CAMERIERE (stella F, lancio): i piatti volano e rimbalzano come sempre. In piu' accanto a te arriva
-- un vassoio che galleggia con una pila altissima di piatti, e la pila traballa sempre di piu'
-- ("OPS... OPS... OPS!"). Sul nemico si accende il cerchio e la pila crolla verso di lui: i piatti gli
-- piovono addosso uno dopo l'altro, "CRASH!". Per finire per terra si srotola lo scontrino fino ai suoi
-- piedi: "IL CONTO!", e il conto e' salato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLATE = Color3.fromRGB(250, 250, 250)
	local PAPER = Color3.fromRGB(255, 252, 235)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local rim = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(190, 195, 205))
			local cf = u.root.CFrame
			local d = S.dir(u, rec.ps.aim)
			local trayPos = G.pos(u) + cf.RightVector * 3 + UP * 1.5
			local tray = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.2, 3.2), cf = CFrame.new(trayPos) * CFrame.Angles(0, 0, math.pi / 2), color = rim, mat = "Metal", life = 4 })
			local plates = {}
			for i = 1, N do
				plates[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.2, 2.2), color = i % 2 == 0 and rim or PLATE, life = 4 })
			end
			local wob, falling = 0, 0
			S.loop(function(dt, t)
				if not tray.Parent then
					return false
				end
				wob = math.min(1, t / 1.2)
				for i = 1, N - falling do
					local p = plates[i]
					if p.Parent then
						local sway = math.sin(t * (8 + wob * 10)) * wob * i * 0.12
						p.CFrame = CFrame.new(trayPos + UP * (0.25 * i) + d * sway) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(sway * 0.3, 0, 0)
					end
				end
				return falling < N and S.alive(rec)
			end, 4)
			S.say(tray, "OPS...", rim, 0.5)
			S.seq({ { 0.5, function() S.say(tray, "OPS... OPS...", rim, 0.5) end }, { 1.0, function() S.say(tray, "OPS!", rim, 0.4) end } })
			local land
			S.seq({
				{ 0.4, function()
					local t = G.nearestEnemy(u.team, trayPos, 50)
					land = t and S.ground(G.pos(t)) or S.front(u, 14, rec.ps.aim)
					S.warn(land, 4, 1.9, rim)
				end },
			})
			for i = N, 1, -1 do
				S.seq({ { 1.2 + (N - i) * 0.12, function()
					local p = plates[i]
					falling = falling + 1
					if not (land and p.Parent and u.alive and S.alive(rec)) then
						S.remove(p)
						return
					end
					S.fly(p, p.Position, land + UP * 0.6 + Vector3.new(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10), 0.45, 5, function()
						S.remove(p)
						S.show("props", land + UP * 0.5, { c = PLATE, mode = "wedge", n = 4 })
						if i % 2 == 0 then
							S.show("label", land + UP * 4, { tx = "CRASH!", c = rim })
						end
						S.hit(u, land, 4, 2.5 * k, { knock = 8, fx = item.fx, bag = rec })
					end, 3)
				end } })
			end
			S.seq({
				{ 2.3, function()
					S.fade(tray, 0.4)
					if not (land and u.alive and S.alive(rec)) then
						return
					end
					local from = S.ground(G.pos(u))
					local len = (land - from).Magnitude
					local dd = G.flatDir(from, land)
					local paper = S.part({ size = Vector3.new(1.4, 0.1, 0.1), color = PAPER, mat = "Fabric", life = 1.8 })
					S.warn(land, 4.5, 0.6, rim)
					S.anim(0.5, function(a)
						if paper.Parent then
							local l = math.max(0.1, len * a)
							paper.Size = Vector3.new(1.4, 0.1, l)
							paper.CFrame = CFrame.lookAt(from + dd * (l / 2) + UP * 0.1, from + dd * l + UP * 0.1)
						end
					end, function()
						S.fade(paper, 1)
					end)
				end },
				{ 2.9, function()
					if not (land and u.alive and S.alive(rec)) then
						return
					end
					S.show("label", land + UP * 5, { tx = "IL CONTO!", c = PAPER, size = 1.3 })
					S.show("glyphs", land + UP * 2, { tx = "$", c = rim, n = 8, mode = "burst" })
					S.hit(u, land, 4.5, 7 * k, { knock = 45, up = 25, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
