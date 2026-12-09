-- ORGANO A VAPORE (stella N, aura): la marcetta a vapore che rimette in forze gli alleati resta. In piu'
-- dietro di te sbuca un carretto rosso con una grossa tromba d'ottone: "PARAPA-PAM!" e a ogni nota soffia
-- un ANELLO DI VAPORE, come al tiro agli anelli del luna park. Il primo cade a sinistra del nemico ("OPS!"),
-- il secondo a destra ("QUASI!"), il terzo gli cade addosso ("CENTRO!"): l'anello si stringe e lo blocca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 45)
	local BRASS = Color3.fromRGB(230, 180, 60)
	local STEAM = Color3.fromRGB(245, 245, 250)
	local NB = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cB = item.colors[2] or BRASS
			local c = G.fxColor(item.fx, STEAM)
			local L = 3.6
			local O = S.ground(G.pos(u)) - dir * 3
			local cart = S.part({ size = Vector3.new(3, 2.4, 2), color = cR, mat = "Wood", life = L, cf = S.face(O + UP * 1.2, dir) })
			local horn = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.7, 0.7), color = cB, mat = "Metal", life = L })
			local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2, 2), color = cB, mat = "Metal", life = L })
			local balls = {}
			for i = 1, NB do
				balls[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, transp = 1, life = L })
			end
			local ring = { pos = O, r = 2.2, spin = 0, on = false, sq = 1 }
			S.loop(function(dt, t)
				if not horn.Parent then
					return false
				end
				-- la tromba ondeggia a tempo di marcetta
				local hc = cart.CFrame * CFrame.new(0, 1.8, 0) * CFrame.Angles(0.9 + math.sin(t * 9) * 0.12 * ring.sq, math.pi / 2, 0)
				horn.CFrame = hc * CFrame.new(0, 0, 0)
				bell.CFrame = hc * CFrame.new(1.4, 0, 0)
				for i = 1, NB do
					local a = ring.spin + i * math.pi * 2 / NB
					balls[i].Transparency = ring.on and 0.25 or 1
					balls[i].CFrame = CFrame.new(ring.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * ring.r)
				end
				return true
			end, L)
			S.say(cart, "PARAPA-PAM!", cB, 0.8)
			S.show("smoke", bell, { c = c, n = 5 })
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local offs = { 3, -3, 0 }
				local words = { "OPS!", "QUASI!", "CENTRO!" }
				for i = 1, 3 do
					G.after((i - 1) * 0.75, function()
						if not (S.alive(rec) and u.alive and bell.Parent) then
							return
						end
						-- ogni anello prende la mira al lancio: il cerchio resta fermo finche' cade
						local e2 = (e and e.alive) and e or S.enemy(u, 55)
						if e2 then
							P = S.ground(G.pos(e2))
						end
						local T = P + side * offs[i]
						local Pi = P
						S.warn(T, (i == 3) and 3.5 or 2.6, 0.65, c)
						local from = bell.Position
						ring.on = true
						ring.r = 2.2
						ring.sq = 2
						S.show("smoke", bell, { c = c, n = 4 })
						S.say(bell, "PA!", cB, 0.4)
						S.anim(0.6, function(a)
							ring.pos = from:Lerp(T + UP * 0.8, a) + UP * math.sin(a * math.pi) * 5
							ring.spin = a * 8
						end, function()
							ring.sq = 1
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 5, { tx = words[i], c = (i == 3) and cR or c, size = (i == 3) and 1.3 or 0.8 })
							if i < 3 then
								S.fx("poof", { c = c, pos = T, r = 2.5 })
								S.hit(u, T, 2.6, 2 * k, { knock = 4, fx = item.fx, bag = rec })
								return
							end
							-- il terzo anello si stringe attorno al nemico
							S.hit(u, Pi, 3.5, 8 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
							S.anim(0.3, function(a)
								ring.r = 2.2 - 1.4 * a
							end, function()
								S.show("ring", Pi + UP * 1, { c = c, r = 4 })
								S.show("sparkle", u.model, { c = Color3.fromRGB(120, 255, 140), n = 10 })
								G.after(0.4, function()
									ring.on = false
									S.fx("poof", { c = c, pos = Pi + UP, r = 3 })
								end, "organo sbuffo")
							end)
						end)
					end, "organo anello")
				end
			end, "organo mira")
		end,
	}
end
