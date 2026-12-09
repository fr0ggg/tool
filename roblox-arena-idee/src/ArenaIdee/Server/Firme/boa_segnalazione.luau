-- BOA DI SEGNALAZIONE (stella P, build): la boa che dondola e suona si piazza come sempre. In piu' accanto
-- al nemico spunta una seconda BOA su una pozza d'acqua finta: dondola e la campanella fa "DING!" (onda
-- che spinge, il cerchio e' l'avviso). Poi "GLU GLU...": la boa affonda nel terreno, una scia di bollicine
-- corre sotto il nemico e lei riemerge di colpo proprio sotto di lui come un tappo: "PLOP!", e lo sbalza
-- in aria. Ricade dondolando: "DIN-DON!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 55, 50)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local WATER = Color3.fromRGB(70, 160, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, GOLD)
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
				local B = S.ground(P - side * 4.5)
				local L = 3.8
				local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5, 5), cf = CFrame.new(B + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = WATER, transp = 0.35, mat = "Glass", life = L })
				local body = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.4, 2.4), color = cR, life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.5, 2.5), color = cW, life = L })
				local cage = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = cW, mat = "Metal", life = L })
				local bell = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = GOLD, mat = "Metal", life = L })
				local st = { pos = B, y = -3, rock = 1, spin = 0, flip = 0, ring = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					st.spin = st.spin + dt * st.flip
					local bob = math.sin(t * 4) * 0.25 * st.rock
					local F = CFrame.new(st.pos + UP * (st.y + 1.5 + bob)) * CFrame.Angles(math.sin(t * 3) * 0.18 * st.rock + st.spin, 0, math.cos(t * 2.6) * 0.15 * st.rock)
					body.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
					band.CFrame = F * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
					cage.CFrame = F * CFrame.new(0, 2.2, 0)
					bell.CFrame = F * CFrame.new(math.sin(t * 20) * 0.25 * st.ring, 3, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3 + 3 * S.ease.back(a)
				end)
				S.warn(B, 7, 0.75, c)
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.ring = 1
						S.show("label", B + UP * 6, { tx = "DING!", c = GOLD, size = 1 })
						S.show("ring", B + UP, { c = c, r = 7, n = 3 })
						S.hit(u, B, 7, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.05, function()
						st.ring = 0
						S.say(B + UP * 4, "GLU GLU...", WATER, 0.6)
						S.anim(0.35, function(a)
							st.y = -5 * a
						end)
						S.warn(P, 3.5, 0.95, c)
					end },
					{ 1.4, function()
						st.pos = P
						for i = 1, 4 do
							G.after(i * 0.1, function()
								S.show("ring", B:Lerp(P, i / 4) + UP * 0.2, { c = WATER, r = 1.5, n = 1 })
							end, "boa bolle")
						end
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.flip = 14
						st.rock = 0
						S.anim(0.6, function(a)
							st.y = -5 + 13 * math.sin(a * math.pi * 0.5)
						end, function()
							S.anim(0.6, function(a)
								st.y = 8 * (1 - S.ease.bounce(a))
							end, function()
								st.flip = 0
								st.spin = 0
								st.rock = 1
								st.ring = 1
								S.say(bell, "DIN-DON!", GOLD, 0.6)
							end)
						end)
						S.show("label", P + UP * 7, { tx = "PLOP!", c = cR, size = 1.4 })
						S.fx("geyser", { c = WATER, pos = P, r = 3 })
						S.hit(u, P, 3.5, 9 * k, { knock = 6, up = 32, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						for _, p in ipairs({ pond, body, band, cage, bell }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "boa_segnalazione")
		end,
	}
end
