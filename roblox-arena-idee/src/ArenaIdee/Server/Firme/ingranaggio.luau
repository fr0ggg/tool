-- INGRANAGGIO (stella L, throw): la ruota dentata parte rotolando come sempre. In piu' ai due lati del
-- nemico spuntano due INGRANAGGI giganti in piedi: per terra si accende la rotaia che li unisce (l'avviso)
-- e "CLIC... CLIC...", i due ingranaggi rotolano uno verso l'altro girando al contrario. Quando si
-- incastrano proprio sopra di lui, "CRIC-CRAC!", i denti lo pizzicano e lo sputano in aria stordito.
-- Poi i due ingranaggi cadono di piatto, "CLONK!", e spariscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local DARK = Color3.fromRGB(70, 72, 80)
	local OIL = Color3.fromRGB(255, 190, 60)
	local TEETH = 8

	local function makeGear(col, col2, R)
		local g = { teeth = {} }
		g.disc = S.part({ shape = "Cylinder", size = Vector3.new(0.9, R * 2, R * 2), color = col, mat = "Metal", life = 3.4 })
		g.hub = S.part({ shape = "Cylinder", size = Vector3.new(1.1, R * 0.7, R * 0.7), color = col2, mat = "Metal", life = 3.4 })
		for j = 1, TEETH do
			g.teeth[j] = S.part({ size = Vector3.new(0.9, 1, 1.1), color = col, mat = "Metal", life = 3.4 })
		end
		return g
	end

	local function placeGear(g, base, ang, R)
		local cf = base * CFrame.Angles(ang, 0, 0)
		g.disc.CFrame = cf
		g.hub.CFrame = cf
		for j = 1, TEETH do
			g.teeth[j].CFrame = cf * CFrame.Angles(j * math.pi * 2 / TEETH, 0, 0) * CFrame.new(0, R + 0.35, 0)
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local R = 2.4 * math.clamp(item.size or 1, 0.8, 1.4)
			local c1 = item.colors[1] or STEEL
			local c2 = item.colors[2] or DARK
			local c = G.fxColor(item.fx, OIL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local FAR, NEAR = 12, R + 0.1
				S.part({ size = Vector3.new(1.2, 0.06, FAR * 2 + 2), color = c, neon = true, transp = 0.55, life = 1.4, cf = S.face(P + UP * 0.06, side) })
				S.warn(P, 3.2, 1.1, c)
				local gears = { makeGear(c1, c2, R), makeGear(c2, c1, R) }
				local st = { x = FAR, flat = 0 }
				local function baseOf(i)
					local s = (i == 1) and 1 or -1
					local C = P + side * (s * st.x) + UP * (0.5 + (R - 0.15) * math.cos(st.flat))
					return CFrame.fromMatrix(C, d, UP) * CFrame.Angles(0, 0, s * st.flat)
				end
				S.loop(function()
					if not gears[1].disc.Parent then
						return false
					end
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						placeGear(gears[i], baseOf(i), s * st.x / R + ((i == 2) and math.pi / TEETH or 0), R)
					end
					return S.alive(rec)
				end, 3.4)
				S.say(P + side * FAR + UP * 6, "CLIC... CLIC...", c1, 0.8)
				local seen = {}
				local last = { P + side * FAR, P - side * FAR }
				S.seq({
					{ 0.4, function()
						S.anim(0.75, function(a)
							st.x = FAR + (NEAR - FAR) * a * a
							if not (u.alive and S.alive(rec)) then
								return
							end
							for i = 1, 2 do
								local s = (i == 1) and 1 or -1
								local now = P + side * (s * st.x)
								S.sweep(u, last[i], now, R * 0.8, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
								last[i] = now
							end
						end)
					end },
					{ 1.15, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CRIC-CRAC!", c = c, size = 1.3 })
						S.show("props", P + UP * 2, { c = c2, c2 = c, n = 8, mode = "cube", size = 0.4 })
						S.shake(P, 0.4)
						S.hit(u, P, 3.2, 9 * k, { knock = 8, up = 26, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.6, function()
						S.anim(0.35, function(a)
							st.flat = (math.pi / 2) * a * a
						end, function()
							S.show("label", P + UP * 4, { tx = "CLONK!", c = c1, size = 0.9 })
							S.fx("thud", { pos = P, r = 5 })
						end)
					end },
					{ 2.3, function()
						for i = 1, 2 do
							S.fade(gears[i].disc, 0.5)
							S.fade(gears[i].hub, 0.5)
							for j = 1, TEETH do
								S.fade(gears[i].teeth[j], 0.5)
							end
						end
					end },
				})
			end, "ingranaggio")
		end,
	}
end
