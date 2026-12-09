-- FAME (stella R, force): hai una fame da lupi e risucchi i nemici verso di te, come sempre. Al primo colpo
-- e poi ogni tre, davanti a te si gonfia una SCODELLA VUOTA che si gira verso il nemico come un megafono:
-- "TOC TOC... VUOTA!". Allora ci gridi dentro "HO FAAAME!" e l'urlo esce in quattro cubi con le lettere
-- F, A, M, E che saltellano fino al nemico, ognuno sul suo cerchio. Poi si mettono in fila sopra di lui a
-- scrivere FAME... e gli cascano addosso tutti insieme: "TUMP!". L'eco dalla scodella: "...AME... ME...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(245, 240, 225)
	local LETTERS = { "F", "A", "M", "E" }
	local COLS = { Color3.fromRGB(255, 110, 80), Color3.fromRGB(255, 200, 50), Color3.fromRGB(90, 190, 255), Color3.fromRGB(130, 220, 100) }

	local function shout(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.fameT = G.now() + 3.4
		local k = S.mul(item)
		local cB = item.colors[1] or CREAM
		local c = G.fxColor(item.fx, item.colors[2] or COLS[1])
		local L = 3.3
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 3.6, 3.6), color = cB, life = L })
		local inner = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.8, 2.8), color = Color3.fromRGB(120, 90, 70), life = L })
		local cubes = {}
		for i = 1, 4 do
			cubes[i] = S.part({ size = Vector3.new(1.8, 1.8, 1.8), color = COLS[i], transp = 1, life = L })
		end
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local d = S.dir(u, ps.aim)
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 16))
			d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local B = G.pos(u) + d * 3 + UP * 1
			local tilt = { a = 0 }
			S.loop(function()
				if not bowl.Parent then
					return false
				end
				local cf = CFrame.lookAt(B, B + d) * CFrame.Angles(-tilt.a, 0, 0)
				bowl.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				inner.CFrame = cf * CFrame.new(0, 0, -0.7) * CFrame.Angles(0, math.pi / 2, 0)
				return true
			end, L)
			S.say(B + UP * 2, "TOC TOC... VUOTA!", cB, 0.7)
			S.anim(0.35, function(a)
				tilt.a = -math.pi / 2 * (1 - a)
			end)
			-- i quattro cubi saltellano in fila verso il nemico, uno dopo l'altro
			local side = Vector3.new(-d.Z, 0, d.X)
			for i = 1, 4 do
				G.after(0.45 + (i - 1) * 0.22, function()
					-- ogni cubo prende la mira dove sta il nemico adesso (risucchiato verso di te)
					local now = S.enemy(u, 50)
					local land = S.ground(now and G.pos(now) or P) + side * (i - 2.5) * 0.8
					if i == 1 then
						S.say(u.model, "HO FAAAME!", c, 0.9)
						S.show("ring", B, { c = cB, r = 3 })
					end
					cubes[i].Transparency = 0
					S.say(cubes[i], LETTERS[i], COLS[i], 1.6)
					S.warn(land, 2.6, 0.6, COLS[i])
					S.fly(cubes[i], B, land + UP * 0.9, 0.6, 5, function()
						if u.alive then
							S.hit(u, land, 2.6, 3 * k, { knock = 5, fx = item.fx, bag = w })
							S.show("smoke", land, { c = COLS[i], n = 2 })
						end
					end, 1)
				end, "fame")
			end
			S.seq({
				{ 1.8, function()
					local now = S.enemy(u, 50)
					P = S.ground(now and G.pos(now) or P)
					S.show("label", P + UP * 9, { tx = "F A M E", c = c, size = 1.2 })
					S.warn(P, 4, 0.75, c)
					for i = 1, 4 do
						local from = S.cf(cubes[i]).Position
						S.fly(cubes[i], from, P + side * (i - 2.5) * 1.9 + UP * 8, 0.35, 1)
					end
				end },
				{ 2.25, function()
					for i = 1, 4 do
						local from = S.cf(cubes[i]).Position
						S.fly(cubes[i], from, P + side * (i - 2.5) * 0.6 + UP * 1, 0.3, 0)
					end
				end },
				{ 2.55, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TUMP!", c = c, size = 1.4 })
					S.shake(P, 0.4)
					S.hit(u, P, 4, 9 * k, { knock = 18, up = 8, stun = 0.4, fx = item.fx, bag = w })
					S.say(B + UP * 2, "...AME... ME...", cB, 0.8)
				end },
				{ 2.9, function()
					for i = 1, 4 do
						S.fade(cubes[i], 0.3)
					end
					S.fade(bowl, 0.3)
					S.fade(inner, 0.3)
				end },
			})
		end, "fame")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.fameT or 0) then
				return
			end
			shout(ps, item, w)
		end,
	}
end
