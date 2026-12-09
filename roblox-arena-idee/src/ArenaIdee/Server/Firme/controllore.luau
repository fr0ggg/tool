-- CONTROLLORE (stella Q, strike): "Biglietto, prego!" e il nemico piu' vicino resta impietrito, come sempre.
-- In piu' sopra di lui scende il berretto del capotreno e davanti alla sua pancia compare un biglietto
-- gigante. Arriva la PINZA del controllore a bocca aperta (il cerchio e' l'avviso): "CLAC!" e "CLAC!", due
-- buchi nel biglietto (e una pizzicata al nemico). "TUTTO IN REGOLA!": il dischetto di carta bucato diventa
-- una ruota gigante che gli rotola addosso. Il berretto saluta: "BIGLIETTO BUCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(40, 140, 80)
	local PAPER = Color3.fromRGB(250, 248, 235)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local NAVY = Color3.fromRGB(35, 45, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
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
				local L = 3.5
				local crown = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.6, 2.6), color = NAVY, life = L })
				local visor = S.part({ size = Vector3.new(2.2, 0.15, 1.1), color = Color3.fromRGB(20, 20, 25), life = L })
				local ticket = S.part({ size = Vector3.new(3.2, 0.1, 1.8), color = item.colors[2] or PAPER, life = L })
				local jaws = {}
				for i = 1, 4 do
					jaws[i] = S.part({ size = Vector3.new((i <= 2) and 5 or 3, 0.45, 0.7), color = (i <= 2) and STEEL or cG, mat = (i <= 2) and "Metal" or nil, life = L })
				end
				local st = { open = 0.6, A = P - side * 12 + UP * 2.6, capH = 12, tip = 0 }
				S.loop(function(dt, t)
					if not crown.Parent then
						return false
					end
					local cc = CFrame.new(P + UP * st.capH) * CFrame.Angles(st.tip, 0, 0)
					crown.CFrame = cc * CFrame.Angles(0, 0, math.pi / 2)
					visor.CFrame = cc * CFrame.new(0, -0.5, -1.4)
					ticket.CFrame = S.face(P + UP * 2.6 + Vector3.new(0, math.sin(t * 3) * 0.1, 0), d)
					local F = CFrame.fromMatrix(st.A, side, UP)
					jaws[1].CFrame = F * CFrame.Angles(0, 0, st.open) * CFrame.new(2.5, 0.25, 0)
					jaws[2].CFrame = F * CFrame.Angles(0, 0, -st.open) * CFrame.new(2.5, -0.25, 0)
					jaws[3].CFrame = F * CFrame.Angles(0, 0, -st.open * 0.5) * CFrame.new(-1.5, 0.25, 0)
					jaws[4].CFrame = F * CFrame.Angles(0, 0, st.open * 0.5) * CFrame.new(-1.5, -0.25, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.capH = 12 - 6 * S.ease.out(a)
					st.A = (P - side * 12):Lerp(P - side * 4.6, S.ease.out(a)) + UP * 2.6
				end)
				S.say(P + UP * 8, "BIGLIETTO, PREGO!", cG, 0.8)
				S.warn(P, 3, 0.75, c)
				local function clac(n)
					S.anim(0.08, function(a)
						st.open = 0.6 * (1 - a)
					end, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 5, { tx = "CLAC!", c = STEEL, size = 1.1 })
							local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.5, 0.5), color = PAPER, life = 0.9 })
							S.fly(dot, P + UP * 2.6 + d * (n - 1.5) * 0.8, P + side * 1.5 + UP * 0.1, 0.5, 1)
							S.hit(u, P, 3, 4 * k, { knock = 3, stun = 0.35, fx = item.fx, bag = rec })
						end
						S.anim(0.25, function(a)
							st.open = 0.6 * a
						end)
					end)
				end
				S.seq({
					{ 0.75, function()
						clac(1)
						S.warn(P, 3, 0.6, c)
					end },
					{ 1.4, function()
						clac(2)
					end },
					{ 1.75, function()
						S.say(P + UP * 8, "TUTTO IN REGOLA!", cG, 0.7)
						S.anim(0.3, function(a)
							st.A = (P - side * 4.6):Lerp(P - side * 14, a) + UP * 2.6
						end)
						local A0, B0 = P - d * 7, P + d * 7
						S.part({ size = Vector3.new(4, 0.12, 14), cf = CFrame.lookAt(P + UP * 0.1, B0 + UP * 0.1), color = c, neon = true, transp = 0.55, life = 1.1 })
						S.warn(P, 3.6, 0.8, c)
						local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.5, 0.5), color = PAPER, life = 1.6 })
						local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 0.2, 0.2), color = cG, life = 1.6 })
						local ws = { r = 0.25, s = 0 }
						S.loop(function(dt, t)
							if not wheel.Parent then
								return false
							end
							local p = A0:Lerp(B0, ws.s)
							local cf = CFrame.fromMatrix(p + UP * ws.r, side, UP) * CFrame.Angles(-ws.s * 6, 0, 0)
							wheel.Size = Vector3.new(0.4, ws.r * 2, ws.r * 2)
							wheel.CFrame = cf
							hole.Size = Vector3.new(0.45, ws.r * 0.6, ws.r * 0.6)
							hole.CFrame = cf * CFrame.new(0, ws.r * 0.45, 0)
							return true
						end, 1.6)
						S.anim(0.4, function(a)
							ws.r = 0.25 + 2.75 * S.ease.back(a)
						end)
						G.after(0.75, function()
							local seen = {}
							local last = A0
							S.anim(0.5, function(a)
								ws.s = a
								local now = A0:Lerp(B0, a)
								if S.alive(rec) and u.alive then
									S.sweep(u, last, now, 3, 6 * k, { knock = 18, up = 10, fx = item.fx, bag = rec }, seen)
								end
								last = now
							end, function()
								S.fade(wheel, 0.3)
								S.fade(hole, 0.3)
							end)
						end, "controllore ruota")
					end },
					{ 2.8, function()
						S.say(crown, "BIGLIETTO BUCATO!", cG, 0.6)
						S.anim(0.25, function(a)
							st.tip = -0.5 * math.sin(a * math.pi)
						end)
					end },
					{ 3.1, function()
						for _, p in ipairs({ crown, visor, ticket, jaws[1], jaws[2], jaws[3], jaws[4] }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "controllore")
		end,
	}
end
