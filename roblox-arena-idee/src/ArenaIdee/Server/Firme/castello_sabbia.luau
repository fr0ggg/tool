-- CASTELLO DI SABBIA (stella D): lanci un secchiello sul nemico (cerchio color sabbia = avviso). Il secchiello
-- atterra a testa in giu', si alza e "TADA'!" sotto c'e' un castello di sabbia che cresce in un attimo, col
-- fossato pieno d'acqua: chi c'era dentro inciampa nel fossato e resta rallentato. Poi dal lato arriva
-- un'onda (corsia d'avviso), travolge il castello, che si sbriciola, e trascina via chi c'e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 200, 140)
	local WATER = Color3.fromRGB(70, 160, 230)
	local FOAM = Color3.fromRGB(240, 250, 255)
	local TOY = Color3.fromRGB(255, 90, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local sand = cols[1] or SAND
			local c = G.fxColor(item.fx, sand)
			local r = 5 * math.clamp(item.size or 1, 0.8, 1.5)
			dir = dir or S.dir(u)
			local land, castle, moat
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u and u.alive) then
						return
					end
					local t = S.enemy(u, 50)
					land = S.ground(t and G.pos(t) or (spot + dir * 10))
					S.warn(land, r, 0.9, c)
					local bucket = S.prop("container", "bucket", { TOY, Color3.fromRGB(255, 220, 60) }, 1.6)
					S.remove(bucket, 2)
					local from = G.pos(u) + UP * 2
					S.fly(bucket, from, land + UP * 1, 0.8, 6, function()
						if bucket.Parent then
							S.place(bucket, CFrame.new(land + UP * 1) * CFrame.Angles(math.pi, 0, 0))
							S.anim(0.4, function(a)
								if bucket.Parent then
									S.place(bucket, CFrame.new(land + UP * (1 + a * 5)) * CFrame.Angles(math.pi, 0, a * 1.5))
								end
							end, function()
								S.fade(bucket, 0.3)
							end)
						end
					end, 1)
				end },
				{ 1.15, function()
					if not (S.alive(rec) and u.alive and land) then
						return
					end
					-- il castello cresce, col fossato
					moat = S.part({ shape = "Cylinder", size = Vector3.new(0.15, r * 2, r * 2), cf = CFrame.new(land + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = WATER, transp = 0.35, life = 4 })
					castle = S.model(item, { height = 4.5 })
					S.place(castle, S.face(land, dir))
					S.remove(castle, 4)
					S.grow(castle, 0.15, 1, 0.5)
					S.fx("build", { pos = land, r = r, c = sand })
					S.say(land + UP * 6, "TADA'!", sand, 0.8)
					local n, list = S.hit(u, land, r, 4 * k, { knock = 8, slow = 2, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.show("label", list[i].u, { tx = "NEL FOSSATO!", c = WATER })
					end
				end },
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and land) then
						return
					end
					-- l'onda arriva di lato: corsia d'avviso
					local side = Vector3.new(-dir.Z, 0, dir.X)
					local a0 = S.ground(land - side * 14)
					local a1 = S.ground(land + side * 14)
					for i = 0, 4 do
						S.warn(S.ground(a0:Lerp(a1, i / 4)), 3.2, 0.7, WATER)
					end
					S.say(a0 + UP * 5, "ARRIVA L'ONDA!", WATER, 1)
					local wall = S.part({ size = Vector3.new(2.2, 4, r * 2.4), color = WATER, transp = 0.3, life = 2 })
					local foam = S.part({ size = Vector3.new(2.6, 0.8, r * 2.4), color = FOAM, life = 2 })
					local face = CFrame.lookAt(Vector3.new(), side)
					local function put(p, h)
						if wall.Parent then
							wall.CFrame = CFrame.new(p + UP * (2 * h)) * face
							wall.Size = Vector3.new(2.2, 4 * h, r * 2.4)
						end
						if foam.Parent then
							foam.CFrame = CFrame.new(p + UP * (4 * h + 0.2)) * face
						end
					end
					put(a0, 0.2)
					S.anim(0.7, function(a)
						put(a0, 0.2 + a * 0.8)
					end, function()
						if not (S.alive(rec) and u.alive) then
							S.remove(wall)
							S.remove(foam)
							return
						end
						local seen = {}
						local prev = a0
						local crumbled = false
						S.anim(0.7, function(a)
							local p = a0:Lerp(a1, a)
							put(p, 1)
							local got = S.sweep(u, prev + UP, p + UP, r * 1.2, 10 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
							for i = 1, #got do
								G.knock(got[i], side * 70 + UP * 20)
								S.show("label", got[i], { tx = "SPLOSH!", c = WATER })
							end
							prev = p
							if a > 0.45 and not crumbled then
								crumbled = true
								S.fx("poof", { pos = land + UP * 2, r = 4, c = sand })
								S.show("props", land + UP * 2, { c = sand, n = 8, mode = "cube" })
								if castle and castle.Parent then
									S.fade(castle, 0.3)
								end
							end
						end, function()
							S.fade(wall, 0.3)
							S.fade(foam, 0.3)
							if moat and moat.Parent then
								S.fade(moat, 0.4)
							end
						end)
					end)
				end },
			})
		end,
	}
end
