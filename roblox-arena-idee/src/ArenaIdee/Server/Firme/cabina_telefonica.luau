-- CABINA TELEFONICA (stella H, lancio): lanci la cabina che piomba accanto al nemico ("TONF!", cerchio
-- d'avviso dove cade). Poi resta in piedi e squilla, tremando sempre di piu': "DRIIIN! DRIIIN!", e attorno
-- si accende un cerchio grande. Lo sportello si spalanca, la cornetta salta fuori sul suo filo a molla e
-- strilla "CHI PARLA?!": un'onda sonora stordisce chi e' vicino. Infine "TU-TU-TU..." e la cabina sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(205, 35, 35)
	local BLACK = Color3.fromRGB(25, 25, 25)
	local RING = Color3.fromRGB(255, 230, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life, rec.expires = 4, G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, RING)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local H = 6.5 * sz
			local L, d, booth, door
			local st = { wob = 0 }
			local function ok()
				return S.alive(rec) and u.alive and L ~= nil
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					local T = e and G.pos(e) or (G.pos(u) + dir * 18)
					d = G.flatDir(G.pos(u), T)
					L = S.ground(T - d * 1.5)
					S.warn(L, 4, 0.7, RED)
					booth = S.model(item, { height = H })
					S.remove(booth, 3.8)
					S.fly(booth, G.pos(u) + UP * 4, L, 0.7, 9, nil, 1)
				end },
				{ 0.9, function()
					if not (ok() and booth.Parent) then
						return
					end
					S.place(booth, S.face(L, -d))
					S.show("label", L + UP * (H + 1), { tx = "TONF!", c = item.colors[1] or RED, size = 1 })
					S.fx("thud", { pos = L, r = 4 })
					S.hit(u, L, 4, 8 * k, { knock = 30, fx = item.fx, bag = rec })
					door = S.lid(booth, { size = Vector3.new(2.6 * sz, H * 0.8, 0.2), pos = Vector3.new(0, H * 0.45, -1.5 * sz),
						hinge = Vector3.new(-1.3 * sz, 0, 0), axis = "y", color = item.colors[1] or RED })
					-- squilla e trema
					local base = S.face(L, -d)
					S.loop(function(dt, t)
						if not (S.alive(rec) and booth.Parent) then
							return false
						end
						st.wob = math.min(1, t / 1.1)
						S.place(booth, base * CFrame.Angles(0, 0, math.sin(t * 45) * 0.08 * st.wob))
						return t < 1.3
					end, 1.4)
				end },
				{ 1.1, function()
					if ok() then
						S.say(booth, "DRIIIN!", c, 0.5)
						S.show("ring", L + UP * H * 0.7, { c = c, r = 5 })
					end
				end },
				{ 1.4, function()
					if ok() then
						S.warn(L, 9, 0.8, c)
					end
				end },
				{ 1.6, function()
					if ok() then
						S.say(booth, "DRIIIN! DRIIIN!", c, 0.5)
						S.show("ring", L + UP * H * 0.7, { c = c, r = 7 })
					end
				end },
				{ 2.2, function()
					if not (ok() and booth.Parent) then
						return
					end
					if door then
						door:open(0.15, 100)
					end
					local from = L + UP * H * 0.55 - d * 1.5 * sz
					local recv = S.part({ size = Vector3.new(0.6, 0.6, 2), color = BLACK, life = 1.2 })
					local cord = S.part({ size = Vector3.new(0.2, 0.2, 1), color = BLACK, mat = "Fabric", life = 1.2 })
					S.anim(1, function(a)
						if not recv.Parent then
							return
						end
						local out = math.sin(a * math.pi) * 5
						local p = from + (-d) * out + UP * math.sin(a * 30) * 0.3
						recv.CFrame = S.face(p, -d) * CFrame.Angles(0, math.pi / 2, a * 6)
						cord.Size = Vector3.new(0.2, 0.2, math.max(0.3, (p - from).Magnitude))
						cord.CFrame = CFrame.lookAt((p + from) / 2, p + Vector3.new(0, 0, 0.001))
					end)
					S.show("label", L + UP * (H + 2), { tx = "CHI PARLA?!", c = c, size = 1.4 })
					S.show("ring", L + UP * 2, { c = c, r = 9 })
					S.shake(L, 1)
					S.hit(u, L, 9, 7 * k, { knock = 45, stun = 0.9, fx = item.fx, bag = rec })
				end },
				{ 3.2, function()
					if booth and booth.Parent then
						S.say(booth, "TU-TU-TU...", BLACK, 0.5)
						S.fade(booth, 0.4)
					end
				end },
			})
		end,
	}
end
