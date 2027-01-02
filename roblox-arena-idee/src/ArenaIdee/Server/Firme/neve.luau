-- NEVE (stella C): sopra i nemici si gonfia una nuvola bianca e comincia una nevicata fitta. Ai piedi di
-- ogni nemico la neve si ACCUMULA: un mucchio che sale a ogni ondata (caviglie, ginocchia, pancia) e lo
-- rallenta sempre di piu' ("BRRR..."). Quando la neve gli arriva al petto gli spunta un naso a carota:
-- e' quasi un pupazzo! Un cerchio azzurro avvisa e il mucchio esplode in un grande fiocco di neve a sei
-- punte che congela per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(150, 210, 255)
	local CARROT = Color3.fromRGB(255, 140, 30)

	local function drift(rec, o, cloud)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		local pile = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3, 3), color = SNOW, mat = "Snow", life = 6 })
		local height = 0.4
		local stage = 0
		S.loop(function(dt, t)
			if not (S.alive(rec) and u and u.alive and o.alive and pile.Parent) then
				S.remove(pile)
				return false
			end
			local g = S.ground(G.pos(o))
			-- a ogni ondata (1 s) la neve sale
			if t >= (stage + 1) * 1 and stage < 3 then
				stage = stage + 1
				S.status(o, "slow", 1.2, 1, u)
				S.hitOne(u, o, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				S.say(G.pos(o) + UP * 3, (stage == 3) and "BRRRRR!" or "brr...", ICE, 0.7)
			end
			height = height + (stage * 1.1 + 0.4 - height) * math.min(1, dt * 4)
			pile.Size = Vector3.new(height, 3.2, 3.2)
			pile.CFrame = CFrame.new(g + UP * (height / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			if stage >= 3 and t >= 3.4 then
				-- naso a carota, avviso, fiocco
				local nose = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.3, 0.3), color = CARROT, life = 1 })
				local look = G.flatDir(g, G.pos(u))
				nose.CFrame = CFrame.lookAt(G.pos(o) + UP * 1.2 + look * 0.9, G.pos(o) + UP * 1.2 + look * 2) * CFrame.Angles(0, math.pi / 2, 0)
				S.show("label", o, { tx = "QUASI PUPAZZO!", c = SNOW, size = 0.8 })
				S.warn(g, 4.5, 0.6, c)
				S.seq({
					{ 0.6, function()
						S.remove(pile)
						S.remove(nose)
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- fiocco a sei punte che si apre girando
						local arms = {}
						for i = 1, 6 do
							arms[i] = S.part({ size = Vector3.new(0.4, 0.4, 1), color = c, neon = true, life = 0.9 })
						end
						S.anim(0.5, function(a)
							for i = 1, 6 do
								local ang = (i / 6) * math.pi * 2 + a * 2
								local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
								local len = 1 + a * 5
								arms[i].Size = Vector3.new(0.4, 0.4, len)
								arms[i].CFrame = CFrame.lookAt(g + UP * 1.2 + d * len / 2, g + UP * 1.2 + d * len)
							end
						end, function()
							for i = 1, 6 do
								S.fade(arms[i], 0.3)
							end
						end)
						S.hit(u, g + UP * 1.5, 4.5, 9 * k, { knock = 25, freeze = 1, fx = item.fx, bag = rec })
						S.show("props", g + UP * 2, { mode = "ball", c = SNOW, n = 10, size = 0.6 })
					end },
				})
				return false
			end
			return true
		end, 6)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 8
			rec.expires = G.now() + 8
			local first = S.enemy(u, 50)
			local center = first and S.ground(G.pos(first)) or S.ground(spot + (dir or S.dir(u)) * 8)
			local r = 10 * math.max(1, math.sqrt(rec.item.size or 1))
			-- la nuvola che si gonfia
			local cloud = S.part({ shape = "Ball", size = Vector3.new(2, 1, 2), cf = CFrame.new(center + UP * 14), color = SNOW, transp = 0.25, life = 7.5 })
			S.anim(0.8, function(a)
				if cloud.Parent then
					cloud.Size = Vector3.new(2 + r * 2 * a, 1 + 3 * a, 2 + r * 2 * a)
				end
			end)
			S.say(center + UP * 17, "FFFFF...", SNOW, 1)
			S.show("glyphs", center + UP * 12, { tx = "*", c = SNOW, mode = "rain", n = 30, dur = 4, size = 1.2 })
			-- per 3,5 s la nuvola scivola verso i nemici e ogni nemico sotto la neve comincia ad accumulare
			-- (al massimo due mucchi)
			local taken = {}
			local n = 0
			local nextLook = 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and u and u.alive and cloud.Parent) then
					return false
				end
				if t > 3.5 then
					S.fade(cloud, 1.5)
					return false
				end
				local e = S.enemy(u, 60)
				if e then
					local d = Vector3.new(G.pos(e).X - center.X, 0, G.pos(e).Z - center.Z)
					if d.Magnitude > 1 then
						center = S.ground(center + d.Unit * math.min(d.Magnitude, 4 * dt))
						cloud.CFrame = CFrame.new(center + UP * 14)
					end
				end
				if t >= nextLook then
					nextLook = t + 0.25
					for _, ee in ipairs(G.targets(u.team, center + UP * 1.5, r)) do
						if n < 2 and not taken[ee.u] then
							taken[ee.u] = true
							n = n + 1
							drift(rec, ee.u, cloud)
						end
					end
				end
				return true
			end, 5)
		end,
	}
end
