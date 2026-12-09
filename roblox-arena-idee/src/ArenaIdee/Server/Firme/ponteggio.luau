-- PONTEGGIO (stella I, costruzione): tra te e il nemico si monta da solo un ponteggio a tre piani, "TUM!
-- TUM! TUM!", con le assi messe a zig-zag come una pista. In cima compare una CARRIOLA piena di sabbia che si
-- lancia in discesa: giu' per la prima asse, "TATATA!", poi la seconda, poi la terza, sempre piu' veloce.
-- Dall'ultima asse spicca il volo verso il nemico (il cerchio e' l'avviso) e gli rovescia addosso tutto il
-- carico: "SABBIA IN CONSEGNA!", e chi resta nel mucchio va lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLANK = Color3.fromRGB(170, 125, 70)
	local SAND = Color3.fromRGB(225, 195, 130)
	local TUB = Color3.fromRGB(70, 140, 80)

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
			local k = S.mul(item)
			local steel = item.colors[1] or Color3.fromRGB(190, 195, 200)
			local orange = item.colors[2] or Color3.fromRGB(240, 130, 30)
			local c = G.fxColor(item.fx, orange)
			local H = 12
			local P, d, side, B, foe
			local parts = {}
			local function ok()
				return S.alive(rec) and u.alive and P ~= nil
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					foe = S.enemy(u, 50)
					print('DBG start', G.now(), foe and G.pos(foe), G.pos(u))
					for q = 1, 20 do G.after(q * 0.1, function() print('DBG f', q, foe and G.pos(foe), G.pos(u)) end) end
					P = S.ground(foe and G.pos(foe) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					B = P - d * 8
					-- quattro pali che crescono da terra
					local poles = {}
					for i = 1, 4 do
						local off = side * ((i <= 2) and -2.2 or 2.2) + d * ((i % 2 == 0) and -2 or 2)
						poles[i] = S.part({ size = Vector3.new(0.4, 0.1, 0.4), color = steel, mat = "Metal", life = 4.2, cf = CFrame.new(B + off) })
						parts[#parts + 1] = poles[i]
					end
					S.anim(0.4, function(a)
						for i = 1, 4 do
							local p = poles[i]
							if p.Parent then
								local off = side * ((i <= 2) and -2.2 or 2.2) + d * ((i % 2 == 0) and -2 or 2)
								p.Size = Vector3.new(0.4, H * a + 0.1, 0.4)
								p.CFrame = CFrame.new(B + off + UP * (H * a / 2))
							end
						end
					end)
					for lv = 1, 3 do
						G.after(lv * 0.12, function()
							if not ok() then
								return
							end
							local tilt = (lv % 2 == 1) and 0.5 or -0.5
							local pl = S.part({ size = Vector3.new(7, 0.4, 3), color = PLANK, mat = "Wood", life = 4 - lv * 0.2,
								cf = S.face(B + UP * (lv * 4), d) * CFrame.Angles(0, 0, tilt) })
							parts[#parts + 1] = pl
							S.show("label", B + UP * (lv * 4 + 1.5), { tx = "TUM!", c = steel, size = 0.7 })
						end, "ponteggio")
					end
				end },
			})
			-- la carriola: vasca, sabbia e ruota
			local barrow = {}
			local st = { pos = nil, spin = 0, tip = 0 }
			local function lane(lv, a)
				-- punto sull'asse del piano lv (a = 0 lato alto, 1 lato basso)
				local tilt = (lv % 2 == 1) and 0.5 or -0.5
				local x = ((tilt > 0) and 1 or -1) * 3.2 * (1 - 2 * a)
				return (S.face(B + UP * (lv * 4), d) * CFrame.Angles(0, 0, tilt) * CFrame.new(x, 0.9, 0)).Position
			end
			G.after(0.6, function()
				if not ok() then
					return
				end
				barrow.tub = S.part({ size = Vector3.new(2.4, 1.2, 3.2), color = TUB, mat = "Metal", life = 2.6 })
				barrow.sand = S.part({ shape = "Ball", size = Vector3.new(2.2, 1, 3), color = SAND, mat = "Sand", life = 2.6 })
				barrow.wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = Color3.fromRGB(40, 40, 45), life = 2.6 })
				st.pos = lane(3, 0)
				S.loop(function(dt, t)
					if not (barrow.tub.Parent and st.pos) then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.tip, 0, math.sin(t * 30) * 0.05)
					barrow.tub.CFrame = cf
					barrow.sand.CFrame = cf * CFrame.new(0, 0.6, 0)
					barrow.wheel.CFrame = cf * CFrame.new(0, -0.6, -1.8) * CFrame.Angles(st.spin, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					return true
				end, 2.6)
				S.say(barrow.tub, "CARRIOLA IN DISCESA!", c, 0.7)
			end, "ponteggio carriola")
			-- tre discese, una per asse, sempre piu' veloci
			local DUR = { 0.3, 0.25, 0.2 }
			local t0 = 0.7
			for n = 1, 3 do
				local lv = 4 - n
				local tt = t0
				G.after(tt, function()
					if not (ok() and barrow.tub and barrow.tub.Parent) then
						return
					end
					local from = st.pos
					S.anim(DUR[n], function(a)
						if a < 0.25 and n > 1 then
							st.pos = from:Lerp(lane(lv, 0), a / 0.25)
						else
							st.pos = lane(lv, (n > 1) and ((a - 0.25) / 0.75) or a)
						end
						st.spin = st.spin + 0.5
					end)
					S.show("label", lane(lv, 0.5) + UP * 2, { tx = "TATATA!", c = steel, size = 0.7 })
				end, "ponteggio discesa")
				t0 = t0 + DUR[n]
			end
			local T
			G.after(t0 - 0.35, function()
				if not ok() then
					return
				end
				T = S.ground((foe and foe.alive) and G.pos(foe) or P)
				print('DBG mira', G.now(), T)
				S.warn(T, 3.8, 0.8, c)
			end, "ponteggio mira")
			G.after(t0, function()
				if not (T and ok() and barrow.tub and barrow.tub.Parent) then
					return
				end
				local from = st.pos
				S.say(barrow.tub, "HOPLA'!", c, 0.4)
				S.anim(0.4, function(a)
					st.pos = from:Lerp(T + UP * 2.5, a) + UP * (5 * 4 * a * (1 - a))
					st.tip = a * 1.6
				end, function()
					if not ok() then
						return
					end
					S.show("label", T + UP * 6, { tx = "SABBIA IN CONSEGNA!", c = SAND, size = 1.2 })
					S.fx("poof", { c = SAND, pos = T + UP, r = 4 })
					S.part({ shape = "Ball", size = Vector3.new(6, 1.6, 6), color = SAND, mat = "Sand", life = 1.6, cf = CFrame.new(T + UP * 0.3) })
					print('DBG land', G.now(), T, foe and foe.alive and G.pos(foe))
					local _, list = S.hit(u, T, 3.8, 9 * k, { knock = 12, up = 6, slow = 1.5, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "sticky", 1, 1, u)
					end
					for _, p in pairs(barrow) do
						S.fade(p, 0.5)
					end
				end)
			end, "ponteggio volo")
			G.after(3.6, function()
				for i = 1, #parts do
					if parts[i].Parent then
						S.fade(parts[i], 0.4)
					end
				end
			end, "ponteggio via")
		end,
	}
end
