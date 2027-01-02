-- ORCA (stella C): l'orca si tuffa nel prato come nell'acqua (anello di schizzi) e sparisce. Sotto il
-- nemico l'erba diventa una pozza blu che ribolle (avviso): l'orca salta fuori e lo lancia in aria col
-- muso. Poi lo palleggia come un pallone: "UNO!" un'altra testata quando ricade, e "E... SCHIAFF!" una
-- codata a mezz'aria che lo spedisce lontano. Ogni tocco ha il suo cerchio a terra prima. Alla fine
-- si rituffa con uno spruzzo e riemerge accanto a chi l'ha chiamata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 150, 255)

	local function volley(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local h = math.clamp(me.height or 4, 2, 10)
		S.hold(me, 3.6)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir

		-- 1) tuffo nel prato
		S.fx("geyser", { pos = S.ground(me.pos), r = 3, c = c })
		S.show("ring", S.ground(me.pos), { c = c, r = 4, n = 2 })
		S.anim(0.35, function(a)
			if me.alive then
				me.hover = -h * 1.3 * a
			end
		end)
		local spot = S.ground(G.pos(t))
		local pool = S.part({ size = Vector3.new(0.2, 6, 6), shape = "Cylinder", color = c, transp = 0.35, life = 3.4, cf = CFrame.new(spot + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		S.warn(spot, 3.5, 0.8, c)
		S.show("smoke", spot, { c = Color3.fromRGB(200, 230, 255), n = 4 })

		-- un tocco: l'orca salta da sotto (o di lato) e colpisce dov'e' il nemico adesso
		local function touch(at, word, dmg, vel, tail)
			if not (me.alive and S.alive(rec)) then
				return
			end
			me.pos = S.ground(at - dir * 1.5)
			S.anim(0.45, function(a)
				if me.alive then
					me.hover = -h + (h * 2.2) * math.sin(a * math.pi)
				end
			end)
			if tail then
				S.pose(model, "Tail", CFrame.Angles(math.rad(-70), 0, 0), 0.12)
				G.after(0.35, function()
					if model.Parent then
						S.pose(model, "Tail", CFrame.new(), 0.2)
					end
				end, "codata")
			end
			S.fx("geyser", { pos = at, r = 3, c = c })
			local n, list = S.hit(me, at, 3.5, dmg * k, { knock = 0, fx = item.fx, bag = rec })
			for i = 1, #list do
				G.knock(list[i].u, vel)
			end
			if n > 0 then
				S.show("label", at + UP * 5, { tx = word, c = c })
			end
		end

		S.seq({
			{ 0.8, function()
				touch(spot, "SPLASH!", 5, UP * 70)
			end },
			-- palleggio: il cerchio segue chi ricade
			{ 1.0, function()
				if t.alive then
					S.warn(S.ground(G.pos(t)), 3.5, 0.6, c)
				end
			end },
			{ 1.6, function()
				touch(S.ground(G.pos(t)), "UNO!", 4, UP * 60 + dir * 8)
			end },
			{ 1.8, function()
				if t.alive then
					S.warn(S.ground(G.pos(t)), 3.5, 0.6, c)
				end
			end },
			{ 2.4, function()
				touch(S.ground(G.pos(t)), "SCHIAFF!", 8, dir * 80 + UP * 30, true)
			end },
			-- 2) si rituffa e torna dal padrone
			{ 3.0, function()
				if not me.alive then
					return
				end
				S.fx("geyser", { pos = S.ground(me.pos), r = 3, c = c })
				local o = S.owner(rec)
				if o and o.alive then
					me.pos = S.ground(G.pos(o) + G.flatDir(G.pos(o), me.pos) * 5)
				end
				S.anim(0.5, function(a)
					if me.alive then
						me.hover = -h * (1 - a)
					end
				end)
				S.remove(pool)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.6,
				fn = function(me, t)
					return volley(me, t, rec)
				end,
			}
		end,
	}
end
