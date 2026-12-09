-- BUSTO DI MARMO (stella M, throw): il busto pesante lanciato a due mani resta. In piu' attorno al nemico
-- spunta una SALA DEL MUSEO: quattro paletti col cordone di velluto e una colonna con sopra un busto
-- classico che lo guarda storto: "VIETATO TOCCARE!". Il busto arriccia il naso... "ETCIU'!", uno starnuto
-- di polvere di marmo che spinge via. Poi traballa sulla colonna (il cerchio e' l'avviso) e gli cade
-- addosso, "TONK!": il naso si stacca e rotola via. "IL MIO NASO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(170, 30, 50)
	local BRASS = Color3.fromRGB(210, 170, 60)
	local DUST = Color3.fromRGB(235, 232, 225)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[1] or Color3.fromRGB(240, 240, 238)
			local cG = item.colors[2] or Color3.fromRGB(200, 200, 205)
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				-- cordone del museo
				local parts = {}
				local corners = { side * 4.5 + d * 4.5, -side * 4.5 + d * 4.5, -side * 4.5 - d * 4.5, side * 4.5 - d * 4.5 }
				for i = 1, 4 do
					local p = P + corners[i]
					parts[#parts + 1] = S.part({ size = Vector3.new(0.4, 3, 0.4), color = BRASS, mat = "Metal", life = L, cf = CFrame.new(p + UP * 1.5) })
					local q = P + corners[i % 4 + 1]
					parts[#parts + 1] = S.part({ size = Vector3.new(0.25, 0.25, (q - p).Magnitude), color = ROPE, mat = "Fabric", life = L, cf = CFrame.lookAt((p + q) / 2 + UP * 2.6, q + UP * 2.6) })
				end
				-- colonna e busto (generico, nessuna persona vera)
				local C = P + d * 3.2
				local col = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.8, 1.8), color = cG, mat = "Marble", life = L, cf = CFrame.new(C + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2) })
				local chest = S.part({ size = Vector3.new(2.6, 1.6, 1.4), color = cM, mat = "Marble", life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.9, 1.7), color = cM, mat = "Marble", life = L })
				local nose = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.6, 0.4), color = cM, mat = "Marble", life = L })
				local st = { tilt = 0, sneeze = 0, wob = 0, on = true }
				local look = S.face(C + UP * 5, -d)
				S.loop(function(dt, t)
					if not (st.on and head.Parent) then
						return false
					end
					local b = look * CFrame.Angles(math.sin(t * 30) * st.wob, 0, 0) * CFrame.new(0, 0.8, 0)
					chest.CFrame = b
					local h = b * CFrame.new(0, 1.7, 0) * CFrame.Angles(-st.tilt * 0.35 + st.sneeze * 0.5, 0, st.tilt * 0.2)
					head.CFrame = h
					nose.CFrame = h * CFrame.new(0, 0, -0.95) * CFrame.Angles(0, math.pi, 0)
					return true
				end, L)
				S.fx("build", { c = cM, pos = P, r = 5 })
				S.say(head, "VIETATO TOCCARE!", ROPE, 0.9)
				S.anim(0.5, function(a)
					st.tilt = a
				end)
				S.seq({
					{ 0.8, function()
						S.say(head, "ETC... ETC...", cG, 0.6)
						S.anim(0.6, function(a)
							st.sneeze = -a
						end)
						S.fx("cone", { c = DUST, dir = -d, from = C + UP * 6, range = 7 })
						S.warn(P, 4, 0.7, DUST)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.sneeze = 1 - a
						end)
						S.show("label", P + UP * 7, { tx = "ETCIU'!", c = DUST, size = 1.1 })
						S.show("smoke", C + UP * 6, { c = DUST, n = 6 })
						S.cone(u, C + UP * 2, -d, 9, 70, 5 * k, { knock = 18, fx = item.fx, bag = rec })
					end },
					{ 1.8, function()
						st.wob = 0.12
						S.say(chest, "OPS... OPS...", cG, 0.7)
						S.warn(P, 3.5, 0.7, c)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.on = false
						local Q = P + UP * 1
						S.fly(chest, chest.Position, Q, 0.25, 1)
						S.fly(head, head.Position, Q + UP * 1.3, 0.25, 1)
						G.after(0.25, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TONK!", c = cM, size = 1.3 })
							S.shake(P, 0.7)
							S.hit(u, P, 3.5, 10 * k, { knock = 10, stun = 1, fx = item.fx, bag = rec })
							S.fly(nose, nose.Position, S.ground(P + side * 6) + UP * 0.3, 0.7, 2, nil, 3)
							S.say(head, "IL MIO NASO!", ROPE, 0.9)
						end, "busto tonk")
					end },
					{ 3.5, function()
						for i = 1, #parts do
							S.fade(parts[i], 0.4)
						end
						for _, p in ipairs({ col, chest, head, nose }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "busto marmo")
		end,
	}
end
