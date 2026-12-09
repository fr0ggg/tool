-- CULATA (stella D, salto): il super salto normale resta. Mentre sei in aria ("ATTENTI SOTTO!") sotto di te
-- si allarga un'ombra rosa a forma di sedere che ti segue a terra, con il cerchio d'avviso. All'atterraggio:
-- "PUMF!" Il terreno trema, restano due belle impronte tonde e chi e' vicino RIMBALZA in aria come su un
-- tappeto elastico; un secondo anello piu' largo fa saltare anche chi stava piu' in la'. Finale: ti
-- spolveri i pantaloni tra due sbuffi di polvere: "SPOLVERATINA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 190)
	local DUST = Color3.fromRGB(215, 195, 160)

	local function bump(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local R = 7 * math.clamp(item.size or 1, 0.8, 1.5)
		S.say(u.model, "ATTENTI SOTTO!", c, 1)
		-- l'ombra a due cerchi (il sedere visto da sotto) che segue il giocatore a terra
		local sh = {}
		for i = 1, 2 do
			sh[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.5, 0.5), color = c, neon = true, transp = 0.5, life = 2.2 })
		end
		local t0 = G.now()
		local warned, landed = false, false
		local function land(p)
			landed = true
			S.remove(sh[1])
			S.remove(sh[2])
			S.show("label", p + UP * 4, { tx = "PUMF!", c = c })
			S.fx("quake", { pos = p, r = R + 3, big = true })
			S.shake(p, 1)
			-- le impronte: due mezze sfere rosa schiacciate nel terreno
			local side = u.root and u.root.CFrame.RightVector or Vector3.new(1, 0, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local print0 = S.part({ shape = "Ball", size = Vector3.new(3.2, 0.8, 3.2), color = c, life = 3, cf = CFrame.new(p + side * (s * 1.5) + UP * 0.1) })
				S.seq({ { 2.2, function()
					S.fade(print0, 0.7)
				end } })
			end
			local _, list = S.hit(u, p, R, 8 * k, { knock = 15, up = 60, fx = item.fx, bag = bag })
			local skip = {}
			for i = 1, #list do
				skip[list[i].u] = true
				S.show("label", G.pos(list[i].u) + UP * 4, { tx = "BOING!", c = c })
			end
			-- il secondo anello (avviso 0,6 s)
			S.warn(p, R * 1.7, 0.6, c)
			S.seq({
				{ 0.6, function()
					if not u.alive then
						return
					end
					S.show("ring", p + UP, { c = c, r = R * 1.7 })
					S.hit(u, p, R * 1.7, 4 * k, { knock = 10, up = 40, skip = skip, fx = item.fx, bag = bag })
				end },
				{ 1.0, function()
					if u.alive and u.root then
						S.show("smoke", G.pos(u) + UP, { c = DUST, n = 5, r = 2 })
						S.say(u.model, "SPOLVERATINA!", DUST, 1)
					end
				end },
			})
		end
		S.loop(function()
			if landed or not (u.alive and u.root) then
				S.remove(sh[1])
				S.remove(sh[2])
				return false
			end
			local dt = G.now() - t0
			local pos = u.root.Position
			local g = S.ground(pos)
			local air = pos.Y - g.Y
			local grow = math.min(1, dt / 0.5)
			local right = u.root.CFrame.RightVector
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				sh[i].Size = Vector3.new(0.15, R * 0.9 * grow + 0.5, R * 0.9 * grow + 0.5)
				sh[i].CFrame = CFrame.new(g + UP * 0.15 + right * (s * R * 0.25 * grow)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			if dt > 0.3 and not warned then
				warned = true
				S.warn(g, R, 0.6, c)
			end
			-- atterraggio: di nuovo vicino a terra dopo almeno 0,9 s (o al massimo dopo 1,8 s)
			if (dt > 0.9 and air < 4.5) or dt > 1.8 then
				land(g)
				return false
			end
			return true
		end, 2.2)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			bump(ps, item)
		end,
	}
end
