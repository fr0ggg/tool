-- CEMENTO (stella I, trappola): sotto il nemico si stende una lastra di cemento fresco col cartello
-- "NON CALPESTARE!" (cerchio d'avviso): "SPLOSH!", i piedi affondano e restano incollati. Arriva da sola
-- la staggia del muratore e passa tutta la lastra: "LISCIO LISCIO!", spazzando chi c'e' sopra. Poi
-- "PRESA!": la lastra indurita si alza di scatto come una botola e catapulta il nemico in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 120, 70)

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
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local grey = item.colors[1] or Color3.fromRGB(170, 170, 165)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 120, 120))
			local L = 9 * sz
			local R = L / 2
			local P, d, side, slab, board, sign
			local function ok()
				return S.alive(rec) and u.alive and P ~= nil
			end
			local function tilt(ang)
				if slab and slab.Parent then
					local hinge = P + d * R + UP * 0.15
					slab.CFrame = S.face(hinge, d) * CFrame.Angles(-ang, 0, 0) * CFrame.new(0, 0, R)
				end
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					slab = S.part({ size = Vector3.new(L, 0.3, L), color = grey, mat = "Slate", life = 3.5 })
					tilt(0)
					sign = S.part({ size = Vector3.new(2.4, 1.4, 0.2), color = Color3.fromRGB(240, 240, 235), life = 3.5,
						cf = S.face(P - d * (R + 1) + side * R + UP * 2.5, -d) })
					S.say(sign, "NON CALPESTARE!", Color3.fromRGB(220, 60, 50), 0.8)
					S.warn(P, R, 0.6, c)
				end },
				{ 0.8, function()
					if not ok() then
						return
					end
					S.show("label", P + UP * 4, { tx = "SPLOSH!", c = grey, size = 1 })
					S.show("smoke", P, { c = grey, n = 5 })
					local _, list = S.hit(u, P, R, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.2, 1, u)
					end
					-- la staggia: tavola lunga con il manico, ferma sul bordo (avviso) e poi passa
					board = S.part({ size = Vector3.new(L + 1, 0.5, 0.8), color = WOOD, mat = "Wood", life = 1.8,
						cf = S.face(P - d * (R + 0.5) + UP * 0.5, d) })
					S.say(board, "LISCIO LISCIO!", WOOD, 0.9)
					S.warn(P, R, 0.6, WOOD)
				end },
				{ 1.4, function()
					if not (ok() and board.Parent) then
						return
					end
					local seen = {}
					local prev = P - d * (R + 0.5)
					S.anim(0.5, function(a)
						local cur = P - d * (R + 0.5) + d * (L + 1) * S.ease.inOut(a)
						board.CFrame = S.face(cur + UP * 0.5, d) * CFrame.Angles(0, 0, math.sin(a * 18) * 0.05)
						S.sweep(u, cur - side * R, cur + side * R, 1.2 + (cur - prev).Magnitude, 5 * k,
							{ knock = 10, stun = 0.4, fx = item.fx, bag = rec }, seen)
						prev = cur
					end, function()
						S.fade(board, 0.3)
					end)
				end },
				{ 1.9, function()
					if not ok() then
						return
					end
					slab.Color = grey:Lerp(Color3.new(1, 1, 1), 0.25)
					S.say(P + UP * 5, "FA PRESA...", c, 0.6)
					S.warn(P, R, 0.6, c)
				end },
				{ 2.5, function()
					if not ok() then
						return
					end
					S.anim(0.15, function(a)
						tilt(math.rad(70) * a)
					end)
					S.show("label", P + UP * 6, { tx = "PRESA!", c = c, size = 1.3 })
					S.fx("thud", { pos = P, r = 4 })
					S.hit(u, P, R, 7 * k, { knock = 25, up = 38, fx = item.fx, bag = rec })
				end },
				{ 2.9, function()
					if slab and slab.Parent then
						S.anim(0.25, function(a)
							tilt(math.rad(70) * (1 - S.ease.bounce(a)))
						end, function()
							S.show("smoke", P, { c = grey, n = 6 })
							S.fade(slab, 0.4)
							S.fade(sign, 0.4)
						end)
					end
				end },
			})
		end,
	}
end
