-- NARVALO (stella D): il narvalo compare accanto a te e nuota nell'aria ondeggiando. Alza il corno
-- dritto come un'antenna ("BIP BIP!", anelli che pulsano): chiama un'onda. Dietro di lui si alza un
-- muro d'acqua con la cresta di schiuma; il narvalo ci sale sopra e lo cavalca lungo la riga segnata,
-- travolgendo chi c'e' ("SPLOOSH!"). In fondo salta e pianta il corno a terra: dal cerchio d'avviso
-- sbucano spuntoni di ghiaccio ("CRACK!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 130, 220)
	local FOAM = Color3.fromRGB(235, 250, 255)
	local ICE = Color3.fromRGB(170, 230, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			dir = dir or S.dir(u)
			local sz = math.clamp(item.size or 1, 0.7, 2)
			local sea = G.fxColor(item.fx, SEA)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local fish = S.model(item, { height = 2.5 * sz })
			S.remove(fish, 6.2)
			-- stato del narvalo: posizione, direzione e beccheggio (pitch: 1.4 = corno in su, -1.4 = in giu')
			local pos = G.pos(u) + side * 4 + UP * 2
			local face = dir
			local pitch = 0
			local swim = true
			S.loop(function(dt, t)
				if not fish.Parent then
					return false
				end
				local bob = swim and math.sin(t * 5) * 0.5 or 0
				S.place(fish, CFrame.lookAt(pos + UP * bob, pos + UP * bob + face) * CFrame.Angles(pitch, math.sin(t * 7) * 0.15, 0))
				return true
			end, 6.2)
			S.show("smoke", pos, { c = FOAM, n = 5, r = 2 })
			S.anim(0.4, function(a)
				pitch = 1.4 * S.ease.out(a)
			end)
			S.say(fish, "BIP BIP!", ICE, 0.8)
			S.show("ring", fish, { c = sea, n = 3, r = 5 })

			local seen = {}
			S.seq({
				{ 0.8, function()
					if not (S.alive(rec) and u.alive and fish.Parent) then
						return
					end
					local e = S.enemy(u, 45)
					local d = e and G.flatDir(G.pos(u), G.pos(e)) or dir
					local a = S.ground(pos + d * 2)
					local b = S.ground(pos + d * 32)
					face = d
					for i = 0, 4 do
						S.warn(S.ground(a:Lerp(b, (i + 0.5) / 5)), 4, 0.8, sea)
					end
					-- il muro d'acqua si alza dietro al narvalo
					local wave = S.part({ shape = "Wedge", size = Vector3.new(9 * sz, 0.5, 5), color = sea, mat = "Glass", transp = 0.25, life = 2.6 })
					local foam = S.part({ size = Vector3.new(9 * sz, 0.6, 0.8), color = FOAM, neon = true, life = 2.6 })
					local wh = 0
					local wp = a
					local wcf = function()
						return CFrame.lookAt(wp, wp + d) * CFrame.Angles(0, math.pi, 0)
					end
					S.loop(function()
						if not wave.Parent then
							return false
						end
						local h = math.max(0.3, wh)
						wave.Size = Vector3.new(9 * sz, h, 5)
						wave.CFrame = wcf() + UP * (h / 2)
						foam.CFrame = CFrame.lookAt(wp, wp + d) + UP * h + d * 2.3
						return true
					end, 2.6)
					S.anim(0.6, function(x)
						wh = 5 * sz * S.ease.back(x)
						pos = pos:Lerp(a + UP * (wh + 1.2), x)
						pitch = 1.4 * (1 - x)
					end)
					-- cavalca l'onda
					G.after(0.8, function()
						S.say(fish, "SPLOOSH!", FOAM, 0.8)
						local last = a
						S.anim(1, function(x)
							if not (S.alive(rec) and u.alive) then
								return
							end
							wp = a:Lerp(b, x)
							pos = wp + UP * (wh + 1.2)
							S.sweep(u, last, wp, 4.5 * sz, 8 * k, { knock = 50, up = 30, fx = item.fx, bag = rec }, seen)
							last = wp
						end, function()
							S.anim(0.4, function(x)
								wh = 5 * sz * (1 - x)
							end, function()
								S.remove(wave)
								S.remove(foam)
							end)
						end)
					end, "firma")
				end },
				{ 2.8, function()
					-- il salto e il corno piantato a terra
					if not (S.alive(rec) and u.alive and fish.Parent) then
						return
					end
					local e = S.enemy(u, 40)
					local land = e and S.ground(G.pos(e)) or S.ground(pos + face * 4)
					local r = 5 * math.sqrt(sz)
					S.warn(land, r, 0.7, ICE)
					local from = pos
					S.anim(0.7, function(x)
						pos = from:Lerp(land + UP * 1.5, x) + UP * (8 * 4 * x * (1 - x))
						face = G.flatDir(from, land)
						pitch = -1.4 * x
					end, function()
						if not u.alive then
							return
						end
						swim = false
						S.fx("spikes", { c = ICE, pos = land, r = r })
						S.show("label", land + UP * 4, { tx = "CRACK!", c = ICE })
						for i = 1, 5 do
							local ang = i / 5 * math.pi * 2
							local p = land + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r * 0.6
							local sp = S.part({ shape = "Wedge", size = Vector3.new(1, 0.2, 1.4), color = ICE, mat = "Ice", transp = 0.15, life = 1.6 })
							S.anim(0.2, function(y)
								if sp.Parent then
									sp.Size = Vector3.new(1, 0.2 + 3.5 * y, 1.4)
									sp.CFrame = CFrame.new(p + UP * (sp.Size.Y / 2)) * CFrame.Angles(0, ang, 0)
								end
							end)
							S.remove(sp, 1.5)
						end
						S.hit(u, land, r, 7 * k, { knock = 20, up = 25, slow = 1.5, fx = item.fx, bag = rec })
					end)
				end },
				{ 4.6, function()
					if fish.Parent then
						S.show("smoke", pos, { c = FOAM, n = 6, r = 2 })
						S.fade(fish, 0.5)
					end
				end },
			})
		end,
	}
end
