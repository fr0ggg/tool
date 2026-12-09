-- BASTONE MAGICO (stella E, arma): le sfere normali restano. Attorno alla punta del bastone girano tre rune
-- colorate; a ogni colpo una si stacca e vola sul nemico (cerchio del suo colore): FUOCO brucia, GHIACCIO
-- congela, FULMINE stordisce. Quando sono finite il bastone si scarica ("SCINTILLE!"): un cerchio d'oro attorno
-- a te e poi un'esplosione di scintille che spinge via tutti. Le rune ricompaiono e si ricomincia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 80)
	local RUNES = {
		{ c = Color3.fromRGB(255, 90, 40), tx = "FUOCO!" },
		{ c = Color3.fromRGB(120, 210, 255), tx = "GHIACCIO!" },
		{ c = Color3.fromRGB(255, 240, 70), tx = "FULMINE!" },
	}

	local function orbit(ps, w, u)
		w.rp = {}
		for i = 1, 3 do
			w.rp[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = RUNES[i].c, neon = true, life = 16 })
		end
		S.loop(function(dt, t)
			if ps.weapon ~= w or not (u.alive and u.root) then
				for i = 1, 3 do
					S.remove(w.rp[i])
				end
				return false
			end
			local m = G.muzzle(u)
			for i = 1, 3 do
				local a = t * 4 + i * 2.094
				w.rp[i].CFrame = CFrame.new(m + Vector3.new(math.cos(a) * 1.3, 0.3 + math.sin(t * 3 + i) * 0.3, math.sin(a) * 1.3)) * CFrame.Angles(t * 2, t * 3, 0)
			end
			return true
		end, 16)
	end

	local function cast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) or w.busy then
			return
		end
		if not w.rp then
			orbit(ps, w, u)
			w.left = 3
		end
		local k = S.mul(item)
		local i = 4 - w.left
		local r = RUNES[i]
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 12) or S.enemy(u, 40)
		local land = foe and S.ground(G.pos(foe)) or S.ground(aim)
		w.left = w.left - 1
		w.busy = true
		local src = w.rp[i]
		src.Transparency = 1
		local orb = S.part({ size = Vector3.new(0.9, 0.9, 0.9), color = r.c, neon = true, life = 1.5, cf = src.CFrame })
		S.warn(land, 3.5, 0.6, r.c)
		S.fly(orb, src.Position, land + UP * 1.5, 0.6, 5, function()
			S.remove(orb)
			if not u.alive then
				return
			end
			S.show("label", land + UP * 3.5, { tx = r.tx, c = r.c, size = 0.9 })
			if i == 1 then
				S.boom(u, land, 3.5, 5 * k, { knock = 20, burn = 2, fx = item.fx, bag = w, c = r.c })
			elseif i == 2 then
				S.hit(u, land, 3.5, 4 * k, { knock = 0, freeze = 1.1, fx = item.fx, bag = w })
				S.fx("spikes", { pos = land, r = 3, c = r.c })
			else
				S.fx("bolt", { big = true, c = r.c, from = land + UP * 30, to = land })
				S.hit(u, land, 3.5, 5 * k, { knock = 15, stun = 0.6, fx = item.fx, bag = w })
			end
		end, 3)
		if w.left > 0 then
			G.after(0.3, function()
				w.busy = nil
			end, "firma")
			return
		end
		-- runa finite: il bastone si scarica attorno a te
		G.after(0.7, function()
			if not (u.alive and u.root and ps.weapon == w) then
				w.busy = nil
				return
			end
			local p0 = S.ground(G.pos(u))
			S.say(u.model, "SCINTILLE!", GOLD, 0.8)
			S.warn(p0, 10, 0.7, GOLD)
			S.show("sparkle", u, { c = GOLD, n = 12 })
			G.after(0.7, function()
				w.busy = nil
				w.left = 3
				for j = 1, 3 do
					if w.rp[j] and w.rp[j].Parent then
						w.rp[j].Transparency = 0
					end
				end
				if not u.alive then
					return
				end
				S.show("firework", p0 + UP, { c = GOLD, c2 = RUNES[1].c, n = 4 })
				S.flash(p0 + UP, GOLD, 10)
				S.hit(u, p0, 10, 8 * k, { knock = 55, up = 15, fx = item.fx, bag = w })
			end, "firma")
		end, "firma")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w then
				cast(ps, item, w)
			end
		end,
	}
end
