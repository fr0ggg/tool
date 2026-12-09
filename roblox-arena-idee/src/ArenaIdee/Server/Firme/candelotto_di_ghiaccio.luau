-- CANDELOTTO DI GHIACCIO (stella M, throw): il candelotto staccato dal tetto e piantato nel nemico resta. In
-- piu' sopra il nemico compare un pezzo di TETTO con la grondaia piena di candelotti appesi. Arriva un
-- uccellino, "CIP!", si posa sulla grondaia e saltella da un capo all'altro: a ogni saltello il candelotto
-- sotto di lui trema e cade (prima il cerchietto a terra). Poi l'uccellino vola via, "CIP CIP!", e il
-- candelottone in mezzo scricchiola, "CRIIIC...", e cade dritto sul nemico: "STALATTITONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local ROOF = Color3.fromRGB(180, 70, 50)
	local METAL = Color3.fromRGB(150, 155, 165)
	local BIRD = Color3.fromRGB(120, 80, 50)
	local BREAST = Color3.fromRGB(240, 110, 60)
	local XS = { -3.2, -1.6, 1.6, 3.2 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or ICE)
			G.after(0.2, function()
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
				local Y = 10
				local L = 3.3
				local axis = CFrame.lookAt(P + UP * Y, P + UP * Y + side)
				S.part({ size = Vector3.new(3, 0.4, 9.5), cf = axis * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, 0.5) * CFrame.new(1.2, 0, 0), color = ROOF, mat = "Slate", life = L })
				local gutter = S.part({ size = Vector3.new(0.9, 0.6, 9.5), cf = axis, color = METAL, mat = "Metal", life = L })
				local ice = {}
				for i = 1, 4 do
					local g = P + side * XS[i]
					ice[i] = S.part({ size = Vector3.new(0.5, 2.2, 0.5), cf = CFrame.new(g + UP * (Y - 1.4)), color = c, mat = "Ice", transp = 0.2, life = L })
				end
				local big = S.part({ size = Vector3.new(1.1, 3.6, 1.1), cf = CFrame.new(P + UP * (Y - 2.1)), color = c, mat = "Ice", transp = 0.15, life = L })
				local bird = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = BIRD, life = L })
				local belly = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = BREAST, life = L })
				local st = { pos = P + UP * (Y + 6) + side * 12, shake = 0, done = false }
				S.loop(function(dt, t)
					if st.done or not bird.Parent then
						return false
					end
					bird.CFrame = CFrame.new(st.pos)
					belly.CFrame = CFrame.new(st.pos - d * 0.3 - UP * 0.1)
					if big.Parent and st.shake > 0 then
						big.CFrame = CFrame.new(P + UP * (Y - 2.1)) * CFrame.Angles(math.sin(t * 50) * 0.08 * st.shake, 0, math.cos(t * 45) * 0.08 * st.shake)
					end
					return true
				end, L)
				S.fx("build", { c = ROOF, pos = P + UP * Y, r = 3 })
				local p0 = st.pos
				local land = P + UP * (Y + 0.7) + side * 4.4
				S.anim(0.45, function(a)
					st.pos = p0:Lerp(land, a) + UP * math.sin(a * math.pi) * 1.5
				end, function()
					S.say(bird, "CIP!", BREAST, 0.5)
				end)
				-- saltelli lungo la grondaia: ogni saltello fa cadere il candelotto sotto
				for i = 4, 1, -1 do
					local j = 5 - i
					local g = S.ground(P + side * XS[i])
					G.after(0.25 + j * 0.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.pos
						local to = P + UP * (Y + 0.7) + side * XS[i]
						S.anim(0.18, function(a)
							st.pos = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 0.8
						end)
						S.warn(g, 2.4, 0.6, c)
					end, "candelotto saltello")
					G.after(0.85 + j * 0.25, function()
						if not (S.alive(rec) and u.alive and ice[i].Parent) then
							return
						end
						S.fly(ice[i], ice[i].Position, g + UP * 1.1, 0.18, 0)
						G.after(0.18, function()
							S.show("props", g + UP * 0.5, { c = c, n = 4, mode = "wedge", size = 0.3 })
							S.hit(u, g, 2.4, 3 * k, { knock = 4, slow = 1, fx = item.fx, bag = rec })
							S.fade(ice[i], 0.25)
						end, "candelotto tonk")
					end, "candelotto giu")
				end
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local from = st.pos
					S.say(bird, "CIP CIP!", BREAST, 0.5)
					S.anim(0.5, function(a)
						st.pos = from:Lerp(from + UP * 8 - side * 14, a)
					end)
					st.shake = 1
					S.say(P + UP * (Y - 4.5), "CRIIIC...", c, 0.6)
					S.warn(P, 3.6, 0.65, c)
				end, "candelotto crepa")
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive and big.Parent) then
						return
					end
					st.shake = 0
					st.done = true
					S.fly(big, big.Position, P + UP * 1.8, 0.15, 0)
					G.after(0.15, function()
						S.show("label", P + UP * 7, { tx = "STALATTITONE!", c = c, size = 1.3 })
						S.fx("spikes", { c = c, pos = P, r = 3.5 })
						S.shake(P, 0.6)
						S.hit(u, P, 3.6, 9 * k, { knock = 10, freeze = 1, fx = item.fx, bag = rec })
						S.fade(big, 0.4)
						S.fade(bird, 0.2)
						S.fade(belly, 0.2)
						S.fade(gutter, 0.4)
					end, "candelotto botto")
				end, "candelotto grande")
			end, "candelotto di ghiaccio")
		end,
	}
end
