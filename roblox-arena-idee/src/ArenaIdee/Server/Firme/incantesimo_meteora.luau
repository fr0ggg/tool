-- INCANTESIMO METEORA (stella H, colpo): reciti l'incantesimo... ma la prima meteora che arriva e' un
-- sassolino: cerchietto, "TIC.", e tu sbuffi "OPS... TROPPO PICCOLA". Allora ci riprovi con tutto il fiato:
-- "METEORAAA!". Sotto il nemico l'ombra si allarga sempre di piu' (cerchio arancione) e dal cielo arriva
-- quella vera, enorme e infuocata: "BOOM!". Resta una pozza di lava che scotta chi ci rimane sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAVA = Color3.fromRGB(255, 110, 30)
	local ROCK = Color3.fromRGB(70, 55, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or LAVA)
			local function target()
				local e = S.enemy(u, 55)
				return S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
			end
			local P, Q, shadow, pool
			S.say(u.model, "ABRA... METEORA!", c, 0.7)
			S.seq({
				-- il sassolino
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					P = target()
					S.warn(P, 2, 0.6, c)
					local peb = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = ROCK, mat = "Slate", life = 1.2 })
					S.fly(peb, P + UP * 40, P + UP * 0.4, 0.6, 0, function()
						S.show("label", P + UP * 3, { tx = "TIC.", c = Color3.new(1, 1, 1), size = 0.6 })
						S.hit(u, P, 2.5, 2 * k, { knock = 2, bag = rec })
						S.fade(peb, 0.3)
					end)
				end },
				{ 1.0, function()
					S.say(u.model, "OPS... TROPPO PICCOLA", Color3.new(1, 1, 1), 0.7)
				end },
				-- quella vera: l'ombra cresce
				{ 1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					Q = target()
					S.say(u.model, "METEORAAA!", c, 1)
					S.warn(Q, 7, 1.1, c)
					shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = Color3.new(0, 0, 0), transp = 0.45, life = 1.3,
						cf = CFrame.new(Q + UP * 0.06) * CFrame.Angles(0, 0, math.rad(90)) })
					S.anim(1.1, function(a)
						if shadow.Parent then
							shadow.Size = Vector3.new(0.12, 1 + 13 * a, 1 + 13 * a)
						end
					end)
					local m = S.model(item, { height = 7 })
					S.place(m, CFrame.new(Q + UP * 80))
					S.remove(m, 3.6)
					G.after(0.4, function()
						if not m.Parent then
							return
						end
						S.show("smoke", Q + UP * 60, { c = c, n = 6 })
						S.fly(m, Q + UP * 80, Q + UP * 2, 0.7, 0, function()
							if not u.alive then
								return
							end
							S.show("label", Q + UP * 8, { tx = "BOOM!", c = c, size = 1.6 })
							S.fx("boom", { c = c, pos = Q, r = 8 })
							S.fx("crater", { pos = Q, r = 5 })
							S.shake(Q, 1.2)
							S.hit(u, Q, 7, 14 * k, { knock = 40, up = 25, burn = 2, fx = item.fx, bag = rec })
							pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 9, 9), color = c, neon = true, transp = 0.2, life = 2.4,
								cf = CFrame.new(Q + UP * 0.1) * CFrame.Angles(0, 0, math.rad(90)) })
							S.fade(m, 0.8)
						end, 2)
					end, "meteora")
				end },
				-- la pozza di lava scotta
				{ 3.0, function()
					if S.alive(rec) and u.alive and pool and pool.Parent then
						S.show("smoke", Q + UP, { c = ROCK, n = 4 })
						S.hit(u, Q, 4.5, 3 * k, { knock = 5, burn = 1, fx = item.fx, bag = rec })
					end
				end },
				{ 3.7, function()
					if S.alive(rec) and u.alive and pool and pool.Parent then
						S.hit(u, Q, 4.5, 3 * k, { knock = 5, burn = 1, fx = item.fx, bag = rec })
						S.fade(pool, 0.8)
					end
				end },
			})
		end,
	}
end
