-- MOSASAURO (stella D): il rettile marino si tuffa nel terreno con uno SPLASH e il pavimento attorno al
-- nemico diventa un grande disco di VETRO sopra l'acqua scura. Sotto i piedi passa e ripassa la sua
-- ombra enorme ("SHHH..."). Chi resta fermo (quello che si e' mosso meno) sente il vetro creparsi:
-- "CRAC..." (crepe e cerchio d'avviso), e il mosasauro sfonda il vetro da sotto sparandolo in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local DEEP = Color3.fromRGB(15, 40, 80)
	local SHADOW = Color3.fromRGB(10, 15, 25)

	local function dive(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GLASS)
		local h = math.clamp(me.height or 6, 3, 14)
		local R = 12
		S.hold(me, 3.8)
		S.say(model, "SPLASH!", c, 0.6)
		S.fx("geyser", { pos = me.pos, r = 4, c = DEEP })
		S.anim(0.5, function(a)
			me.hover = -(h + 2) * a
		end)
		local center = S.ground(G.pos(t))
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = DEEP, life = 3.6,
			cf = CFrame.new(center + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2 + 0.6, R * 2 + 0.6), color = c, mat = "Glass", transp = 0.55, life = 3.6,
			cf = CFrame.new(center + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2) })
		local shadow = S.part({ shape = "Ball", size = Vector3.new(h * 0.8, 0.15, h * 2.2), color = SHADOW, transp = 0.35, life = 3.6 })
		S.show("sparkle", center + UP, { c = c, n = 10, r = R })
		S.show("bubble", center + UP * 2, { tx = "SHHH...", c = c })
		-- l'ombra gira sotto il vetro (e il mosasauro con lei, sotto terra)
		local ang, spot = 0, nil
		S.loop(function(dt)
			if not (shadow.Parent and me.alive) then
				return false
			end
			if spot then
				ang = ang + dt * 1.5
				local p = shadow.Position:Lerp(spot, math.min(1, dt * 6))
				shadow.CFrame = CFrame.new(Vector3.new(p.X, center.Y + 0.18, p.Z)) * CFrame.Angles(0, ang * 4, 0)
			else
				ang = ang + dt * 2.6
				local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R * 0.55)
				local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
				shadow.CFrame = S.face(p + UP * 0.18, tang)
				me.pos = p
				me.facing = tang
			end
			return true
		end, 3.6)
		-- chi si muove meno sul vetro?
		local start = {}
		S.seq({
			{ 0.8, function()
				local list = S.targets(me.team, center, R + 3)
				for i = 1, #list do
					start[list[i].u] = G.pos(list[i].u)
				end
			end },
			{ 1.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local best, bd = nil, math.huge
				for u0, p0 in pairs(start) do
					if u0.alive then
						local d = (G.pos(u0) - p0).Magnitude
						if d < bd and (G.pos(u0) - center).Magnitude < R + 4 then
							best, bd = u0, d
						end
					end
				end
				spot = best and S.ground(G.pos(best)) or center
				-- crepe nel vetro + avviso
				S.warn(spot, 5, 0.7, c)
				S.show("label", spot + UP * 3, { tx = "CRAC...", c = c })
				for i = 1, 5 do
					local a = i / 5 * math.pi * 2 + 0.4
					local d = Vector3.new(math.cos(a), 0, math.sin(a))
					S.part({ size = Vector3.new(0.15, 0.1, 4), color = Color3.new(1, 1, 1), neon = true, life = 1.5,
						cf = S.face(spot + d * 2 + UP * 0.45, d) })
				end
			end },
			{ 2.1, function()
				if not (me.alive and S.alive(rec) and spot) then
					return
				end
				me.pos = spot
				S.anim(0.3, function(a)
					me.hover = -(h + 2) * (1 - a) + math.sin(a * math.pi) * 3
				end)
				S.pose(model, "Tail", CFrame.Angles(0, math.rad(40), 0), 0.2)
				S.show("label", spot + UP * (h + 2), { tx = "CRAC!", c = c })
				S.show("props", spot + UP, { c = c, n = 10, mode = "wedge" })
				S.fx("geyser", { pos = spot, r = 5, c = DEEP })
				S.shake(spot, 0.9)
				S.hit(me, spot, 5, 12 * k, { knock = 20, up = 75, fx = item.fx, bag = rec })
				S.fade(glass, 0.4)
				S.fade(water, 0.6)
				S.remove(shadow)
			end },
			{ 2.7, function()
				S.pose(model, "Tail", CFrame.new(), 0.3)
				me.hover = 0
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 10,
				range = 28,
				pause = 3.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return dive(me, t, rec)
				end,
			}
		end,
	}
end
