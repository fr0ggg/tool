-- TAPPETINO DEL MOUSE (stella O, trap): i tappetini lisci dove si scivola restano. In piu' sotto il nemico si
-- srotola un tappetino gigante coi bordi luminosi e arriva un MOUSE enorme che fa "CLIC CLIC" con la rotellina
-- (il cerchio e' l'avviso). Poi sfreccia sul tappetino e spinge il nemico fino al bordo: "SCIVOLA!"... "FINE
-- DEL TAPPETINO!". Allora il mouse fa come tutti: si alza, "SOLLEVA...", e ricade proprio su di lui: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAD = Color3.fromRGB(35, 35, 45)
	local BLUE = Color3.fromRGB(70, 170, 255)
	local MOUSE = Color3.fromRGB(235, 235, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PAD
			local cN = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, cN)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local C = P + d * 1.5
				local F = S.face(C, d)
				local L = 3.8
				local pad = S.part({ size = Vector3.new(9, 0.2, 1), color = cP, mat = "Fabric", life = L })
				local edges = {
					S.part({ size = Vector3.new(0.3, 0.25, 1), color = cN, neon = true, life = L }),
					S.part({ size = Vector3.new(0.3, 0.25, 1), color = cN, neon = true, life = L }),
				}
				local body = S.part({ size = Vector3.new(2.8, 1.2, 4.2), color = MOUSE, life = L })
				local hump = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.8, 2.8), color = MOUSE, life = L })
				local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.9, 0.9), color = cN, neon = true, life = L })
				local cable = S.part({ size = Vector3.new(0.25, 0.25, 6), color = MOUSE, life = L })
				local st = { len = 1, m = C - d * 7, h = 0, roll = 0 }
				S.loop(function(dt)
					if not pad.Parent then
						return false
					end
					local ofs = (st.len - 14) / 2
					pad.Size = Vector3.new(9, 0.2, st.len)
					pad.CFrame = F * CFrame.new(0, 0.1, -ofs)
					for s = 1, 2 do
						edges[s].Size = Vector3.new(0.3, 0.25, st.len)
						edges[s].CFrame = F * CFrame.new((s == 1) and -4.5 or 4.5, 0.15, -ofs)
					end
					local M = S.face(st.m + UP * (1.1 + st.h), d)
					body.CFrame = M
					hump.CFrame = M * CFrame.new(0, 0.1, 0.4)
					wheel.CFrame = M * CFrame.new(0, 1.1, -1.2) * CFrame.Angles(st.roll, 0, 0)
					cable.CFrame = M * CFrame.new(0, -0.6, 4.9)
					return S.alive(rec)
				end, L)
				-- il tappetino si srotola verso il nemico
				S.anim(0.3, function(a)
					st.len = 1 + 13 * S.ease.out(a)
				end)
				S.say(st.m + UP * 4, "CLIC CLIC", cN, 0.7)
				S.anim(0.9, function(a, dt)
					st.roll = st.roll + (dt or 0.03) * 14
				end)
				S.warn(P, 3.6, 1.0, c)
				S.seq({
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.m
						S.anim(0.22, function(a)
							st.m = from:Lerp(C + d * 5.5, a)
						end, function()
							S.say(st.m + UP * 4, "FINE DEL TAPPETINO!", cN, 0.7)
						end)
						S.show("label", P + UP * 5, { tx = "SCIVOLA!", c = c, size = 1 })
						S.hit(u, P - d * 2, 5.6, 5 * k, { knock = 34, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground((e and e.alive) and G.pos(e) or (C + d * 6))
						S.say(st.m + UP * 5, "SOLLEVA...", MOUSE, 0.6)
						S.warn(Q, 3.6, 0.85, c)
						local from = st.m
						S.anim(0.55, function(a)
							st.h = 7 * math.sin(a * math.pi / 2)
							st.m = from:Lerp(Q, a)
						end, function()
							S.anim(0.25, function(a)
								st.h = 7 * (1 - a * a)
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", Q + UP * 6, { tx = "TOC!", c = MOUSE, size = 1.3 })
								S.show("ring", Q, { c = cN, r = 4 })
								S.shake(Q, 0.5)
								S.hit(u, Q, 3.6, 9 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = rec })
							end)
						end)
					end },
					{ 3.0, function()
						S.anim(0.4, function(a)
							st.len = 14 - 13 * a
						end)
						S.fade(body, 0.4)
						S.fade(hump, 0.4)
						S.fade(wheel, 0.4)
						S.fade(cable, 0.4)
					end },
				})
			end, "tappetino_mouse")
		end,
	}
end
