-- MARSHMALLOW (stella D, lancio): davanti a te si accende un fuocherello e tu ci tieni sopra il marshmallow
-- infilzato su un bastoncino. La barra "ARROSTO" si riempie: bianco, dorato, bruno... e prende fuoco ("OPS!").
-- Lo lanci sul cerchio del nemico: "SPLOFF!", scoppia in una nuvola bianca appiccicosa che incolla i nemici
-- tra loro e al centro; poco dopo la nuvola fa un secondo "POP!". Sul bastoncino resta l'avanzo: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 248, 240)
	local GOLD = Color3.fromRGB(230, 170, 80)
	local BROWN = Color3.fromRGB(120, 70, 35)
	local FIRE = Color3.fromRGB(255, 130, 30)
	local WOOD = Color3.fromRGB(130, 90, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local white = item.colors[1] or WHITE
			local cloudC = item.colors[2] or white
			local fireC = G.fxColor(item.fx, FIRE)
			dir = dir or S.dir(u)
			local camp = S.ground(G.pos(u) + dir * 3.5)
			local logs = {}
			for i = 1, 2 do
				logs[i] = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.4, 0.4), color = WOOD, mat = "Wood", life = 6,
					cf = CFrame.new(camp + UP * 0.2) * CFrame.Angles(0, i * math.pi / 2 + 0.4, 0) })
			end
			local flame = S.part({ size = Vector3.new(0.8, 1.2, 0.8), color = fireC, neon = true, transp = 0.2, life = 6 })
			local stick = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.15, 0.15), color = WOOD, life = 6 })
			local mallow = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.8, 0.8), color = white, life = 6 })
			local burn = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = fireC, neon = true, transp = 1, life = 6 })
			local st = { roast = 0, onStick = true, fire = false }
			S.loop(function(dt, t)
				if not (S.alive(rec) and stick.Parent and u.alive and u.root) then
					return false
				end
				flame.CFrame = CFrame.new(camp + UP * (0.7 + math.sin(t * 17) * 0.1)) * CFrame.Angles(0, t * 3, 0)
				flame.Size = Vector3.new(0.8, 1.1 + math.abs(math.sin(t * 9)) * 0.5, 0.8)
				local hand = G.pos(u) + UP * 1.2
				local tip = camp + UP * 1.9
				local mid = (hand + tip) / 2
				stick.Size = Vector3.new((tip - hand).Magnitude, 0.15, 0.15)
				stick.CFrame = CFrame.lookAt(mid, tip) * CFrame.Angles(0, math.pi / 2, 0)
				if st.onStick then
					mallow.CFrame = CFrame.lookAt(tip, tip + (tip - hand)) * CFrame.Angles(0, math.pi / 2, t * 2)
					local r = st.roast
					mallow.Color = (r < 0.5) and white:Lerp(GOLD, r * 2) or GOLD:Lerp(BROWN, (r - 0.5) * 2)
					burn.CFrame = mallow.CFrame
					burn.Transparency = st.fire and (0.3 + math.abs(math.sin(t * 15)) * 0.3) or 1
				end
				return true
			end, 6.5)
			S.show("meter", camp + UP * 3, { tx = "ARROSTO", c = GOLD, c2 = BROWN, dur = 1.5 })
			S.anim(1.5, function(a)
				st.roast = a
			end)
			local land
			S.seq({
				{ 1.5, function()
					st.fire = true
					S.say(mallow, "OPS! BRUCIA!", fireC, 0.9)
					local e = S.enemy(u, 45)
					land = e and S.ground(G.pos(e)) or S.ground(camp + dir * 14)
					S.warn(land, 5.5, 0.8, white)
				end },
				{ 1.8, function()
					if not (S.alive(rec) and mallow.Parent) then
						return
					end
					st.onStick = false
					S.fly(mallow, mallow.Position, land + UP * 1, 0.5, 8, nil, 2)
					S.fly(burn, burn.Position, land + UP * 1, 0.5, 8, function()
						S.remove(burn)
						S.remove(mallow)
					end, 2)
				end },
				{ 2.3, function()
					if not S.alive(rec) then
						return
					end
					S.fx("cloud", { c = cloudC, pos = land + UP * 1.5, r = 6, time = 2.2 })
					S.show("label", land + UP * 4, { tx = "SPLOFF!", c = white })
					S.show("smoke", land, { c = white, c2 = item.colors[2], n = 12, r = 5 })
					if not u.alive then
						return
					end
					local _, list = S.hit(u, land, 5.5, 7 * k, { knock = 0, burn = st.fire and 1.5 or nil, fx = item.fx, bag = rec })
					local glued = {}
					for j = 1, #(list or {}) do
						glued[j] = list[j].u
						S.status(glued[j], "glue", 1.8, 1, u)
					end
					-- incollati: scivolano tutti verso il centro della nuvola
					S.anim(1, function(a, dt)
						for j = 1, #glued do
							local t = glued[j]
							if t.alive then
								local d = land - G.pos(t)
								G.pull(t, Vector3.new(d.X, 0, d.Z) * math.min(1, dt * 5))
							end
						end
					end)
					S.warn(land, 5.5, 0.9, white)
				end },
				{ 3.2, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", land + UP * 3, { tx = "POP!", c = cloudC })
					S.show("ring", land + UP, { c = white, r = 6, n = 1 })
					if u.alive and S.alive(rec) then
						S.hit(u, land, 5.5, 4 * k, { knock = 25, fx = item.fx, bag = rec })
					end
				end },
				{ 3.7, function()
					-- l'avanzo sul bastoncino
					if not (S.alive(rec) and stick.Parent and u.alive) then
						return
					end
					local bit = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.5, 0.5), color = GOLD, life = 1.2,
						cf = CFrame.new(G.pos(u) + UP * 2.2 + S.dir(u) * 1) })
					S.say(u.model, "GNAM!", GOLD, 0.8)
					G.heal(u, 6, u)
					S.fade(bit, 0.8)
				end },
				{ 4.3, function()
					for _, p in ipairs({ stick, flame, logs[1], logs[2] }) do
						if p.Parent then
							S.fade(p, 0.5)
						end
					end
				end },
			})
		end,
	}
end
