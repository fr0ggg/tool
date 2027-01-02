-- ASCIUGAMANO SUL LETTINO (stella P, build): il lettino che nessuno passa resta, come sempre. In piu' sopra il
-- nemico suona una sveglia: "DRIIIN! SONO LE SEI!". Dal cielo plana un asciugamano a righe che si stende per
-- terra proprio dove sta lui (e' l'avviso) e ci si pianta sopra il cartello "PRENOTATO!": "TOC!", e lui resta
-- li' frastornato. Poi arriva di corsa un lettino che scivola sulla sabbia come uno slittino lungo la
-- striscia: "PERMESSO, E' OCCUPATO!", e lo sposta via. Il lettino si ferma sull'asciugamano: "AAAH, CHE PACE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local TEAL = Color3.fromRGB(40, 190, 180)
	local RED = Color3.fromRGB(230, 60, 60)
	local WOOD = Color3.fromRGB(190, 150, 100)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cT = item.colors[2] or TEAL
			local c = G.fxColor(item.fx, cT)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.7
				-- sveglia
				local clock = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = RED, life = 1.4 })
				local bellL = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(240, 200, 60), life = 1.4 })
				local bellR = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(240, 200, 60), life = 1.4 })
				local C0 = P + UP * 8
				S.loop(function(dt, t)
					if not clock.Parent then
						return false
					end
					local cf = CFrame.lookAt(C0, C0 - d) * CFrame.Angles(0, 0, math.sin(t * 45) * 0.25)
					clock.CFrame = cf
					bellL.CFrame = cf * CFrame.new(-0.7, 1.1, 0)
					bellR.CFrame = cf * CFrame.new(0.7, 1.1, 0)
					return S.alive(rec)
				end, 1.4)
				S.say(C0 + UP * 2, "DRIIIN! SONO LE SEI!", RED, 0.9)
				-- asciugamano a righe che plana
				local towel = S.part({ size = Vector3.new(3, 0.12, 5), color = cT, mat = "Fabric", life = L })
				local s1 = S.part({ size = Vector3.new(3.05, 0.14, 0.7), color = cW, mat = "Fabric", life = L })
				local s2 = S.part({ size = Vector3.new(3.05, 0.14, 0.7), color = cW, mat = "Fabric", life = L })
				local T0 = P + UP * 12
				S.anim(0.8, function(a, dt)
					local p = T0:Lerp(P + UP * 0.15, S.ease.out(a)) + side * math.sin(a * 9) * (1 - a) * 1.5
					local cf = CFrame.lookAt(p, p + side) * CFrame.Angles(math.sin(a * 11) * (1 - a) * 0.6, 0, 0)
					towel.CFrame = cf
					s1.CFrame = cf * CFrame.new(0, 0, -1.4)
					s2.CFrame = cf * CFrame.new(0, 0, 1.4)
				end)
				S.warn(P, 3, 1.1, c)
				-- cartello
				local post = S.part({ size = Vector3.new(0.35, 4, 0.35), color = WOOD, mat = "Wood", cf = CFrame.new(0, -500, 0), life = L })
				local plate = S.part({ size = Vector3.new(3, 1.2, 0.2), color = cW, cf = CFrame.new(0, -500, 0), life = L })
				-- lettino
				local S0 = S.ground(P - side * 15)
				local bed = S.part({ size = Vector3.new(2.6, 0.4, 5), color = cW, life = L })
				local back = S.part({ size = Vector3.new(2.6, 0.4, 2.4), color = cT, life = L })
				local legs = {}
				for i = 1, 4 do
					legs[i] = S.part({ size = Vector3.new(0.3, 1.2, 0.3), color = WOOD, life = L })
				end
				local bst = { pos = S0 }
				local function placeBed()
					local cf = CFrame.lookAt(bst.pos + UP * 1.3, bst.pos + UP * 1.3 + side) * CFrame.Angles(0, math.pi / 2, 0)
					bed.CFrame = cf
					back.CFrame = cf * CFrame.new(0, 0.8, 2.6) * CFrame.Angles(0.7, 0, 0)
					legs[1].CFrame = cf * CFrame.new(-1.1, -0.7, -2.2)
					legs[2].CFrame = cf * CFrame.new(1.1, -0.7, -2.2)
					legs[3].CFrame = cf * CFrame.new(-1.1, -0.7, 2.2)
					legs[4].CFrame = cf * CFrame.new(1.1, -0.7, 2.2)
				end
				placeBed()
				local strip
				local seen = {}
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local p0 = P + UP * 9
						S.anim(0.25, function(a)
							local p = p0:Lerp(P + UP * 2, a * a)
							post.CFrame = CFrame.new(p)
							plate.CFrame = CFrame.lookAt(p + UP * 1.6, p + UP * 1.6 - d)
						end, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 6, { tx = "PRENOTATO!", c = cT, size = 1.2 })
							S.fx("thud", { pos = P, r = 2.5 })
							S.hit(u, P, 3, 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
						end)
						local E = P + side * 4
						strip = S.part({ size = Vector3.new(3, 0.1, (E - S0).Magnitude), color = c, neon = true, transp = 0.5, life = 1.4 })
						strip.CFrame = CFrame.lookAt((S0 + E) / 2 + UP * 0.1, E + UP * 0.1)
						S.say(S0 + UP * 4, "ARRIVO!", cT, 0.6)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(S0 + UP * 4, "PERMESSO, E' OCCUPATO!", cT, 0.9)
						local E = P + side * 4
						local last = bst.pos
						S.anim(0.45, function(a)
							bst.pos = S0:Lerp(E, a)
							placeBed()
							if u.alive then
								S.sweep(u, last + UP, bst.pos + UP, 2.6, 8 * k, { knock = 20, up = 8, fx = item.fx, bag = rec }, seen)
							end
							last = bst.pos
						end)
						S.show("smoke", S0, { c = Color3.fromRGB(235, 215, 160), n = 5 })
					end },
					{ 2.5, function()
						local from = bst.pos
						S.anim(0.4, function(a)
							bst.pos = from:Lerp(P, S.ease.out(a))
							placeBed()
						end)
					end },
					{ 2.95, function()
						S.say(P + UP * 4, "AAAH, CHE PACE.", cW, 0.8)
						S.show("sparkle", P + UP * 2, { c = cT, n = 8 })
					end },
					{ 3.2, function()
						for _, p in ipairs({ towel, s1, s2, post, plate, bed, back, legs[1], legs[2], legs[3], legs[4] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "lettino_prenotato")
		end,
	}
end
