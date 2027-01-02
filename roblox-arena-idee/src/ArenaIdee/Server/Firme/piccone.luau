-- PICCONE (stella D, arma): i colpi normali restano. Al primo colpo e poi ogni 5 scavi a velocita'
-- folle ("TAC TAC TAC!"): si apre un buco ai tuoi piedi e una galleria corre sottoterra verso il
-- nemico (zolle che saltano lungo la strada). Sotto di lui si accende il cerchio: il piccone sbuca dal
-- terreno di punta e lo sbalza in aria ("SBAM!"); dal buco schizzano pepite d'oro che cadono attorno
-- (ognuna col suo cerchietto) e colpiscono chi c'e' vicino. "CLING!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(110, 80, 50)
	local GOLD = Color3.fromRGB(255, 200, 50)

	local function dig(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		local me = S.ground(G.pos(u))
		local e = S.enemy(u, 32)
		local P = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
		S.say(u.model, "TAC TAC TAC!", DIRT, 0.8)
		S.fx("swing", { model = u.model, c = DIRT, arc = 120, reach = 3, n = 3 })
		-- il buco ai tuoi piedi
		local dir = G.flatDir(me, P)
		local hole0 = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3, 3), color = Color3.fromRGB(30, 22, 15),
			cf = CFrame.new(me + dir * 2 + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), life = 3 })
		S.show("props", me + dir * 2 + UP, { c = DIRT, n = 8, mode = "cube", size = 0.5 })
		S.warn(P, 4, 0.8, DIRT)
		-- la galleria: zolle che saltano lungo la strada
		local dist = (P - me).Magnitude
		local steps = 6
		for i = 1, steps do
			G.after(i * 0.11, function()
				if u.alive then
					local q = me + (P - me) * (i / steps)
					S.fx("thud", { pos = q, r = 1.5 })
					S.show("props", q + UP * 0.5, { c = DIRT, n = 3, mode = "cube", size = 0.4 })
				end
			end, "galleria")
		end
		-- il piccone sbuca dal terreno sotto il nemico
		local pick = S.prop("axe", "pick", { item.colors[1] or DIRT, item.colors[2] or Color3.fromRGB(160, 160, 170) }, 4)
		S.place(pick, CFrame.new(P - UP * 4))
		S.remove(pick, 2.4)
		G.after(0.8, function()
			if not (u.alive and pick.Parent) then
				return
			end
			S.anim(0.15, function(a)
				if pick.Parent then
					S.place(pick, CFrame.new(P - UP * (4 - 4.5 * a)) * CFrame.Angles(0, 0, 0.3 * a))
				end
			end)
			S.fx("uproot", { pos = P, r = 3 })
			S.say(P + UP * 4, "SBAM!", c, 0.7)
			local _, list = S.hit(u, P, 4, 10 * k, { knock = 10, fx = item.fx, bag = w })
			for i = 1, #list do
				G.knock(list[i].u, Vector3.new(0, 70, 0))
			end
			-- pepite: cadono attorno con il loro cerchietto
			for i = 1, 5 do
				local ang = i * 1.256 + dist
				local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6)
				local nug = S.part({ size = Vector3.new(0.7, 0.6, 0.7), color = GOLD, mat = "Foil", life = 2 })
				S.warn(to, 2.2, 0.6, GOLD)
				S.fly(nug, P + UP * 2, to + UP * 0.3, 0.6, 6, function()
					S.remove(nug, 0.4)
					if u.alive then
						S.show("sparkle", to + UP, { c = GOLD, n = 5 })
						S.hit(u, to, 2.2, 3 * k, { knock = 15, bag = w })
					end
				end, 2)
			end
			G.after(0.6, function()
				S.show("label", P + UP * 5, { tx = "CLING!", c = GOLD, size = 0.8 })
			end, "cling")
			G.after(1.2, function()
				if pick.Parent then
					S.fade(pick, 0.4)
				end
				S.fade(hole0, 0.4)
			end, "piccone via")
		end, "sbuca")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return dig(ps, item, w)
		end,
	}
end
