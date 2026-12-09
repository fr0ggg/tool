-- NASTRO DI TEFLON (stella Q, trap): il nastro scivoloso che fa pattinare resta. In piu' un rotolo gigante
-- di nastro bianco comincia a girare attorno al nemico per avvolgerlo come un tubo... ma dalla parte sbagliata:
-- "SENSO ORARIO..." "SBAGLIATO!". Si ferma, torna indietro e lo avvolge giro dopo giro, "1, 2, 3, 4, 5!" (il
-- cerchio e' l'avviso): "IMPACCHETTATO!". Peccato che il teflon non tenga niente: "...NON TIENE!", i giri
-- scivolano giu' in una pozza lucida e il nemico ci pattina sopra e vola via girando: "SFIUUU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local CORE = Color3.fromRGB(170, 175, 185)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WHITE
				local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.9
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.4, 2.4), color = cW, life = L })
				local core = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.1, 1.1), color = CORE, life = L })
				local rings = {}
				for i = 1, 5 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.6, 3.6), color = cW, mat = "Glass", transp = 1, life = L })
				end
				-- st.ang: posizione del rotolo attorno al nemico; st.vel: verso (- sbagliato, + giusto)
				local st = { ang = 0, vel = -6, h = 1.2, r = 3, drop = 0, slide = 0, free = nil }
				S.loop(function(dt, t)
					if not roll.Parent then
						return false
					end
					st.ang = st.ang + st.vel * dt
					local pos = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.r + UP * st.h
					local tang = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
					local cf = CFrame.lookAt(pos, pos + tang) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(t * st.vel * 2, 0, 0)
					if st.free then
						cf = CFrame.new(st.free) * CFrame.Angles(0, 0, t * 14)
					end
					roll.CFrame = cf
					core.CFrame = cf
					for i = 1, 5 do
						local y = (0.6 + i * 0.9) * (1 - st.drop) + 0.12
						local r = 3.6 + st.drop * (2.5 + i * 0.6)
						rings[i].Size = Vector3.new(0.35 - 0.2 * st.drop, r, r)
						rings[i].CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, t * 4 * st.slide, 0) * ROT
					end
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = cW, pos = P, r = 3 })
				S.say(roll, "SENSO ORARIO...", c, 0.6)
				S.warn(P, 3.2, 1.0, c)
				S.seq({
					{ 0.6, function()
						st.vel = 0
						S.show("label", P + UP * 6, { tx = "SBAGLIATO!", c = Color3.fromRGB(255, 90, 70), size = 1 })
					end },
					{ 0.8, function()
						st.vel = 11
						S.anim(0.8, function(a)
							st.h = 1.2 + 3.8 * a
						end)
					end },
				})
				for i = 1, 5 do
					S.seq({
						{ 0.8 + i * 0.15, function()
							rings[i].Transparency = 0.25
							S.show("label", P + UP * (2 + i * 0.9) + Vector3.new(0, 0, 2.5), { tx = tostring(i), c = c, size = 0.5 })
						end },
					})
				end
				S.seq({
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.vel = 4
						S.show("label", P + UP * 7, { tx = "IMPACCHETTATO!", c = cW, size = 1 })
						S.hit(u, P, 3.2, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 2.0, function()
						S.say(P + UP * 7, "...NON TIENE!", c, 0.6)
						S.warn(P, 5, 0.7, c)
						S.anim(0.5, function(a)
							st.drop = S.ease.bounce(a)
							st.h = 5 - 4.5 * a
						end)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.slide = 1
						S.show("label", P + UP * 6, { tx = "SFIUUU!", c = c, size = 1.4 })
						S.show("sparkle", P + UP, { c = cW, n = 12 })
						local n, list = S.hit(u, P, 5, 7 * k, { knock = 26, up = 3, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5)
						end
						st.vel = 0
						local from = roll.Position
						local out = Vector3.new(from.X - P.X, 0, from.Z - P.Z)
						local to = S.ground(P + out * 4) + UP * 1.2
						S.anim(0.6, function(a)
							st.free = from:Lerp(to, a)
						end)
					end },
					{ 3.4, function()
						for _, p in ipairs({ roll, core, rings[1], rings[2], rings[3], rings[4], rings[5] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "nastro_teflon")
		end,
	}
end
