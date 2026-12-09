-- BISCOTTO (stella D, potere): oltre alla cura normale, il biscotto ti salta davanti e "CRAC!" si spezza:
-- quattro briciole diventano omini che corrono saltellando verso i nemici. Quando un omino arriva si mette
-- di traverso sotto i piedi (cerchietto d'avviso) e chi non si sposta INCIAMPA. L'ultimo pezzo intanto si
-- tuffa in un bicchiere di latte comparso accanto a te ("PUCCI PUCCI!") e ti cura un altro po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(205, 150, 90)
	local CHOCO = Color3.fromRGB(90, 50, 25)
	local MILK = Color3.fromRGB(250, 250, 245)

	local function crumble(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = item.colors or {}
		local dough = cols[1] or DOUGH
		local c = G.fxColor(item.fx, cols[2] or CHOCO)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local at = G.pos(u) + dir * 2.5
		local cookie = S.model(item, { height = 1.6 })
		S.place(cookie, CFrame.new(at) * CFrame.Angles(math.pi / 2, 0, 0))
		S.say(cookie, "CRAC!", c, 0.7)
		S.seq({ { 0.35, function()
			S.remove(cookie)
			if not u.alive then
				return
			end
			S.fx("poof", { pos = at, r = 1.5, c = dough })
			-- 1) gli omini di briciole
			local foes = G.targets(u.team, G.pos(u), 30)
			local crumbs = {}
			for i = 1, 4 do
				local tgt = foes[1] and foes[((i - 1) % #foes) + 1].u or nil
				local p = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (i % 2 == 0) and c or dough, mat = "Sand", life = 5 })
				crumbs[i] = { p = p, pos = S.ground(at + side * (i - 2.5) * 1.2), t = tgt, state = 0, seed = i, at = 0 }
			end
			S.say(at + UP * 2, "ANDATE!", dough, 0.8)
			S.loop(function(dt, tt)
				if not u.alive then
					return false
				end
				local busy = false
				for i = 1, #crumbs do
					local cr = crumbs[i]
					if cr.state < 2 and cr.p.Parent then
						busy = true
						if cr.state == 0 then
							local goal = (cr.t and cr.t.alive) and G.pos(cr.t) or (cr.pos + dir * 6)
							local f = Vector3.new(goal.X - cr.pos.X, 0, goal.Z - cr.pos.Z)
							if f.Magnitude < 1.5 or tt > 3 then
								-- arrivato: si mette di traverso (avviso bloccato qui)
								cr.state = 1
								cr.at = tt
								S.warn(cr.pos, 2.2, 0.55, c)
								S.say(cr.pos + UP * 2, "PRONTI!", dough, 0.5)
							else
								cr.pos = S.ground(cr.pos + f.Unit * math.min(f.Magnitude, 15 * dt))
							end
							local hop = math.abs(math.sin(tt * 14 + cr.seed)) * 1.2
							cr.p.CFrame = CFrame.new(cr.pos + UP * (0.45 + hop))
						elseif tt - cr.at >= 0.55 then
							cr.state = 2
							local _l = S.targets(u.team, cr.pos, 6); G.report("BISC " .. tostring(#_l), tostring(tt) .. " " .. tt, #_l, _l[1] and (G.pos(_l[1].u) - cr.pos).Magnitude, tostring(cr.t and (G.pos(cr.t) - cr.pos).Magnitude) .. " " .. tostring(_l[1] and (G.pos(_l[1].u) - cr.pos).Magnitude))
							local n = S.hit(u, cr.pos, 2.2, 3 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
							if n > 0 then
								S.show("label", cr.pos + UP * 3, { tx = "INCIAMPO!", c = dough })
							end
							S.fx("poof", { pos = cr.pos, r = 1.2, c = dough })
							S.remove(cr.p)
						else
							cr.p.CFrame = CFrame.new(cr.pos + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
				end
				return busy
			end, 5)
			-- 2) l'ultimo pezzo nel latte
			local cup = S.prop("drink", "glass", { MILK, MILK }, 1.6)
			local cupPos = S.ground(G.pos(u) - dir * 1 + side * 2.5)
			S.place(cup, CFrame.new(cupPos))
			S.remove(cup, 2.6)
			local piece = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = dough, mat = "Sand", life = 2.4 })
			local top = cupPos + UP * 2.6
			S.anim(1.4, function(a)
				if piece.Parent then
					local y = 1.2 - math.abs(math.sin(a * math.pi * 2)) * 1.4
					piece.CFrame = CFrame.new(top + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end, function()
				S.remove(piece)
				if cup.Parent then
					S.fade(cup, 0.4)
				end
				if u.alive then
					G.heal(u, 8 * math.min(k, 1.5))
					S.say(u.model, "GNAM!", dough, 0.8)
				end
			end)
			S.say(top + UP, "PUCCI PUCCI!", MILK, 1)
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			crumble(ps, item)
		end,
	}
end
