-- PESTONE (stella F, colpo): accanto a te salta fuori uno stivale tutto solo che si mette a saltellare
-- verso il nemico, e a ogni salto diventa piu' grosso: piccolo, medio, ENORME. Prima di ogni salto a
-- terra si accende il cerchio dove atterrera' (l'avviso, sempre piu' largo): "TUM!", "TUMM!" e infine
-- "PESTONE!!!", che spacca il terreno e fa saltare in aria chi c'e' sotto. Poi lo stivale si sgonfia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(170, 130, 90)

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or DUST)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local boot = S.model(item, { height = 2 })
			S.remove(boot, 4.2)
			local d = S.dir(u, rec.ps and rec.ps.aim)
			local start = S.ground(G.pos(u) + Vector3.new(-d.Z, 0, d.X) * 3)
			S.place(boot, S.face(start + UP, d))
			S.grow(boot, 0.2, 1, 0.3)
			S.say(boot, "TUM?", c, 0.5)
			local scale = 1
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local goal = S.ground(e and G.pos(e) or (spot or S.front(u, 15)))
				local from = start
				-- tre salti: ognuno con il suo cerchio, piu' grande, e l'ultimo sul nemico
				local hops = {
					{ to = from:Lerp(goal, 0.38), s = 1.8, r = 3.5, dmg = 4, tx = "TUM!" },
					{ to = from:Lerp(goal, 0.72), s = 2.8, r = 5, dmg = 5, tx = "TUMM!" },
					{ to = goal, s = 4.2, r = 7.5 * sz, dmg = 13, tx = "PESTONE!!!" },
				}
				local prev = from
				local steps = {}
				for i = 1, 3 do
					local h = hops[i]
					local t0 = (i - 1) * 0.65
					steps[#steps + 1] = { t0, function()
						if not (S.alive(rec) and boot.Parent) then
							return
						end
						-- l'ultimo salto punta dov'e' il nemico adesso (poi resta fermo)
						if i == 3 and e and e.alive then
							h.to = S.ground(G.pos(e))
						end
						S.warn(h.to, h.r, 0.6, c)
						local p0 = prev
						local s0 = scale
						prev = h.to
						S.anim(0.6, function(a)
							if boot.Parent then
								local p = p0:Lerp(h.to, a) + UP * (1 + (4 + i * 2) * 4 * a * (1 - a))
								S.place(boot, S.face(p, d) * CFrame.Angles(-0.5 * math.sin(a * math.pi), 0, 0))
								scale = s0 + (h.s - s0) * a
								pcall(function()
									boot:ScaleTo(scale)
								end)
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", h.to + UP * (4 + i * 2), { tx = h.tx, c = c, size = 0.6 + i * 0.25 })
							S.fx(i == 3 and "crater" or "thud", { pos = h.to, r = h.r })
							S.shake(h.to, i)
							S.hit(u, h.to, h.r, h.dmg * k, { knock = i == 3 and 50 or 20, up = i == 3 and 55 or 10, fx = item.fx, bag = rec })
							if i == 3 then
								S.fx("quake", { pos = h.to, r = h.r * 1.5 })
								S.show("props", h.to, { c = DUST, n = 10, mode = "cube", size = 0.6 })
							end
						end)
					end }
				end
				steps[#steps + 1] = { 2.6, function()
					if boot.Parent then
						S.say(boot, "pfff...", c, 0.6)
						S.grow(boot, scale, 0.1, 0.5, function()
							S.remove(boot)
						end)
					end
				end }
				S.seq(steps)
			end, "pestone")
		end,
	}
end
