-- GRANATA GRAVITAZIONALE (stella L, bomb): la granata viola che risucchia tutti e poi scoppia resta. In piu'
-- attorno al nemico si monta una GABBIA a cubo di luce viola con sopra una freccia gigante: e' la gravita'!
-- La freccia si gira di lato, "GIU' E' DI LA'!", la parete si accende... e lui "cade" di traverso contro la
-- parete: "BONK!". Poi la freccia si gira dall'altra parte: "BONK!" sull'altra. Alla fine punta di nuovo in
-- giu', si accende il pavimento: "SPLAF!", e la gabbia si spegne.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(160, 70, 255)
	local LIGHT = Color3.fromRGB(230, 200, 255)
	local HALF = 4.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cV = item.colors[1] or VIOLET
			local c = G.fxColor(item.fx, cV)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local walls = {}
				local normals = { side, -side, d, -d }
				for i = 1, 4 do
					walls[i] = S.part({ size = Vector3.new(HALF * 2, HALF * 2, 0.3), color = cV, neon = true, transp = 0.8, life = L })
				end
				local floor = S.part({ size = Vector3.new(HALF * 2, 0.2, HALF * 2), color = cV, neon = true, transp = 0.85, life = L })
				local shaft = S.part({ size = Vector3.new(0.8, 3, 0.8), color = LIGHT, neon = true, life = L })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(0.8, 1.6, 2.2), color = LIGHT, neon = true, life = L })
				-- grow = la gabbia che si monta, ang = dove punta la freccia (0 = in giu')
				local st = { grow = 0, ang = 0 }
				S.loop(function(dt, t)
					if not floor.Parent then
						return false
					end
					local g = math.max(0.05, st.grow)
					for i = 1, 4 do
						local n = normals[i]
						local p = P + n * HALF * g + UP * HALF * g
						walls[i].Size = Vector3.new(HALF * 2 * g, HALF * 2 * g, 0.3)
						walls[i].CFrame = CFrame.lookAt(p, p + n)
					end
					floor.CFrame = CFrame.lookAt(P + UP * 0.1, P + UP * 0.1 + d)
					local A = P + UP * (HALF * 2 + 3 + math.sin(t * 6) * 0.3)
					-- la freccia gira nel piano verticale che contiene "side"
					local cf = CFrame.fromMatrix(A, side, UP, side:Cross(UP)) * CFrame.Angles(0, 0, st.ang)
					shaft.CFrame = cf * CFrame.new(0, 0.6, 0)
					tip.CFrame = cf * CFrame.new(0, -1.7, 0) * CFrame.Angles(math.pi / 2, 0, 0)
					return true
				end, L)
				S.anim(0.3, function(a)
					st.grow = S.ease.back(a)
				end)
				local function turn(to, t)
					local from = st.ang
					S.anim(t, function(a)
						st.ang = from + (to - from) * S.ease.back(a)
					end)
				end
				local function light(p)
					for i = 1, 4 do
						walls[i].Transparency = 0.8
					end
					floor.Transparency = 0.85
					if p then
						p.Transparency = 0.3
					end
				end
				S.seq({
					{ 0.35, function()
						turn(math.pi / 2, 0.3)
						light(walls[1])
						S.say(P + UP * (HALF * 2 + 6), "GIU' E' DI LA'!", LIGHT, 0.9)
						S.warn(P, HALF, 0.6, c)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + side * HALF + UP * 4, { tx = "BONK!", c = LIGHT, size = 1 })
						S.hit(u, P - side * HALF, HALF * 2, 4 * k, { knock = 28, fx = item.fx, bag = rec })
					end },
					{ 1.15, function()
						turn(-math.pi / 2, 0.35)
						light(walls[2])
						S.warn(P, HALF + 1, 0.6, c)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P - side * HALF + UP * 4, { tx = "BONK!", c = LIGHT, size = 1 })
						S.hit(u, P + side * (HALF + 2), HALF * 2 + 3, 4 * k, { knock = 34, fx = item.fx, bag = rec })
					end },
					{ 1.95, function()
						turn(0, 0.3)
						light(floor)
						S.warn(P, HALF + 1, 0.65, c)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLAF!", c = cV, size = 1.3 })
						S.fx("quake", { pos = P, r = HALF + 1 })
						S.shake(P, 0.6)
						S.hit(u, P, HALF + 1.5, 7 * k, { knock = 4, stun = 0.7, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, 4 do
							S.fade(walls[i], 0.4)
						end
						S.fade(floor, 0.4)
						S.fade(shaft, 0.3)
						S.fade(tip, 0.3)
					end },
				})
			end, "granata gabbia")
		end,
	}
end
