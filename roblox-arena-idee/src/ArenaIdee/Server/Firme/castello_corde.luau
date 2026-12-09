-- CASTELLO DI CORDE (stella O, build): la palestrina del parco spunta e tira palline da lassu', come
-- sempre. In piu' dalla cima si butta giu' la SCALA DI CORDA arrotolata: "SROTOLA!". Il rotolo scende e
-- corre per terra fino al nemico lungo la striscia accesa (l'avviso), e i pioli di legno gli arrivano
-- addosso uno dopo l'altro: "TAC-TAC-TAC!". Poi dalla cima qualcuno grida "TIRA SU!": la scala si
-- riavvolge di colpo verso il castello e chi ci sta sopra fa una capriola in aria: "HOPLA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(215, 185, 130)
	local WOOD = Color3.fromRGB(170, 115, 60)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
			local cY = item.colors[2] or Color3.fromRGB(250, 210, 60)
			local c = G.fxColor(item.fx, cY)
			local L = 3.3
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local base = S.ground(spot or G.pos(u))
				local d = G.flatDir(base, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = base + UP * 7
				local E = P + d * 3 + UP * 0.3
				local rungs, ropes = {}, {}
				for i = 1, N do
					rungs[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.35, 0.35), color = (i % 2 == 0) and cR or WOOD, mat = "Wood", transp = 1, life = L })
				end
				for i = 1, 2 do
					ropes[i] = S.part({ size = Vector3.new(0.2, 0.2, 1), color = ROPE, mat = "Fabric", life = L })
				end
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(2.8, 1.4, 1.4), color = ROPE, mat = "Fabric", life = L })
				local st = { f = 0, spin = 0 }
				S.loop(function()
					if not roll.Parent then
						return false
					end
					local head = A:Lerp(E, st.f)
					roll.CFrame = CFrame.lookAt(head, head + d) * CFrame.Angles(st.spin, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
					for i = 1, 2 do
						local o = side * ((i == 1) and 1.2 or -1.2)
						local a, b = A + o, head + o
						ropes[i].Size = Vector3.new(0.2, 0.2, math.max(0.2, (b - a).Magnitude))
						ropes[i].CFrame = CFrame.lookAt((a + b) / 2, b)
					end
					for i = 1, N do
						local fi = i / (N + 1)
						rungs[i].Transparency = (fi <= st.f) and 0 or 1
						rungs[i].CFrame = CFrame.lookAt(A:Lerp(E, fi), A:Lerp(E, fi) + side)
					end
					return true
				end, L)
				S.say(A + UP * 3, "SROTOLA!", cY, 0.6)
				S.part({ size = Vector3.new(3, 0.1, (E - base).Magnitude), color = c, neon = true, transp = 0.6, life = 1.2, cf = CFrame.lookAt((base + E) / 2 + UP * 0.05, E + UP * 0.05) })
				S.warn(P, 3, 1.2, c)
				local seen = {}
				G.after(0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local prev = A
					S.anim(0.6, function(a, dt)
						st.f = a
						st.spin = st.spin + dt * 14
						local now = A:Lerp(E, a)
						if now.Y - P.Y < 3 then
							S.sweep(u, prev, now, 2, 5 * k, { knock = 4, stun = 0.5, fx = item.fx, bag = rec }, seen)
						end
						prev = now
					end, function()
						S.show("label", P + UP * 5, { tx = "TAC-TAC-TAC!", c = WOOD, size = 1 })
						S.fx("thud", { pos = P, r = 3 })
					end)
				end, "scala srotola")
				-- tira su: la scala si riavvolge e fa fare la capriola
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(A + UP * 3, "TIRA SU!", cR, 0.6)
					S.warn(P, 3.2, 0.75, Color3.fromRGB(255, 70, 50))
				end, "scala avviso")
				local seen2 = {}
				G.after(2.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local prev = E
					S.anim(0.35, function(a, dt)
						st.f = 1 - a
						st.spin = st.spin - dt * 25
						local now = A:Lerp(E, 1 - a)
						if now.Y - P.Y < 3.5 then
							local hit = S.sweep(u, prev, now, 2.2, 7 * k, { knock = 6, up = 20, fx = item.fx, bag = rec }, seen2)
							if #hit > 0 then
								S.show("label", G.pos(hit[1]) + UP * 5, { tx = "HOPLA'!", c = cY, size = 1.2 })
							end
						end
						prev = now
					end, function()
						for i = 1, N do
							S.fade(rungs[i], 0.3)
						end
						S.fade(ropes[1], 0.3)
						S.fade(ropes[2], 0.3)
						S.fade(roll, 0.4)
					end)
				end, "scala riavvolge")
			end, "castello scala")
		end,
	}
end
