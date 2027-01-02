-- TAKOYAKI (stella P, shoot): le tre polpettine bollenti a parabola restano. Al primo tiro e poi ogni
-- quattro, a meta' strada compare la PIASTRA con le buchette e quattro palline che sfrigolano: "SFRIGOLA...".
-- Uno stecchino gigante le gira una per una, "TIC! TIC! TIC! TIC!", e ogni pallina fa una capriola e
-- diventa dorata. "PRONTE!": lo stecchino le spara come palline da minigolf, una dopo l'altra, dritte sul
-- nemico (il cerchio e' l'avviso). Ognuna scotta un pochino. Alla fine: "UNA PORZIONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(45, 45, 50)
	local RAW = Color3.fromRGB(240, 215, 160)
	local GOLD = Color3.fromRGB(200, 120, 45)
	local WOOD = Color3.fromRGB(190, 150, 100)

	local function griddle(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.takT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 140, 50))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = S.ground(G.pos(u) + (P - G.pos(u)) * 0.45 + side * 3)
		local L = 3.1
		local plate = S.part({ size = Vector3.new(5, 0.6, 5), color = IRON, mat = "Metal", cf = S.face(C + UP * 0.3, d), life = L })
		local pick = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.25, 0.25), color = WOOD, mat = "Wood", life = L })
		local balls = {}
		local offs = { Vector3.new(-1.2, 0, -1.2), Vector3.new(1.2, 0, -1.2), Vector3.new(-1.2, 0, 1.2), Vector3.new(1.2, 0, 1.2) }
		for i = 1, 4 do
			local o = S.face(C, d) * offs[i]
			balls[i] = { p = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = RAW, life = L }), home = o + UP * 0.9, y = 0, rot = 0, free = false }
		end
		local st = { tip = C + UP * 3 - d * 2 }
		S.loop(function(dt, t)
			if not plate.Parent then
				return false
			end
			for i = 1, 4 do
				local b = balls[i]
				if not b.free then
					b.p.CFrame = CFrame.new(b.home + UP * (b.y + math.sin(t * 20 + i) * 0.05)) * CFrame.Angles(b.rot, 0, 0)
				end
			end
			local back = (UP * 0.9 - d * 0.45).Unit
			pick.CFrame = CFrame.lookAt(st.tip + back * 2.5, st.tip) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.fx("build", { c = IRON, pos = C, r = 3 })
		S.say(C + UP * 4, "SFRIGOLA...", cG, 0.6)
		S.show("smoke", C + UP * 1.5, { c = Color3.fromRGB(240, 240, 240), n = 4 })
		for i = 1, 4 do
			local b = balls[i]
			S.seq({
				{ 0.3 + (i - 1) * 0.18, function()
					st.tip = b.home + UP * 0.4
					S.show("label", b.home + UP * 2.5, { tx = "TIC!", c = WOOD, size = 0.5 })
					S.anim(0.16, function(a)
						b.y = 1.2 * math.sin(a * math.pi)
						b.rot = math.pi * a
						b.p.Color = RAW:Lerp(cG, a)
					end)
				end },
				{ 1.15 + (i - 1) * 0.25, function()
					if not (u.alive and plate.Parent) then
						return
					end
					st.tip = b.home - d * 0.8 + UP * 0.3
					b.free = true
					local to = P + side * ((i - 2.5) * 0.6) + UP * 0.8
					S.fly(b.p, b.p.Position, to, 0.45, 6, nil, 2)
				end },
				{ 1.6 + (i - 1) * 0.25, function()
					if not u.alive then
						return
					end
					S.fx("pop", { c = c, pos = P + UP, r = 2 })
					S.hit(u, P, 3.2, 3 * k, { knock = (i == 4) and 10 or 2, fx = item.fx, bag = bag })
					if i == 4 then
						S.show("label", P + UP * 6, { tx = "SCOTTA!", c = c, size = 1.1 })
					end
					S.fade(b.p, 0.3)
				end },
			})
		end
		S.warn(P, 3.2, 2.3, c)
		S.seq({
			{ 1.05, function()
				S.say(C + UP * 4.5, "PRONTE!", cG, 0.5)
			end },
			{ 2.5, function()
				S.say(C + UP * 4, "UNA PORZIONE!", cG, 0.5)
				S.fade(plate, 0.5)
				S.fade(pick, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.takT or 0) then
				return
			end
			griddle(ps, item, w)
		end,
	}
end
