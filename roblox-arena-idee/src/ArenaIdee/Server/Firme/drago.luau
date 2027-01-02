-- DRAGO (stella A): un'ombra si allarga, il drago cala con una cinematica e ruggisce facendo
-- tremare il terreno; poi combatte: si abbassa, spalanca le fauci e soffia tre vampate a ventaglio.
return function(G, S)
	local FIRE = Color3.fromRGB(255, 120, 30)

	-- soffio: avviso a cono 0,6 s, fauci aperte, tre vampate (bruciatura, non si somma)
	local function breath(me, t, rec)
		local model = me.model
		if not (model and model.Parent) then
			return false
		end
		local h = math.clamp(S.height(model), 3, 30)
		local from = G.pos(me) + Vector3.new(0, h * 0.4, 0)
		local dir = G.flatDir(from, G.pos(t))
		if dir.Magnitude < 0.1 then
			dir = me.facing or Vector3.new(0, 0, -1)
		end
		local c = G.fxColor(me.fx or (rec.item and rec.item.fx), FIRE)
		local k = S.mul(rec.item)
		me.hover = 1
		S.warn(S.ground(from + dir * 10), 8, 0.6, c)
		S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, 0), 0.25)
		S.seq({
			{ 0.6, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.12)
				S.say(model, "ROAAAR!", Color3.fromRGB(255, 170, 60), 1)
			end },
			{ 0.65, function()
				for i = 0, 2 do
					G.after(i * 0.2, function()
						if not (me.alive and model.Parent) then
							return
						end
						local d = (dir + Vector3.new(-dir.Z, 0, dir.X) * ((i - 1) * 0.35)).Unit
						S.fx("cone", { from = from, dir = d, range = 20, c = c })
						S.cone(me, from, d, 20, 40, 4 * k, { fx = { fire = true }, burn = 3, knock = 12, bag = rec })
					end, "soffio")
				end
			end },
			{ 1.5, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
				me.hover = 4
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local first = rec.units[1]
			if not (u and first and first.model) then
				return
			end
			local p = G.pos(first)
			local h = math.clamp(S.height(first.model), 4, 30)
			local dir = G.flatDir(G.pos(u), p)
			if dir.Magnitude < 0.1 then
				dir = S.dir(u)
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			-- ombra che si allarga sotto il drago
			local g = S.ground(p)
			local shadow = S.part({ size = Vector3.new(0.2, h, h), cf = CFrame.new(g + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = Color3.new(0, 0, 0), transp = 0.8, life = 1.4 })
			S.anim(1.2, function(a)
				if shadow.Parent then
					shadow.Transparency = 0.8 - 0.35 * a
					shadow.Size = Vector3.new(0.2, h * (1 + 1.5 * a), h * (1 + 1.5 * a))
				end
			end)
			S.cine(u, {
				title = "IL DRAGO E' ARRIVATO",
				c = Color3.fromRGB(255, 190, 80),
				shots = {
					{ from = G.pos(u) - dir * 6 + Vector3.new(0, 3, 0), at = p + Vector3.new(0, h * 1.5, 0), t = 0.9, fov = 70 },
					{ from = p + side * h * 2 - dir * h + Vector3.new(0, h * 0.3, 0), at = p + Vector3.new(0, h * 0.6, 0), t = 1.2, fov = 50 },
				},
			})
			-- ruggito d'entrata: scossa e spinta, niente danni (l'entrata non deve uccidere)
			S.seq({
				{ 0.8, function()
					for _, me in ipairs(rec.units) do
						if me.alive and me.model then
							S.say(me.model, "ROOOAR!", Color3.fromRGB(255, 150, 50), 1.2)
							S.pose(me.model, "Jaw", CFrame.Angles(math.rad(30), 0, 0), 0.15)
							G.after(0.7, function()
								if me.model and me.model.Parent then
									S.pose(me.model, "Jaw", CFrame.new(), 0.2)
								end
							end, "ruggito")
						end
					end
					S.shake(p, 2)
					S.fx("nova", { pos = g, r = h * 1.6, c = G.fxColor(rec.item.fx, FIRE) })
					for _, e in ipairs(G.targets(u.team, g, h * 1.2)) do
						G.knock(e.u, G.flatDir(g, G.pos(e.u)) * 40 + Vector3.new(0, 20, 0))
					end
				end },
			})
		end,
		onUnit = function(u, rec)
			u.hover = 4
			u.special = {
				every = 5,
				range = 22,
				pause = 1.6,
				fn = function(me, t)
					return breath(me, t, rec)
				end,
			}
		end,
	}
end
