-- TACO (stella F, arma da lancio): i lanci normali restano. Al primo lancio e poi ogni terzo il taco vola
-- girando e a meta' strada si apre come una bocca: ne cadono tre peperoncini in fila verso il nemico.
-- Ogni peperoncino si pianta a terra, lampeggia dentro un cerchio rosso e scoppia in una vampata, uno dopo
-- l'altro; l'ultimo, sotto il nemico, e' il piu' grosso: "PICCANTISSIMO!", con il fumo dalle orecchie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(235, 190, 90)
	local LETTUCE = Color3.fromRGB(90, 190, 70)
	local CHILI = Color3.fromRGB(220, 30, 25)

	local function taco(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 30))
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 40)
		local land = S.ground(foe and G.pos(foe) or S.front(u, 18, ps.aim))
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		local from = u.root.Position + UP * 2
		local dir = G.flatDir(from, land)
		local dist = (Vector3.new(land.X, from.Y, land.Z) - from).Magnitude
		local mid = S.ground(from + dir * (dist * 0.45)) + UP * 4
		-- il taco: due gusci e l'insalata in mezzo
		local top = S.part({ size = Vector3.new(1.6, 0.25, 1.2), color = item.colors[1] or SHELL, life = 2.5 })
		local bot = S.part({ size = Vector3.new(1.6, 0.25, 1.2), color = item.colors[1] or SHELL, life = 2.5 })
		local fill = S.part({ size = Vector3.new(1.4, 0.3, 1), color = item.colors[3] or LETTUCE, life = 2.5 })
		local open = 0
		local function put(p, spin)
			local cf = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, spin)
			bot.CFrame = cf * CFrame.new(0, -0.25, 0)
			fill.CFrame = cf
			top.CFrame = cf * CFrame.new(0, 0.25, 0.6) * CFrame.Angles(-open, 0, 0) * CFrame.new(0, 0, -0.6)
		end
		S.say(u.model, "EXTRA PICCANTE!", c, 0.7)
		S.anim(0.5, function(a)
			put(from:Lerp(mid, a) + UP * (3 * 4 * a * (1 - a)), a * math.pi * 4)
		end, function()
			S.anim(0.2, function(a)
				open = a * 1.2
				put(mid, 0)
			end)
			S.say(top, "AHM!", SHELL, 0.5)
			-- il taco aperto cade e sparisce
			G.after(0.3, function()
				S.fade(top, 0.5)
				S.fade(bot, 0.5)
				S.fade(fill, 0.5)
			end, "taco guscio")
			local fr = { 0.6, 0.8, 1 }
			local rr = { 2.5, 3, 4 }
			for i = 1, 3 do
				local p = S.ground(from + dir * (dist * fr[i]))
				if i == 3 then
					p = land
				end
				local chili = S.part({ size = Vector3.new(0.5, 0.5, 1.5), color = CHILI, life = 2 })
				S.fly(chili, mid, p + UP * 0.4, 0.2 + i * 0.12, 1.5, function()
					S.warn(p, rr[i], 0.6, c)
					S.anim(0.6, function(a)
						if chili.Parent then
							chili.Material = (math.floor(a * 10) % 2 == 0) and Enum.Material.Neon or Enum.Material.SmoothPlastic
						end
					end, function()
						S.remove(chili)
						if not u.alive then
							return
						end
						S.fx("geyser", { c = c, pos = p, r = rr[i] * 0.7 })
						local dmg = (i == 3) and 8 or 3
						local _, list = S.hit(u, p, rr[i], dmg * k, { knock = 10 + i * 5, burn = (i == 3) and 2 or nil, fx = item.fx, bag = w })
						if i == 3 then
							S.show("label", p + UP * 4, { tx = "PICCANTISSIMO!", c = c, size = 1.2 })
							for j = 1, math.min(#list, 3) do
								S.show("smoke", list[j].u, { c = Color3.fromRGB(230, 230, 230), n = 6 })
								S.show("glyphs", list[j].u, { tx = "!", c = CHILI, n = 3, mode = "rise", dur = 1 })
							end
						end
					end)
				end, 2)
			end
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return taco(ps, item, w)
		end,
	}
end
