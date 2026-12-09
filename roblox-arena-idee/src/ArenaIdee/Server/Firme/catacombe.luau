-- CATACOMBE (stella I, summon): oltre ai cinque scheletrini, accanto a te sale da terra l'ingresso di una
-- cripta di pietra con un teschietto sopra la porta. Le due ante si aprono cigolando, "CIIIGOLIO...", e
-- dal buio partono ossa volanti a raffica verso il nemico, ognuna col suo cerchio a terra: "CLONK!".
-- All'ultima raffica la cripta sbadiglia "BUONANOTTE!", le ante sbattono ("SBAM!") e sprofonda giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(95, 90, 100)
	local BONE = Color3.fromRGB(240, 232, 210)
	local BLACK = Color3.fromRGB(15, 10, 20)

	local function bone(at)
		local cf = CFrame.new(at)
		return {
			S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.35, 0.35), color = BONE, life = 3.5, cf = cf }),
			S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = BONE, life = 3.5, cf = cf }),
			S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = BONE, life = 3.5, cf = cf }),
		}
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local first = rec.units[1]
			if not (u and u.alive and first) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, Color3.fromRGB(150, 255, 170))
			local d = G.flatDir(G.pos(u), G.pos(first))
			if d.Magnitude < 0.1 then
				d = S.dir(u)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local C = S.ground(G.pos(u) + d * 3 + side * 6)
			local face = CFrame.lookAt(C, C + d)
			-- la cripta (pezzi relativi al centro della porta)
			local doorway = S.part({ size = Vector3.new(3.2, 4.2, 0.3), color = BLACK, life = 4.4 })
			local parts = {
				{ S.part({ size = Vector3.new(1, 5, 1), color = STONE, mat = "Slate", life = 4.4 }), CFrame.new(-2.1, 2.5, 0) },
				{ S.part({ size = Vector3.new(1, 5, 1), color = STONE, mat = "Slate", life = 4.4 }), CFrame.new(2.1, 2.5, 0) },
				{ S.part({ size = Vector3.new(5.6, 1, 1.4), color = STONE, mat = "Slate", life = 4.4 }), CFrame.new(0, 5.4, 0) },
				{ S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = BONE, life = 4.4 }), CFrame.new(0, 6.3, -0.4) },
				{ S.part({ size = Vector3.new(0.25, 0.25, 0.1), color = BLACK, life = 4.4 }), CFrame.new(-0.22, 6.4, -0.95) },
				{ S.part({ size = Vector3.new(0.25, 0.25, 0.1), color = BLACK, life = 4.4 }), CFrame.new(0.22, 6.4, -0.95) },
				{ doorway, CFrame.new(0, 2.1, 0.2) },
			}
			local function put(dy)
				for i = 1, #parts do
					local p = parts[i][1]
					if p.Parent then
						p.CFrame = face * CFrame.new(0, dy, 0) * parts[i][2]
					end
				end
			end
			put(-6.5)
			S.fx("uproot", { pos = C, r = 3 })
			S.anim(0.5, function(a)
				put(-6.5 * (1 - S.ease.out(a)))
			end)
			-- le due ante (girano di lato)
			local doors = {
				S.lid(doorway, { size = Vector3.new(1.6, 4.2, 0.3), pos = Vector3.new(-0.8, 0, -0.3), hinge = Vector3.new(-0.8, 0, 0), axis = "y", color = STONE }),
				S.lid(doorway, { size = Vector3.new(1.6, 4.2, 0.3), pos = Vector3.new(0.8, 0, -0.3), hinge = Vector3.new(0.8, 0, 0), axis = "y", color = STONE }),
			}
			G.after(0.6, function()
				doors[1]:open(0.5, -100)
				doors[2]:open(0.5, 100)
				S.say(C + UP * 8, "CIIIGOLIO...", BONE, 0.9)
			end, "catacombe")
			-- tre raffiche di ossa
			local mouth = C + UP * 2 + d * 0.6
			for v = 1, 3 do
				G.after(0.9 + (v - 1) * 0.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					if not e then
						return
					end
					local P = S.ground(G.pos(e))
					for j = 1, 2 do
						local Q = (j == 1) and P or S.ground(P + Vector3.new(math.random() * 5 - 2.5, 0, math.random() * 5 - 2.5))
						S.warn(Q, 2.6, 0.65, c)
						local b = bone(mouth)
						local start = mouth
						S.anim(0.65, function(a)
							local p = start:Lerp(Q + UP, a) + UP * (7 * 4 * a * (1 - a))
							local cf = CFrame.new(p) * CFrame.Angles(a * 12, a * 5, 0)
							if b[1].Parent then
								b[1].CFrame = cf
								b[2].CFrame = cf * CFrame.new(0.85, 0, 0)
								b[3].CFrame = cf * CFrame.new(-0.85, 0, 0)
							end
						end, function()
							for i = 1, 3 do
								S.fade(b[i], 0.4)
							end
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 3.5, { tx = "CLONK!", c = BONE, size = 0.7 })
							S.hit(u, Q, 2.6, 4 * k, { knock = 10, fx = item.fx, bag = rec })
						end)
					end
				end, "catacombe")
			end
			-- BUONANOTTE: le ante sbattono e la cripta sprofonda
			G.after(2.9, function()
				S.say(C + UP * 8, "BUONANOTTE!", BONE, 0.8)
				doors[1]:close(0.15)
				doors[2]:close(0.15)
				G.after(0.2, function()
					S.show("label", C + UP * 4, { tx = "SBAM!", c = STONE, size = 0.9 })
					S.show("smoke", C, { c = STONE, n = 6, r = 3 })
					S.anim(0.6, function(a)
						put(-6.5 * a)
					end, function()
						for i = 1, #parts do
							S.remove(parts[i][1])
						end
					end)
				end, "catacombe")
			end, "catacombe")
		end,
	}
end
