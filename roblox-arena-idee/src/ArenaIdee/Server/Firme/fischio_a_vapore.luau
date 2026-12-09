-- FISCHIO A VAPORE (stella N, aura): il TUUUUT che stordisce tutti attorno resta. In piu' accanto a te
-- sbuca il fischio della fabbrica sul suo tubo, il manometro sale ("PRESSIONE")... e il fischio e' cosi'
-- forte che il suono esce SOLIDO: cinque lettere d'ottone giganti, T-U-U-U-T, volano una dopo l'altra e
-- cadono addosso al nemico (il cerchio e' l'avviso). L'ultima T lo schiaccia: "FINE TURNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(225, 175, 60)
	local PIPE = Color3.fromRGB(110, 75, 50)
	local STEAM = Color3.fromRGB(245, 245, 250)
	-- forma delle lettere: { dimensione, posizione } dei pezzi
	local SHAPE = {
		T = { { Vector3.new(2.4, 0.6, 0.6), Vector3.new(0, 0.9, 0) }, { Vector3.new(0.6, 2.4, 0.6), Vector3.new(0, 0, 0) } },
		U = { { Vector3.new(0.6, 2.4, 0.6), Vector3.new(-0.9, 0, 0) }, { Vector3.new(0.6, 2.4, 0.6), Vector3.new(0.9, 0, 0) }, { Vector3.new(2.4, 0.6, 0.6), Vector3.new(0, -0.9, 0) } },
	}
	local WORD = { "T", "U", "U", "U", "T" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BRASS
			local cP = item.colors[2] or PIPE
			local c = G.fxColor(item.fx, STEAM)
			local L = 3.2
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local W = S.ground(G.pos(u)) + side * 3
			local pipe = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.8, 0.8), color = cP, mat = "Metal", life = L, cf = CFrame.new(W + UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
			local whistle = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.4, 1.4), color = cB, mat = "Metal", life = L, cf = CFrame.new(W + UP * 5) * CFrame.Angles(0, 0, math.pi / 2) })
			local cap = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cB, mat = "Metal", life = L, cf = CFrame.new(W + UP * 6.1) })
			S.show("meter", whistle, { tx = "PRESSIONE", c = cB, dur = 0.6 })
			S.anim(0.6, function(a)
				local j = Vector3.new(math.sin(a * 60) * 0.12 * a, 0, 0)
				if whistle.Parent then
					whistle.CFrame = CFrame.new(W + UP * 5 + j) * CFrame.Angles(0, 0, math.pi / 2)
					cap.CFrame = CFrame.new(W + UP * 6.1 + j)
				end
			end)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(W, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				S.warn(P, 4, 1.7, c)
				G.after(0.4, function()
					if not (S.alive(rec) and u.alive and whistle.Parent) then
						return
					end
					S.say(cap, "TUUUUUT!", cB, 1.2)
					S.show("ring", whistle, { c = c, r = 6 })
					S.show("smoke", cap, { c = c, n = 8 })
					S.shake(W, 0.4)
					for i = 1, 5 do
						G.after((i - 1) * 0.16, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local parts = {}
							local sh = SHAPE[WORD[i]]
							for j = 1, #sh do
								parts[j] = S.part({ size = sh[j][1], color = cB, mat = "Metal", life = 1.6 })
							end
							local from = W + UP * 6.5
							local to = P + UP * (1.2 + (i - 1) * 0.5) + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 1.5
							local last = (i == 5)
							S.anim(0.55, function(a)
								local p = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 7
								local cf = S.face(p, -d) * CFrame.Angles(0, 0, (1 - a) * 3 * (i % 2 == 0 and 1 or -1))
								for j = 1, #parts do
									if parts[j].Parent then
										parts[j].CFrame = cf * CFrame.new(sh[j][2])
									end
								end
							end, function()
								for j = 1, #parts do
									if parts[j].Parent then
										S.fade(parts[j], 0.8)
									end
								end
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.fx("thud", { pos = P, r = 3 })
								if last then
									S.show("label", P + UP * 6, { tx = "FINE TURNO!", c = cB, size = 1.3 })
									S.hit(u, P, 4, 6 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = rec })
								else
									S.show("label", P + UP * 4.5, { tx = WORD[i] .. "!", c = cB, size = 0.7 })
									S.hit(u, P, 3.5, 1.5 * k, { knock = 2, fx = item.fx, bag = rec })
								end
							end)
						end, "fischio lettera")
					end
				end, "fischio soffio")
			end, "fischio mira")
		end,
	}
end
