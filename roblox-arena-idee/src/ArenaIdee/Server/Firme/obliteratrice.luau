-- OBLITERATRICE (stella K, trap): le punte che bucano chi ci passa restano. In piu' la macchinetta sputa
-- un BIGLIETTO GIGANTE che vola e si stende per terra sotto il nemico (il biglietto e' l'avviso). Sopra
-- arriva la testina della macchinetta con la lucina rossa, "BIP... BIP...", e corre lungo il biglietto
-- bucandolo: "TAC! TAC! TAC! TAC!". In fondo la luce diventa verde e l'ultimo timbro lo sbalza: "VALIDATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 240, 200)
	local YEL = Color3.fromRGB(250, 200, 30)
	local RED = Color3.fromRGB(255, 50, 40)
	local GREEN = Color3.fromRGB(60, 230, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local c = G.fxColor(item.fx, RED)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = dir
				end
				local face = S.face(P, d)
				local T = 3.4
				local ticket = S.part({ size = Vector3.new(3.4, 0.15, 10), color = PAPER, life = T })
				local band = S.part({ size = Vector3.new(3.45, 0.17, 1.2), color = cY, life = T })
				local head = S.part({ size = Vector3.new(4, 1.6, 2), color = Color3.fromRGB(120, 125, 135), mat = "Metal", life = T })
				local light = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = RED, neon = true, life = T })
				local st = { z = -4, y = 9, land = 0 }
				local from = S.ground(spot) + UP * 3
				S.loop(function(dt, t)
					if not ticket.Parent then
						return false
					end
					local lay = face * CFrame.new(0, 0.1, 0)
					local fly = CFrame.new(from:Lerp(P, st.land) + UP * (math.sin(st.land * math.pi) * 7 + 0.1)) * CFrame.Angles(0, t * 9 * (1 - st.land), 0)
					local cf = (st.land < 1) and fly or lay
					ticket.CFrame = cf
					band.CFrame = cf * CFrame.new(0, 0, 3.6)
					local hc = face * CFrame.new(0, st.y, st.z)
					head.CFrame = hc
					light.CFrame = hc * CFrame.new(0, 1, 0)
					return S.alive(rec)
				end, T)
				S.anim(0.4, function(a)
					st.land = a
				end)
				S.seq({
					{ 0.4, function()
						S.warn(P, 4.2, 1.0, cY)
						S.say(P + UP * 6, "BIGLIETTO, PREGO!", cY, 0.9)
						S.anim(0.4, function(a)
							st.y = 9 - 7 * S.ease.out(a)
						end)
						S.show("label", P + UP * 4, { tx = "BIP... BIP...", c = c, size = 0.7 })
					end },
					{ 1.4, function()
						local seen = {}
						for i = 0, 3 do
							G.after(i * 0.25, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								st.z = -3.6 + i * 2.4
								S.anim(0.1, function(a)
									st.y = 2 - 1.3 * math.sin(a * math.pi)
								end)
								local q = (face * CFrame.new(0, 0, st.z)).Position
								S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = Color3.fromRGB(20, 20, 20), life = T - 1.4 - i * 0.25,
									cf = CFrame.new(q + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
								S.show("label", q + UP * 3.5, { tx = "TAC!", c = cY, size = 0.6 + i * 0.1 })
								S.hit(u, q, 2.3, 3 * k, { knock = 5, fx = item.fx, bag = rec, skip = seen })
								for _, o in ipairs(S.targets(u.team, q, 2.3)) do
									seen[o.u] = true
								end
							end, "obliteratrice buco")
						end
						S.warn(P, 3.5, 1.25, GREEN)
					end },
					{ 2.4, function()
						light.Color = GREEN
						st.z = 0
						S.anim(0.25, function(a)
							st.y = 2 + 3 * a
						end)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.y = 5 - 4.2 * a
						end)
						S.show("label", P + UP * 6, { tx = "VALIDATO!", c = GREEN, size = 1.3 })
						S.fx("pulse", { c = GREEN, pos = P, r = 4 })
						S.hit(u, P, 3.5, 6 * k, { knock = 20, up = 22, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						S.fade(ticket, 0.4)
						S.fade(band, 0.4)
						S.fade(head, 0.4)
						S.fade(light, 0.3)
					end },
				})
			end, "obliteratrice")
		end,
	}
end
