-- BOMBOLA DA SUB (stella P, move): apri la valvola e voli via sparato come un razzo, come sempre. Ma la
-- bombola sulla schiena si svuota in un attimo: "ARIA... ARIA..." e poi "VUOTA!". Si stacca da sola, "PLOP!",
-- e parte impazzita come un palloncino lasciato andare, "FSSSSS!", facendo zig-zag attorno al nemico in una
-- scia di bollicine (il cerchio e' l'avviso). Alla fine finisce l'aria proprio sopra di lui e gli cade in
-- testa: "CLONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 200, 40)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local FOAM = Color3.fromRGB(225, 245, 255)

	local function loose(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local cY = item.colors[1] or YELLOW
		local cS = item.colors[2] or STEEL
		local L = 3
		local tank = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.2, 1.2), color = cY, mat = "Metal", life = L })
		local valve = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cS, mat = "Metal", life = L })
		local st = { pos = nil, spin = 0 }
		S.loop(function(dt, t)
			if not tank.Parent then
				return false
			end
			local cf
			if st.pos then
				st.spin = st.spin + dt * 14
				cf = CFrame.new(st.pos) * CFrame.Angles(st.spin, st.spin * 0.6, 0)
			elseif u.alive and u.root then
				cf = u.root.CFrame * CFrame.new(0, 0.6, 1.1) * CFrame.Angles(0, 0, math.pi / 2)
			else
				return false
			end
			tank.CFrame = cf * CFrame.Angles(0, 0, math.sin(t * 40) * 0.05)
			valve.CFrame = cf * CFrame.new(1.45, 0, 0)
			return true
		end, L)
		S.say(tank, "ARIA... ARIA...", cY, 0.7)
		local e = S.enemy(u, 55)
		if not e then
			G.after(0.9, function()
				S.fade(tank, 0.3)
				S.fade(valve, 0.3)
			end, "bombola via")
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, FOAM)
		local P, side, d
		local seen = {}
		-- un tratto di volo pazzo: con "danno" spazza chi incontra
		local function leg(a, b, time, dmg, done)
			local last = a
			S.anim(time, function(x)
				local q = a:Lerp(b, x) + UP * math.sin(x * math.pi) * 1.5
				if dmg and u.alive then
					S.sweep(u, last, q, 2, dmg, { knock = 14, fx = item.fx, bag = bag }, seen)
				end
				last = q
				st.pos = q
			end, function()
				S.show("smoke", b, { c = FOAM, n = 3, r = 1 })
				if done then
					done()
				end
			end)
		end
		S.seq({
			{ 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				P = S.ground(e.alive and G.pos(e) or (G.pos(u) + u.root.CFrame.LookVector * 14))
				d = G.flatDir(G.pos(u), P)
				side = Vector3.new(-d.Z, 0, d.X)
				S.say(tank, "VUOTA!", cY, 0.6)
				S.warn(P, 5, 1.7, c)
			end },
			{ 1.3, function()
				if not (P and u.alive and u.root) then
					return
				end
				local from = tank.Position
				S.show("label", from + UP * 2, { tx = "PLOP!", c = cS, size = 0.6 })
				S.show("label", P + UP * 7, { tx = "FSSSSS!", c = FOAM, size = 1 })
				local A1 = P + side * 4 + d * 2 + UP * 2.5
				local A2 = P - side * 4 - d * 1.5 + UP * 2.5
				local TOP = P + UP * 7
				leg(from, A1, 0.35, nil, function()
					leg(A1, A2, 0.3, 4 * k, function()
						leg(A2, TOP, 0.3, nil, function()
							S.anim(0.15, function(x)
								st.pos = TOP:Lerp(P + UP * 3.6, x * x)
							end, function()
								if not u.alive then
									return
								end
								S.show("label", P + UP * 6.5, { tx = "CLONK!", c = cS, size = 1.3 })
								S.show("props", P + UP * 3, { mode = "ball", c = FOAM, n = 8, size = 0.35 })
								S.hit(u, P, 3.2, 8 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = bag })
								S.fade(tank, 0.4)
								S.fade(valve, 0.4)
							end)
						end)
					end)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				loose(ps, item)
			end, "bombola")
		end,
	}
end
