-- CIPOLLA (stella D, potere): l'aura che fa piangere resta. In piu' la cipolla ti avvolge a STRATI:
-- tre gusci trasparenti color cipolla girano attorno a te come un'armatura. Ogni colpo che prendi
-- stacca lo strato esterno (ne attutisce una parte): lo strato vola sul nemico piu' vicino (cerchio)
-- e lo fa lacrimare "SNIF!". L'ultimo strato, o quelli rimasti dopo qualche secondo, SCOPPIA: un anello
-- d'avviso attorno a te e poi tutti quelli vicini piangono a dirotto (lacrime che piovono).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEAR = Color3.fromRGB(120, 190, 255)

	local function layers(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(210, 160, 70)
		local c2 = item.colors[2] or Color3.fromRGB(245, 230, 190)
		local shells = {}
		for i = 1, 3 do
			local s = 4.5 + i * 1.3
			shells[i] = S.part({ shape = "Ball", size = Vector3.new(s, s * 1.15, s), color = (i % 2 == 0) and c2 or c1, transp = 0.62 + i * 0.06, life = 10 })
		end
		S.say(u.model, "A STRATI!", c1, 1)
		local left = 3
		local done = false

		-- uno strato si stacca e vola sul nemico piu' vicino
		local function peel(idx)
			local sh = shells[idx]
			shells[idx] = nil
			if not (sh and sh.Parent) then
				return
			end
			local e = G.nearestEnemy(u.team, G.pos(u), 22)
			if not e then
				S.fade(sh, 0.4)
				return
			end
			local at = S.ground(G.pos(e))
			S.warn(at, 3.5, 0.6, TEAR)
			S.fly(sh, sh.Position, at + UP * 2, 0.6, 5, function()
				S.fade(sh, 0.3)
				if not u.alive then
					return
				end
				local n, list = S.hit(u, at, 3.5, 4 * k, { knock = 5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, u)
					S.say(G.pos(list[i].u) + UP * 3, "SNIF!", TEAR, 0.9)
				end
			end)
		end

		-- lo scoppio finale
		local function burst()
			done = true
			for i = 1, 3 do
				if shells[i] then
					local sh = shells[i]
					shells[i] = nil
					S.fly(sh, sh.Position, sh.Position + Vector3.new(math.random(-8, 8), 6, math.random(-8, 8)), 0.6, 3, function()
						S.remove(sh)
					end)
				end
			end
			local R = 10 * math.clamp(item.size or 1, 0.8, 1.6)
			S.warn(S.ground(G.pos(u)), R, 0.8, TEAR)
			S.show("ring", S.ground(G.pos(u)), { c = c1, r = R, n = 2 })
			G.after(0.8, function()
				if not u.alive then
					return
				end
				local g = S.ground(G.pos(u))
				S.fx("pop", { pos = g + UP * 2, r = R, c = c2 })
				S.show("glyphs", g + UP * 6, { tx = "'", mode = "rain", r = R, n = 24, c = TEAR, dur = 1.8 })
				S.show("label", g + UP * 5, { tx = "SNIF SNIF!", c = TEAR })
				local n, list = S.hit(u, g, R, 7 * k, { knock = 20, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 2, 1, u)
				end
			end, "cipolla scoppia")
		end

		local lastHp = G.getHp(u)
		S.loop(function(dt, t)
			if done then
				return false
			end
			if not u.alive then
				for i = 1, 3 do
					if shells[i] then
						S.remove(shells[i])
					end
				end
				return false
			end
			local p = G.pos(u)
			for i = 1, 3 do
				if shells[i] and shells[i].Parent then
					shells[i].CFrame = CFrame.new(p) * CFrame.Angles(0, t * (1 + i * 0.6) * ((i % 2 == 0) and -1 or 1), 0.2)
				end
			end
			local hp = G.getHp(u)
			if hp < lastHp - 0.5 then
				-- colpo preso: lo strato esterno attutisce e si stacca
				G.heal(u, math.min((lastHp - hp) * 0.5, 8), u)
				hp = G.getHp(u)
				left = left - 1
				if left <= 0 then
					burst()
					return false
				end
				peel(left + 1)
			end
			lastHp = hp
			if t > 6.5 then
				burst()
				return false
			end
			return true
		end, 8)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			layers(ps, item)
		end,
	}
end
