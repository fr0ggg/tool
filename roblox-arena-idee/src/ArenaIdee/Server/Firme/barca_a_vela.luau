-- BARCA A VELA (stella G, cavalcatura): la barca carica come sempre. Ogni tanto si ferma e grida
-- "ATTENTI AL BOMA!": attorno si accende un grande anello e il boma (il palo lungo della vela) fa un
-- giro completo come una lancetta impazzita, colpendo chi sta intorno. Poi la vela si gonfia di colpo,
-- "VENTO IN POPPA!": davanti si accende la corsia e una raffica solleva in aria chi ci sta dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAIL = Color3.fromRGB(245, 245, 240)
	local WIND = Color3.fromRGB(190, 235, 255)
	local TAU = math.pi * 2

	local function boom(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WIND)
		local wood = item.colors[3] or Color3.fromRGB(150, 100, 55)
		local cloth = item.colors[1] or SAIL
		local R = 14 * math.clamp(item.size or 1, 0.9, 1.3)
		S.hold(me, 2.9)
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		local th0 = math.atan2(-d.Z, -d.X) -- il boma parte verso poppa
		local theta, swell = th0, 0.3
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(R, 0.5, 0.5), color = wood, mat = "Wood", life = 3.2 })
		local sail = S.part({ shape = "Wedge", size = Vector3.new(0.15, 5, R * 0.8), color = cloth, mat = "Fabric", life = 3.2 })
		S.loop(function(dt, tt)
			if not (me.alive and pole.Parent) or tt > 3 then
				S.remove(pole)
				S.remove(sail)
				return false
			end
			local mast = me.pos + UP * 2.6
			local bd = Vector3.new(math.cos(theta), 0, math.sin(theta))
			local mid = mast + bd * (R / 2)
			pole.CFrame = CFrame.lookAt(mid, mid + bd) * CFrame.Angles(0, math.pi / 2, 0)
			sail.Size = Vector3.new(0.15 + swell, 5, R * 0.8)
			sail.CFrame = CFrame.lookAt(mid + UP * 2.7, mid + UP * 2.7 + bd)
			return true
		end, 3.2)
		S.say(model, "ATTENTI AL BOMA!", cloth, 0.9)
		S.warn(me.pos, R, 0.8, c)
		S.show("ring", me.pos, { c = c, r = R, dur = 0.8 })
		-- il giro del boma: colpisce chi sta nell'angolo appena spazzato
		local seen = {}
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "WHOOSH!", c, 0.6)
				S.anim(0.7, function(a)
					if not me.alive then
						return
					end
					local swept = TAU * S.ease.inOut(a)
					theta = th0 + swept
					local list = S.targets(me.team, me.pos, R)
					for i = 1, #list do
						local e = list[i].u
						if not seen[e] then
							local p = G.pos(e)
							local rel = (math.atan2(p.Z - me.pos.Z, p.X - me.pos.X) - th0) % TAU
							if rel <= swept then
								seen[e] = true
								S.hitOne(me, e, 8 * k, { knock = 35, fx = item.fx, bag = rec })
								S.show("label", p + UP * 4, { tx = "TONK!", c = cloth })
							end
						end
					end
				end)
			end },
			-- la vela si gonfia: corsia d'avviso, poi la raffica
			{ 1.6, function()
				if not (me.alive and t.alive) then
					return
				end
				d = G.flatDir(me.pos, G.pos(t))
				me.facing = d
				for i = 1, 3 do
					S.warn(S.ground(me.pos + d * (i * 5)), 3 + i, 0.7, c)
				end
				S.say(model, "VENTO IN POPPA!", c, 0.8)
				S.anim(0.6, function(a)
					swell = 0.3 + 2.2 * S.ease.back(a)
				end)
			end },
			{ 2.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("cone", { c = c, dir = d, from = me.pos + UP * 2, range = 18 })
				S.show("smoke", me.pos + d * 8 + UP * 2, { c = WIND, n = 6 })
				S.show("label", me.pos + d * 10 + UP * 6, { tx = "FIUUU!", c = c })
				S.cone(me, me.pos, d, 18, 55, 6 * k, { knock = 20, up = 40, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					swell = 2.5 * (1 - a) + 0.3
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 22, pause = 3, fn = function(me, t)
				return boom(me, t, rec)
			end }
		end,
	}
end
