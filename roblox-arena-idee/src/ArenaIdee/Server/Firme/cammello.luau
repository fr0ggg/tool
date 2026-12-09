-- CAMMELLO (stella E, cavalcatura): il cammello carica dondolando come sempre. Ogni tanto si
-- inginocchia sbuffando "UUUMPF..." e alza la polvere tutto intorno (il cerchio e' l'avviso); poi
-- dalle due gobbe sprizzano due getti di sabbia e scrolla una piccola tempesta che gira attorno a lui:
-- chi resta dentro prende quattro sferzate e va piu' piano. Alla fine si rialza, "PFFF!", e riparte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(220, 185, 120)
	local DARK = Color3.fromRGB(170, 130, 80)

	local function storm(me, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, SAND)
		local R = 9 * math.clamp(rec.item.size or 1, 0.8, 1.4)
		local at = me.pos
		local f0 = me.facing
		S.hold(me, 3)
		-- in ginocchio
		S.pose(model, "LegFL", CFrame.Angles(math.rad(70), 0, 0), 0.3)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(70), 0, 0), 0.3)
		S.say(model, "UUUMPF...", DARK, 0.9)
		S.show("smoke", at, { c = c, n = 8 })
		S.warn(at, R, 0.9, c)
		local grains = {}
		S.seq({
			{ 0.9, function()
				if not (me.alive and model.Parent) then
					return
				end
				local h = (me.height or 5) * 0.9
				for s = -1, 1, 2 do
					S.fx("geyser", { c = c, pos = at + f0 * s * 1.2 + UP * h, r = 2 })
				end
				S.fx("vortex", { c = c, pos = at, r = R, time = 1.8 })
				S.show("label", at + UP * (h + 2), { tx = "TEMPESTA!", c = c })
				for i = 1, 6 do
					grains[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = i % 2 == 0 and c or DARK, mat = "Sand", life = 2 })
				end
				-- granelli che girano e il cammello che dondola
				S.anim(1.8, function(a)
					for i = 1, 6 do
						local g = grains[i]
						if g.Parent then
							local ang = i / 6 * math.pi * 2 + a * 14
							local rr = R * (0.4 + 0.5 * ((i % 3) / 2))
							g.CFrame = CFrame.new(at + Vector3.new(math.cos(ang) * rr, 1 + (i % 3) + math.sin(a * 20 + i), math.sin(ang) * rr))
						end
					end
					if me.alive then
						local w = math.sin(a * math.pi * 6) * 0.35
						me.facing = (f0 * math.cos(w) + Vector3.new(-f0.Z, 0, f0.X) * math.sin(w)).Unit
					end
				end)
			end },
		})
		for i = 1, 4 do
			S.seq({ { 0.9 + (i - 1) * 0.5, function()
				if me.alive and S.alive(rec) then
					S.hit(me, at, R, 3 * k, { knock = 20, slow = 1.2, fx = rec.item.fx, bag = rec })
				end
			end } })
		end
		S.seq({ { 2.75, function()
			if model.Parent then
				S.pose(model, "LegFL", CFrame.new(), 0.25)
				S.pose(model, "LegFR", CFrame.new(), 0.25)
				S.say(model, "PFFF!", DARK, 0.6)
			end
			if me.alive then
				me.facing = f0
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 10,
				pause = 3,
				fn = function(me)
					return storm(me, rec)
				end,
			}
		end,
	}
end
