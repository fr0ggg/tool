-- FRAGOLA (stella D, potere): il morso che cura resta. Poi la fragola ti scappa di mano e rotola via come
-- una palla rossa verso la mira, seminando i suoi semini gialli: ogni semino che tocca terra accende un
-- cerchietto verde (l'avviso). Dopo un attimo i semi germogliano in piantine rampicanti che si
-- arricciano attorno ai piedi di chi c'e' sopra e lo tirano giu' ("PLOP!"), tenendolo incollato a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEED = Color3.fromRGB(255, 225, 90)
	local VINE = Color3.fromRGB(70, 190, 60)

	local function sow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, VINE)
		local dir = S.dir(u, ps.aim)
		local n = math.clamp(3 + math.floor(item.count or 1), 4, 6)
		local gap = 3.5
		local start = S.ground(G.pos(u) + dir * 2)
		local berry = S.model(item, { height = 2.2 * math.clamp(item.size or 1, 0.8, 1.5) })
		S.remove(berry, 3)
		S.say(berry, "ROTOLA!", item.colors[1] or Color3.fromRGB(230, 40, 60), 0.8)
		local dropped = 0
		local roll = 0
		S.anim(1, function(a, dt)
			if not berry.Parent then
				return
			end
			local d = gap * n * a
			roll = roll + dt * 12
			S.place(berry, CFrame.new(S.ground(start + dir * d) + UP * 1.1) * CFrame.fromAxisAngle(Vector3.new(dir.Z, 0, -dir.X), -roll))
			-- un semino ogni "gap" studs
			if d >= gap * (dropped + 0.5) and dropped < n then
				dropped = dropped + 1
				local spot = S.ground(start + dir * (gap * (dropped - 0.5)))
				local seed = S.part({ size = Vector3.new(0.35, 0.5, 0.35), pos = spot + UP * 0.25, color = SEED, neon = true, life = 2.2 })
				S.warn(spot, 2.5, 0.8, c)
				-- germoglio: tre riccioli verdi che salgono a spirale
				S.seq({
					{ 0.8, function()
						S.remove(seed)
						if not u.alive then
							return
						end
						local curls = {}
						for j = 1, 3 do
							curls[j] = S.part({ size = Vector3.new(0.3, 2, 0.3), color = c, mat = "Grass", life = 1.6 })
						end
						S.anim(0.4, function(b)
							for j = 1, 3 do
								local ang = j / 3 * math.pi * 2 + b * 4
								local p = spot + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.1 + UP * (b * 1.2)
								if curls[j].Parent then
									curls[j].CFrame = CFrame.new(p) * CFrame.Angles(0, -ang, 0.5)
								end
							end
						end, function()
							for j = 1, 3 do
								S.fade(curls[j], 1)
							end
						end)
						local hit = S.hit(u, spot, 2.5, 4 * k, { knock = 0, fx = item.fx, bag = bag })
						if hit > 0 then
							S.show("label", spot + UP * 3, { tx = "PLOP!", c = c })
							local list = S.targets(u.team, spot, 2.5)
							for j = 1, #list do
								S.status(list[j].u, "glue", 1.2, 1, u)
							end
						end
					end },
				})
			end
		end, function()
			if berry.Parent then
				S.fx("pop", { pos = S.cf(berry).Position, r = 2, c = item.colors[1] or SEED })
				S.remove(berry)
			end
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sow(ps, item)
		end,
	}
end
