-- CAMION RIBALTABILE (stella H, colpo): accanto a te arriva il camion col cassone verso il nemico.
-- "CARICO SPECIALE!": il cassone si alza e invece della solita ghiaia ne rotola fuori UN SOLO masso
-- gigante, che vola ad arco sul cerchio acceso sotto il nemico: "SBADABUM!". Il masso si spacca in
-- quattro pezzi che rotolano via a croce (le quattro corsie si accendono prima), travolgendo chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(125, 115, 105)
	local SAND = Color3.fromRGB(200, 170, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 200, 30))
			local rc = item.colors[3] or ROCK
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local d = dir
			local side = Vector3.new(-d.Z, 0, d.X)
			local T = S.ground(G.pos(u) + side * 6)
			local truck = S.model(item, { height = 6 * sz })
			S.place(truck, S.face(T, -d))
			S.remove(truck, 4.2)
			S.grow(truck, 0.3, 1, 0.25)
			local H = S.height(truck)
			local bed = S.lid(truck, { size = Vector3.new(4 * sz, 0.5, 5 * sz), pos = Vector3.new(0, H * 0.62, H * 0.3),
				hinge = Vector3.new(0, 0, 2.5 * sz), color = item.colors[1] or c, mat = "DiamondPlate" })
			S.remove(bed.part, 4.2)
			local boulder = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4) * sz, color = rc, mat = "Slate", life = 2.2 })
			local onBed = true
			S.loop(function()
				if not (onBed and boulder.Parent and bed.part.Parent) then
					return false
				end
				boulder.CFrame = bed.part.CFrame * CFrame.new(0, 2.2 * sz, 0)
				return true
			end, 2)
			S.say(truck, "CARICO SPECIALE!", c, 0.8)
			local P
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + d * 16))
					S.warn(P, 5 * sz, 1.55, c)
					S.show("spot", P, { c = c, r = 4, dur = 1.4 })
				end },
				{ 0.55, function()
					bed:open(0.5, 55)
					S.show("smoke", G.pos(u) + side * 6, { c = SAND, n = 6 })
				end },
				{ 0.95, function()
					if not (P and boulder.Parent) then
						return
					end
					onBed = false
					local from = boulder.Position
					S.fly(boulder, from, P + UP * 2 * sz, 0.8, 12, nil, 2)
					S.say(boulder, "OOOH...", rc, 0.6)
				end },
				{ 1.2, function()
					if not P then
						return
					end
					-- le quattro corsie dove rotoleranno i pezzi
					for i = 0, 3 do
						local a = CFrame.Angles(0, i * math.pi / 2, 0):VectorToWorldSpace(d)
						S.warn(S.ground(P + a * 6 * sz), 2.5, 1.2, rc)
					end
				end },
				{ 1.75, function()
					if not (u.alive and S.alive(rec) and P) then
						return
					end
					S.fx("crater", { pos = P, r = 4 * sz })
					S.fx("quake", { pos = P, r = 8 * sz })
					S.show("label", P + UP * 7, { tx = "SBADABUM!", c = c, size = 1.2 })
					S.hit(u, P, 5 * sz, 10 * k, { knock = 14, up = 14, stun = 0.5, fx = item.fx, bag = rec })
					if boulder.Parent then
						boulder:Destroy()
					end
					local seen = {}
					for i = 0, 3 do
						local a = CFrame.Angles(0, i * math.pi / 2, 0):VectorToWorldSpace(d)
						local chunk = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * sz, color = rc, mat = "Slate", life = 1.6 })
						local s0 = P + a * 1.5 + UP * 1.1 * sz
						local prev = s0
						S.anim(0.75, function(x)
							if not (chunk.Parent and u.alive) then
								return
							end
							local p = s0 + a * (9 * sz * S.ease.out(x)) + UP * math.abs(math.sin(x * 9)) * 0.8
							chunk.CFrame = CFrame.lookAt(p, p + a) * CFrame.Angles(-x * 12, 0, 0)
							S.sweep(u, prev, p, 1.6 * sz, 4 * k, { knock = 22, fx = item.fx, bag = rec }, seen)
							prev = p
						end, function()
							S.fade(chunk, 0.3)
						end)
					end
				end },
				{ 2.4, function()
					bed:close(0.4)
					S.say(truck, "CONSEGNATO!", c, 0.6)
				end },
				{ 3.3, function()
					if truck.Parent then
						S.fx("poof", { pos = T + UP * 2, r = 4, c = SAND })
						truck:Destroy()
					end
				end },
			})
		end,
	}
end
