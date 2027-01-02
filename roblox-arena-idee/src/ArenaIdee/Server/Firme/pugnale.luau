-- PUGNALE (stella E, arma): le due coltellate normali restano. Al primo colpo e poi ogni quinto, "SSST...":
-- dietro al nemico si allarga un'ombra viola con una sagoma che sale (l'avviso, 0,6 s). Tu sparisci in uno
-- sbuffo viola e ricompari proprio li': due colpi rapidi "TAC! TAC!", poi pianti il pugnale nel terreno.
-- La lama resta conficcata e manda un alone viola: chi ci passa vicino rallenta ("INCHIODATO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLA = Color3.fromRGB(140, 60, 200)
	local SMOKE = Color3.fromRGB(70, 40, 90)

	local function plant(u, item, w, at, k)
		local c = item.colors[1] or Color3.fromRGB(190, 195, 205)
		local blade = S.part({ size = Vector3.new(0.25, 2.2, 0.6), color = c, mat = "Metal", life = 5 })
		local hilt = S.part({ size = Vector3.new(0.4, 0.9, 0.4), color = item.colors[2] or Color3.fromRGB(200, 160, 60), life = 5 })
		local glow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6, 6), cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = VIOLA, neon = true, transp = 0.7, life = 5 })
		-- la lama cala dall'alto e si conficca storta
		S.anim(0.2, function(a)
			local cf = CFrame.new(at + UP * (4 - 3.1 * a)) * CFrame.Angles(0.25, 0, 0.15)
			if blade.Parent then
				blade.CFrame = cf
				hilt.CFrame = cf * CFrame.new(0, 1.5, 0)
			end
		end)
		S.show("label", at + UP * 3, { tx = "TUNK!", c = VIOLA, size = 0.6 })
		local seen = {}
		S.loop(function(dt, t)
			if t > 4.5 or not (u.alive and blade.Parent) then
				S.fade(glow, 0.3)
				return false
			end
			if t < 0.5 then
				return true
			end
			local list = S.targets(u.team, at, 3)
			for i = 1, #list do
				local o = list[i].u
				if not seen[o] then
					seen[o] = true
					S.hitOne(u, o, 2 * k, { knock = 2, slow = 2.5, fx = item.fx, bag = w })
					S.show("label", o, { tx = "INCHIODATO!", c = VIOLA })
				end
			end
			return true
		end, 5)
	end

	local function shadowStep(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VIOLA)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		local center = S.ground(G.pos(foe))
		local dir = G.flatDir(G.pos(u), center)
		local behind = center + dir * 3
		S.say(u.model, "SSST...", VIOLA, 0.6)
		S.warn(center, 3.5, 0.6, c)
		-- l'ombra che si allarga e la sagoma che sale da terra
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), cf = CFrame.new(behind + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = SMOKE, transp = 0.4, life = 1.2 })
		local ghost = S.part({ size = Vector3.new(1.6, 0.2, 0.8), color = VIOLA, neon = true, transp = 0.6, life = 1 })
		S.anim(0.6, function(a)
			if pool.Parent then
				pool.Size = Vector3.new(0.1, 1 + 4 * a, 1 + 4 * a)
				ghost.Size = Vector3.new(1.6, 0.2 + 4.8 * a, 0.8)
				ghost.CFrame = S.face(behind + UP * (0.1 + 2.4 * a), -dir)
			end
		end)
		S.fx("poof", { pos = G.pos(u), r = 3, c = SMOKE })
		S.show("smoke", G.pos(u), { c = VIOLA, n = 4 })
		S.seq({
			{ 0.6, function()
				S.remove(ghost)
				if not (u.alive and u.root) then
					return
				end
				local dest = behind + UP * 3
				S.fx("blink", { c = c, from = G.pos(u), to = dest })
				u.root.CFrame = CFrame.lookAt(dest, dest - dir)
				S.fx("poof", { pos = dest, r = 2.5, c = SMOKE })
				-- primo colpo appena ricompari
				S.fx("swing", { model = u.model, c = c, arc = 90, reach = 4, n = 1 })
				S.hit(u, center, 3.5, 6 * k, { knock = 4, fx = item.fx, bag = w })
				S.show("label", center + UP * 4, { tx = "TAC!", c = c, size = 0.7 })
			end },
			{ 0.78, function()
				if u.alive then
					S.fx("swing", { model = u.model, c = c, arc = 90, reach = 4, n = 2 })
					S.hit(u, center, 3.5, 7 * k, { knock = 18, fx = item.fx, bag = w })
					S.show("label", center + UP * 5, { tx = "TAC!", c = c, size = 0.9 })
				end
			end },
			{ 1.15, function()
				if u.alive then
					plant(u, item, w, S.ground(behind - dir * 1.5), k)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return shadowStep(ps, item, w)
		end,
	}
end
