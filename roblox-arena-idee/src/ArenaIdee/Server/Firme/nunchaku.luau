-- NUNCHAKU (stella C, arma): le raffiche normali restano. Al primo colpo e poi ogni 6, il "DISCO":
-- fai girare i due bastoni sempre piu' veloci finche' diventano un disco luminoso attorno a te (si
-- allarga per 0,5 s: e' l'avviso). Per un secondo e mezzo il disco ronza "WHUM WHUM": chi tocca il bordo
-- prende colpi a raffica (tu avanzi come una trottola) e i colpi che arrivano addosso a te rimbalzano sul disco ("TOK!").
-- Alla fine fermi i bastoni sotto il braccio e il disco esplode in un anello che spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(110, 70, 40)
	local GLOW = Color3.fromRGB(255, 240, 170)

	local function disc(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GLOW)
		local r = 5.5 * math.max(1, math.sqrt(item.size or 1))
		local sticks = {}
		for i = 1, 2 do
			sticks[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.35, 0.35), color = WOOD, life = 2.4 })
		end
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = c, neon = true, transp = 0.9, life = 2.4 })
		S.say(u.model, "WHUM WHUM...", c, 0.9)
		-- avanzi come una trottola verso la mira
		local dir = S.dir(u, ps.aim)
		G.after(0.5, function()
			if u.alive then
				G.motion(u, "dash", dir * 30, 0.5)
			end
		end, "trottola")
		-- scudo del disco: i colpi rimbalzano (si toglie da solo dopo 2 s)
		local guard = { hp = 40, t = G.now() + 2, onBreak = function()
			if u.alive then
				S.show("label", u, { tx = "CRACK!", c = WOOD })
			end
		end }
		if not (u.shield and u.shield.t > G.now()) then
			u.shield = guard
		end
		local hitAt = 0.5
		S.anim(2, function(a, dt)
			if not (u.alive and u.root) then
				return
			end
			local tt = a * 2
			local grow = math.min(1, tt / 0.5)
			local rr = r * grow
			local at = G.pos(u) + UP * 0.4
			local spin = tt * (8 + tt * 14)
			for i = 1, 2 do
				local ang = spin + (i - 1) * math.pi
				local p = at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * math.max(1, rr * 0.75)
				sticks[i].CFrame = CFrame.lookAt(p, at) * CFrame.Angles(0, math.pi / 2, 0)
			end
			plate.Size = Vector3.new(0.15, rr * 2, rr * 2)
			plate.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
			plate.Transparency = 0.9 - 0.35 * grow
			-- dopo l'avviso: colpi a raffica sul bordo
			if tt >= hitAt and tt < 2 then
				hitAt = hitAt + 0.35
				local n = S.hit(u, at + UP, rr + 0.5, 3 * k, { knock = 12, fx = item.fx, bag = w })
				if n > 0 then
					S.show("label", at + UP * 4, { tx = "TOK!", c = c, size = 0.6 })
				end
			end
		end, function()
			S.remove(sticks[1])
			S.remove(sticks[2])
			S.remove(plate)
			if u.shield == guard then
				u.shield = nil
			end
			if u.alive then
				local at = G.pos(u)
				S.say(u.model, "HAA!", c, 0.6)
				S.show("ring", at, { c = c, r = r * 1.6, n = 2 })
				S.hit(u, at + UP, r + 1.5, 6 * k, { knock = 60, bag = w })
			end
		end)
		item.ready = G.now() + 2.1
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return disc(ps, item, w)
		end,
	}
end
